FROM mosparo/mosparo:v1.5.17

LABEL org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"
LABEL org.opencontainers.image.description="mosparo for IceStore: keeps the port in links and works without IPv6"

# The image passes nginx's $host (no port) to PHP as HTTP_HOST, so every
# redirect went to port 80 instead of the published port. $http_host keeps
# the port the browser used. The [::]:80 listen fails where IPv6 is off;
# Docker publishes the port over IPv4 inside the container anyway.
RUN grep -q '^fastcgi_param  HTTP_HOST        \$host;' /etc/nginx/fastcgi_params \
 && sed -i 's|^fastcgi_param  HTTP_HOST        \$host;|fastcgi_param  HTTP_HOST        $http_host;|' /etc/nginx/fastcgi_params \
 && sed -i '/listen \[::\]:80/d' /etc/nginx/sites-available/default \
 && nginx -t

ENTRYPOINT ["/usr/bin/run"]
CMD []
