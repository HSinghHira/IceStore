# Run by the icestore-setup runit service with `rails runner`, as the
# discourse user, once Discourse answers.
#   - First start only: makes the first admin (active, email confirmed,
#     trust level 4), unless an admin already exists, so no email server is
#     needed to get in. Like `rake admin:create`.
#   - Every start: the port and https site settings follow PUBLIC_URL, so
#     links and emails carry the right address.

state = "/shared/icestore"
marker = File.join(state, "admin-created")

unless File.exist?(marker)
  if User.real.where(admin: true).exists?
    puts "[icestore] an admin already exists; not making one"
  else
    email = ENV.fetch("ICESTORE_ADMIN_EMAIL")
    username = ENV.fetch("ICESTORE_ADMIN_USERNAME")
    password = File.read(File.join(state, "admin-password")).strip

    user = User.find_by_email(email) || User.new(email: email)
    user.username = username
    user.name = username
    user.password = password
    user.active = true
    user.approved = true
    user.save!
    user.grant_admin!
    user.change_trust_level!(TrustLevel[4])
    user.email_tokens.update_all(confirmed: true)
    user.activate
    puts "[icestore] made the first admin #{username} (#{email})"
  end
  File.write(marker, "#{Time.now.utc}\n")
end

port = ENV["ICESTORE_PORT"].to_s
SiteSetting.port = port if SiteSetting.port.to_s != port
https = ENV["ICESTORE_HTTPS"] == "1"
SiteSetting.force_https = https if SiteSetting.force_https != https
puts "[icestore] site address: #{Discourse.base_url}"
