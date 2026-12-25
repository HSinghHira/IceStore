# nginx in front of Fuiz, in place of upstream's Caddy (same routes).
# icestore-init writes /etc/nginx/icestore.conf from this file.
worker_processes 1;
pid /run/nginx/nginx.pid;
error_log /dev/stderr warn;

events { worker_connections 1024; }

http {
  include /etc/nginx/mime.types;
  default_type application/octet-stream;
  access_log off;
  client_max_body_size 50m;
  sendfile on;

  map $http_upgrade $connection_upgrade { default upgrade; '' close; }
  # the scheme the browser used, also behind your own HTTPS reverse proxy
  map $http_x_forwarded_proto $pub_proto { default $http_x_forwarded_proto; '' $scheme; }
  map $pub_proto $pub_ws { https wss; default ws; }

  # While PUBLIC_URL is not set, the pages name a placeholder host
  # (@ORIGIN_HOST@); swap it for the address the browser used.
  map $http_host $pub_host { default $http_host; '' @ORIGIN_HOST@; }

  server {
    listen 8080;
    listen 80;

    proxy_http_version 1.1;
    proxy_set_header Host $http_host;
    proxy_set_header X-Forwarded-Proto $pub_proto;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection $connection_upgrade;
    proxy_read_timeout 1h;
    # the website sends large headers (Link preload lists)
    proxy_buffer_size 64k;
    proxy_buffers 8 64k;
    proxy_busy_buffers_size 128k;

    # the website's own /api routes (Google Drive, Git sign-in, library);
    # upstream's Caddy sends these to the game server too, where they 404
    location ~ ^/api/(gdrive|git|library)/ {
      proxy_pass http://127.0.0.1:3000;
    }

    location /api/ {
      proxy_pass http://127.0.0.1:8081/;
    }

    location /corkboard/ {
      proxy_pass http://127.0.0.1:5040/;
    }

    location / {
      proxy_pass http://127.0.0.1:3000;
      proxy_set_header Accept-Encoding "";
      sub_filter_once off;
      sub_filter_types application/javascript text/javascript application/json;
      sub_filter 'ws://@ORIGIN_HOST@' '$pub_ws://$pub_host';
      sub_filter 'http://@ORIGIN_HOST@' '$pub_proto://$pub_host';
      sub_filter '@ORIGIN_HOST@' '$pub_host';
    }
  }
}
