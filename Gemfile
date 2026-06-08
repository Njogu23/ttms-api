source "https://rubygems.org"

# Core Rails
gem "rails", "~> 8.1.3"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"

# Rails 8 built-in background jobs & caching
# gem "solid_cache"
# gem "solid_queue"  # Replaces Sidekiq for simpler setup
# gem "solid_cable"

# Performance
gem "bootsnap", require: false

# Deployment
gem "kamal", require: false
gem "thruster", require: false

# Active Storage (for future file uploads)
gem "image_processing", "~> 2.0"

# Windows support
gem "tzinfo-data", platforms: %i[ windows jruby ]

# ============================================
# AUTHENTICATION & AUTHORIZATION
# ============================================
gem "devise"                    # User authentication
gem "devise-jwt"                # JWT tokens for API auth
gem "pundit"                    # Authorization/permissions

# ============================================
# API ESSENTIALS
# ============================================
gem "rack-cors"                 # Cross-origin requests from Next.js
gem "blueprinter"               # JSON serialization (faster than JBuilder)
gem "pagy"                      # Pagination (lightweight)

# ============================================
# PAYMENTS & BILLING
# ============================================
gem "stripe"                    # Subscription billing


# ============================================
# BACKGROUND JOBS (Alternative to solid_queue)
# ============================================
# NOTE: Rails 8 has solid_queue built-in, but if you prefer Sidekiq:
gem "sidekiq"                 # Background job processing
gem "sidekiq-cron"            # Scheduled jobs (reminders, etc)
gem "redis"                   # Required for Sidekiq

# For now, use solid_queue (already included above) - it's simpler!

# ============================================
# EMAIL (Choose ONE)
# ============================================
# Option 1: Resend (recommended for new projects)
gem "resend"                    # Modern email API

# Option 2: Postmark (if you prefer)
# gem "postmark-rails"

# ============================================
# PDF GENERATION
# ============================================
gem "matrix"                    # Required for prawn on Ruby 3.1+
gem "prawn"                     # PDF generation for quotes/invoices
gem "prawn-table"               # Tables in PDFs              # Tables in PDFs

# ============================================
# GOOGLE CALENDAR INTEGRATION
# ============================================
gem "google-api-client"         # Google Calendar API

# ============================================
# UTILITIES
# ============================================
gem "money-rails"               # Money handling (KES, USD currencies)
gem "faker"                     # Generate seed data

# ============================================
# DEVELOPMENT & TEST
# ============================================
group :development, :test do
  gem "dotenv-rails"
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Security & Code Quality
  gem "bundler-audit", require: false
  gem "brakeman", "~> 8.0.4", require: false
  gem "rubocop-rails-omakase", require: false

  # Testing
  gem "rspec-rails"             # Testing framework
  gem "factory_bot_rails"       # Test data factories
  gem "shoulda-matchers"        # RSpec matchers
  gem "database_cleaner-active_record"  # Clean DB between tests

  # Development helpers
  gem "pry-rails"               # Better console
  gem "annotate"                # Add schema info to models
  gem "bullet"                  # N+1 query detection
end

group :test do
  gem "simplecov", require: false  # Code coverage
  gem "webmock"                    # Stub HTTP requests
  gem "vcr"                        # Record HTTP interactions
end

group :development do
  gem "letter_opener"           # Preview emails in browser
  gem "web-console"             # Debugging console in views
end

# ============================================
# PRODUCTION ONLY
# ============================================
group :production do
  # Error tracking (choose ONE)
  gem "sentry-ruby"             # Modern error tracking
  gem "sentry-rails"

  # Alternative:
  # gem "rollbar"               # Another popular option

  # Performance monitoring (optional, can add later)
  # gem "scout_apm"             # Application monitoring
end
