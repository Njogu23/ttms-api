# Multi-Tenant SaaS Rails API

This is a **multi-tenant API-first Rails application** designed for subscription-based SaaS businesses. It supports user authentication, multi-agency tenancy, background jobs, billing, email notifications, PDF generation, and health monitoring.

---

## Table of Contents

1. [System Overview](#system-overview)
2. [Tech Stack](#tech-stack)
3. [Authentication & Authorization](#authentication--authorization)
4. [Multi-Tenancy](#multi-tenancy)
5. [Background Jobs](#background-jobs)
6. [API Endpoints](#api-endpoints)
7. [Payments & Billing](#payments--billing)
8. [PDF & Google Calendar Integration](#pdf--google-calendar-integration)
9. [Health Checks](#health-checks)
10. [Setup Instructions](#setup-instructions)
11. [Testing](#testing)
12. [Error Handling & Monitoring](#error-handling--monitoring)

---

## System Overview

The application is designed to manage **agencies and users**, with each user belonging to a specific agency. It provides an API-first architecture suitable for consumption by a front-end SPA (e.g., Next.js).

Key features:

- Multi-tenant design (users belong to agencies)
- JWT-based authentication
- Role-based authorization via Pundit
- Background jobs for async tasks
- Stripe-based billing
- Email notifications (Resend)
- PDF generation (Prawn)
- Health and infrastructure monitoring

---

## Tech Stack

| Layer | Technology / Gem |
|-------|-----------------|
| Framework | Rails 8.1 |
| Database | PostgreSQL |
| Authentication | Devise + Devise-JWT |
| Authorization | Pundit |
| Background Jobs | solid_queue / Sidekiq (optional) |
| Serialization | Blueprinter |
| Pagination | Pagy |
| Payments | Stripe |
| Email | Resend |
| PDF / Documents | Prawn + Prawn-table |
| Monitoring | Sentry |
| Testing | RSpec + FactoryBot |

---

## Authentication & Authorization

- **JWT-based stateless API authentication**
- **Devise** handles user registration, login, logout
- **Pundit** handles permissions for protected resources
- Endpoints for auth are versioned: `/api/v1/auth/login`, `/api/v1/auth/logout`, `/api/v1/auth/signup`

---

## Multi-Tenancy

- Users belong to agencies (`User → belongs_to :agency`)
- Request-scoped global state is maintained in `Current.user` and `Current.agency`
- Controllers use `Current` to automatically scope queries and enforce tenant boundaries

---

## Background Jobs

- Rails 8 **solid_queue** (built-in) for async jobs
- Optional **Sidekiq + Redis** for scheduled jobs or more complex workflows
- Used for:
  - Sending emails
  - Invoice generation
  - Reminders and scheduled notifications
  - PDF report generation

---

## API Endpoints

- **Versioned API:** `/api/v1/...`
- **Key endpoints:**

| Endpoint | Method | Description |
|----------|--------|------------|
| `/api/v1/health` | GET | Public health check for monitoring |
| `/api/v1/agencies` | GET | Retrieve agency details (admin only) |
| `/api/v1/agencies` | PATCH | Update agency details (admin only) |
| `/api/v1/auth/login` | POST | User login |
| `/api/v1/auth/logout` | DELETE | User logout |
| `/api/v1/auth/signup` | POST | User registration |

- Future endpoints may include:
  - `/api/v1/leads`
  - `/api/v1/trips`

---

## Payments & Billing

- Stripe integration for subscription billing
- Supports recurring plans and payment processing
- Billing tasks can be run asynchronously via background jobs

---

## PDF & Google Calendar Integration

- **Prawn** is used for PDF invoice and quote generation
- **Google Calendar API** integration enables event scheduling and reminders

---

## Health Checks

- `/api/v1/health` → returns JSON including:
  - Database connection
  - Redis connection
  - Optional authentication status
  - Current tenant info
- `/up` → Rails built-in infrastructure health endpoint, useful for Docker/Kubernetes monitoring

---

## Setup Instructions

1. Clone the repository:

```bash
git clone <repo-url>
cd <repo-folder>
```

2. Install dependencies:

```bash
bundle install
```

3. Set up environment variables:

```bash
cp .env.example .env
# Fill in database, Stripe, JWT secrets, etc.
```

4. Setup database:

```bash
rails db:create
rails db:migrate
rails db:seed
```

5. Set up pre-push hooks:

```bash
cp bin/pre-push .git/hooks/pre-push
chmod +x .git/hooks/pre-push
```

This installs a Git pre-push hook that automatically runs the following checks before every `git push`:

- **RuboCop** — code linting and style enforcement
- **RSpec** — full test suite
- **Bundler Audit** — dependency vulnerability scanning
- **Brakeman** — static security analysis

If any check fails, the push is blocked until the issue is resolved.

6. Start Rails server:

```bash
rails s
```

7. Optional: Start background jobs

```bash
# For solid_queue
rails queue:work
# Or for Sidekiq
bundle exec sidekiq
```

---

## Testing

Run RSpec tests:

```bash
bundle exec rspec
```

Factories and seed data are available via FactoryBot and Faker.

---

## Error Handling & Monitoring

Standardized JSON responses for:

- `ActiveRecord::RecordNotFound` → 404
- `ActiveRecord::RecordInvalid` → 422
- `Pundit::NotAuthorizedError` → 403

Production error tracking via Sentry.

Bullet gem used in development to detect N+1 queries.

---

## Notes

- API is JSON-only
- Cross-origin requests are allowed (e.g., for Next.js front-end)
- Designed to scale with multi-tenancy and async job processing
- Versioned endpoints (`/api/v1`) allow smooth API upgrades