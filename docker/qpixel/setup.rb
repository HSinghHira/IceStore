# IceStore: makes the first community and admin on first start, and keeps
# the community's address in step with PUBLIC_URL on every start.
# QPixel picks the community by the Host the browser sends, so it must be
# the host:port people open.
host = ENV.fetch('COMMUNITY_HOST')
if Community.unscoped.count.zero?
  Community.create!(name: ENV.fetch('COMMUNITY_NAME', 'Q&A'), host: host)
  User.create!(username: ENV.fetch('ADMIN_USERNAME', 'admin'),
               password: ENV.fetch('ADMIN_PASSWORD'),
               email: ENV.fetch('ADMIN_EMAIL', 'admin@example.com'),
               is_global_admin: true, is_global_moderator: true, staff: true,
               confirmed_at: DateTime.now)
  puts 'created the community and the admin'
else
  first = Community.unscoped.order(:id).first
  if first.host != host
    puts "community address: #{first.host} -> #{host}"
    first.update!(host: host)
  end
end
Rails.cache.clear
