# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Setup
bundle install
bin/setup                   # Full dev setup (installs gems, prepares DB, clears logs)

# Running
rails s                     # Start Rails server
rails queue:work            # Start job queue (solid_queue)
bundle exec sidekiq         # Start Sidekiq (alternative job processor)

# Testing
bundle exec rspec           # Run all tests
bundle exec rspec spec/path/to/spec.rb         # Run a single spec file
bundle exec rspec spec/path/to/spec.rb:42      # Run a single example by line number

# Linting & Security
bin/rubocop                 # Run linter
bin/rubocop -a              # Auto-fix linting issues
bin/brakeman                # Security vulnerability scan
bin/bundler-audit           # Dependency CVE audit

# Database
rails db:migrate
rails db:reset              # Drop & recreate
rails console               # Interactive shell
```

## Architecture

TTMS is a **Rails 8.1 JSON-only API** for managing travel agencies. It is multi-tenant SaaS — each agency is a tenant, and all data is scoped accordingly. There is no frontend; it's designed to be consumed by an SPA (e.g., Next.js).

### Multi-Tenancy

Row-level multi-tenancy via three cooperating components:

1. **`Current`** (`app/models/current.rb`) — `ActiveSupport::CurrentAttributes` storing `user` and `agency` per request thread.
2. **`MultiTenant` concern** (`app/models/concerns/multi_tenant.rb`) — Included by tenant-scoped models. Adds `belongs_to :agency`, a default scope filtering by `Current.agency&.id`, and a before-validation hook to set `agency_id`.
3. **`BaseController#set_current_tenant`** — Sets `Current.user` and `Current.agency` from the authenticated JWT user on every request.

When adding a new model that should be scoped to an agency, include the `MultiTenant` concern.

### Authentication & Authorization

- **Devise + devise-jwt** handles authentication. JWT tokens are dispatched on `POST /api/v1/auth/login` and revoked (via `JwtDenylist` table) on `DELETE /api/v1/auth/logout`. Token expiry: 24 hours.
- JWT secret lives in Rails credentials (`devise_jwt_secret_key!`).
- **Pundit** handles authorization. `ApplicationPolicy` provides `same_agency?` and `admin?` helpers. All protected controllers inherit from `Api::V1::BaseController`, which calls `authenticate_user!` before every action.
- User roles: `admin`, `agent`, `operations`, `finance` (default: `agent`).

### API Structure

All API endpoints live under `/api/v1/`. Controllers inherit from `Api::V1::BaseController`, which handles:
- JWT authentication
- Setting `Current` tenant globals
- Common error handling (404 → RecordNotFound, 422 → RecordInvalid, 403 → NotAuthorized)

For signup, the agency is resolved from the `X-Agency-Subdomain` request header or `subdomain` param. The `role` field is force-set to `"agent"` on registration — it cannot be mass-assigned.

### Serialization

**Blueprinter** is used for JSON serialization (not JBuilder). Blueprint files are in `app/blueprints/`. A `BaseBlueprint` provides shared defaults. Views (`:default`, `:with_agency`, `:minimal`, `:with_stats`) control which fields are rendered.

### Future Modules

`app/modules/` contains placeholder directories for planned domain modules (`travel_ops/`, `crm/`, `finance/`, `hr_management/`). None are implemented yet.

## Key Files

| File | Purpose |
|------|---------|
| `config/routes.rb` | All API routes and Devise endpoint mappings |
| `app/models/concerns/multi_tenant.rb` | Row-level tenancy default scoping |
| `app/models/current.rb` | Thread-safe request-scoped globals |
| `app/controllers/api/v1/base_controller.rb` | Auth, tenancy setup, error handling |
| `app/policies/application_policy.rb` | Pundit base with agency/role helpers |
| `app/blueprints/` | JSON serialization views (Blueprinter) |
| `config/initializers/devise_jwt.rb` | JWT dispatch/revocation routes and expiry |
| `config/initializers/cors.rb` | Allowed origins for CORS |
| `db/schema.rb` | Current database schema |

## Environment Variables

```
POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_HOST
REDIS_URL                  # default: redis://localhost:6379/0
```

Copy `.env.example` to `.env` for local development.

## Testing Conventions

- **RSpec** with FactoryBot (`spec/factories/`).
- `AuthHelpers` in `spec/support/` — use `sign_in_as(user)` to obtain a JWT token, then `auth_headers(token)` to build request headers.
- Database Cleaner is configured for transactional test isolation.
