require_relative "boot"

require "rails/all"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
# require "action_cable/engine"
require "dotenv/load" if Rails.env.development? || Rails.env.test?
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Ttms
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    config.api_only = true

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Enable sessions for Sidekiq web UI in development
    if Rails.env.development?
      config.session_store :cookie_store, key: "_ttms_session"
      config.middleware.use ActionDispatch::Cookies
      config.middleware.use config.session_store, config.session_options
    end

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # Only loads a smaller set of middleware suitable for API only apps.
    # Middleware like session, flash, cookies can be added back manually.
    # Skip views, helpers and assets when generating a new resource.
    # === CUSTOM AUTOLOAD PATHS ===
    # Autoload custom directories
    config.autoload_paths += %W[
    #{config.root}/app/modules
    #{config.root}/app/services
    #{config.root}/app/blueprints
    #{config.root}/app/policies
  ]

    # Eager load in production for better performance
    config.eager_load_paths += %W[
      #{config.root}/app/modules
      #{config.root}/app/services
    ]

  # Add tenant middleware
  # config.middleware.use TenantMiddleware

  # === TIMEZONE ===
  # Set to Nairobi for Kenya-based operations
  config.time_zone = "Nairobi"
  config.active_record.default_timezone = :local

    # === BACKGROUND JOBS ===
    # Use Sidekiq for background job processing
    config.active_job.queue_adapter = :sidekiq

  # Configure generators for RSpec and FactoryBot
  config.generators do |g|
    g.test_framework :rspec,
      fixtures: false,
      view_specs: false,
      helper_specs: false,
      routing_specs: false,
      request_specs: true
    g.fixture_replacement :factory_bot, dir: "spec/factories"
  end
  end
end
