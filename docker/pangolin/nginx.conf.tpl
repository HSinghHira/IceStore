user www-data;
worker_processes 1;
pid /run/nginx-aio.pid;
error_log /dev/stderr warn;

events {
    worker_connections 256;
}

http {
    access_log off;
    default_type text/plain;

    # The local page on the app's ZimaOS port. Pangolin's dashboard only works
    # on its own https domain (its browser code calls the API at
    # dashboard_url), so this page sends people there, or says what to set
    # while the domain is still the example one. Traefik on 80 and 443 serves
    # the dashboard and every resource itself.
    server {
        listen @GATEWAY_PORT@;
        @EXTRA_LISTEN@

        # Container health: green once Pangolin's internal API answers.
        location = /healthz {
            proxy_pass http://127.0.0.1:3001/api/v1/;
            proxy_set_header Host localhost;
        }

        location / {
            # aio-init writes either a redirect to the dashboard or the setup note.
            include @LANDING_FILE@;
        }
    }
}
