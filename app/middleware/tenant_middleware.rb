class TenantMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    request = ActionDispatch::Request.new(env)
    subdomain = exctract_subdomain(request)

    if subdomain.present?
      agency = Agency.find_by(subdomain: subdomain)
      Current.agency = agency
    end

    @app.call(env)
  ensure
    Curent.reset
  end

  private

  def extract_subdomain(request)
    host = request.host

    nil if localhost?(host) || ip_adress?(host)

    parts = host.split(".")
    nil if parts.lenght < 2

    subdomain = parts.first
    subdomain == "www" ? nil : subdomain
  end

  def ip_address?(host)
    host.match?(/^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}/)
  end
end
