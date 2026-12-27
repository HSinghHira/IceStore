
# ---- IceStore: a self-hosted site instead of codidact.com ----
Rails.application.configure do
  public_url = URI(ENV.fetch('PUBLIC_URL', 'http://localhost:7536'))
  public_host = public_url.port == public_url.default_port ? public_url.host : "#{public_url.host}:#{public_url.port}"

  # Uploads go to the storage folder (in /data) instead of Amazon S3.
  config.active_storage.service = :local
  config.public_file_server.enabled = true
  config.hosts.clear

  # Links in emails point at PUBLIC_URL.
  config.action_mailer.default_url_options = { host: public_host, protocol: public_url.scheme }
  config.action_mailer.asset_host = "#{public_url.scheme}://#{public_host}"

  # Mail goes through SMTP when SMTP_ADDRESS is set (Amazon SES otherwise,
  # which needs codidact.com's keys); without it no mail is sent.
  if ENV['SMTP_ADDRESS'].present?
    config.action_mailer.delivery_method = :smtp
    config.action_mailer.smtp_settings = {
      address: ENV['SMTP_ADDRESS'],
      port: ENV.fetch('SMTP_PORT', '587').to_i,
      user_name: ENV['SMTP_USERNAME'].presence,
      password: ENV['SMTP_PASSWORD'].presence,
      authentication: ENV['SMTP_USERNAME'].present? ? :plain : nil,
      enable_starttls_auto: ENV.fetch('SMTP_STARTTLS', 'true') == 'true'
    }.compact
  else
    config.action_mailer.delivery_method = :test
  end
  config.action_mailer.raise_delivery_errors = false
  # Sign-up and password emails; other emails use the NoReplySenderEmail site setting.
  config.after_initialize do
    Devise.mailer_sender = ENV['SMTP_FROM'] if ENV['SMTP_FROM'].present?
  end

  config.logger = ActiveSupport::TaggedLogging.new(ActiveSupport::Logger.new($stdout))
  config.log_level = ENV.fetch('LOG_LEVEL', 'info').to_sym
end
