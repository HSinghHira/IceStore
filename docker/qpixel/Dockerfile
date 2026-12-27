# syntax=docker/dockerfile:1.7
#
# QPixel (the Q&A engine behind Codidact) in one container. Upstream
# publishes no image, so this is the tagged release on Ruby with MariaDB,
# Redis and supervisord. It runs in Rails production mode; the small
# icestore-production.rb appended to upstream's production config swaps
# the parts that are tied to codidact.com (Amazon S3 uploads, Amazon SES
# mail, codidact.com links) for a local uploads folder, optional SMTP and
# the address in PUBLIC_URL.
#
# The Ruby tag below is moved by the daily bumper; QPIXEL_VERSION is the
# GitHub tag, bumped by hand together with docker/qpixel/VERSION.

# auto-update: keep-minor
FROM ruby:3.4.13-slim-trixie

ARG QPIXEL_VERSION=0.13.0

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      build-essential pkg-config bison libmariadb-dev libmagickwand-dev libyaml-dev libxslt1-dev \
      imagemagick nodejs git mariadb-server redis-server supervisor openssl tzdata curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*

ADD https://github.com/codidact/qpixel/archive/refs/tags/v${QPIXEL_VERSION}.tar.gz /tmp/qpixel.tar.gz
ENV RAILS_ENV=production \
    RUBYOPT="-KU -E utf-8:utf-8" \
    BUNDLE_WITHOUT="development:test" \
    BUNDLE_DEPLOYMENT=1 \
    RAILS_SERVE_STATIC_FILES=1 \
    RAILS_LOG_TO_STDOUT=1
WORKDIR /opt/qpixel
COPY icestore-production.rb /tmp/icestore-production.rb
COPY database.yml /tmp/database.yml
# The two seds: codidact.com's list of sister sites needs their bot key (a
# self-hosted site has none), and their session cookie is shared by every
# *.codidact.com site, so it is kept on this one host instead.
RUN tar xzf /tmp/qpixel.tar.gz --strip-components=1 \
 && rm /tmp/qpixel.tar.gz \
 && cp /tmp/database.yml config/database.yml \
 && gem install bundler:2.7.2 \
 && bundle install --jobs "$(nproc)" \
 && rm -rf /usr/local/bundle/cache vendor/bundle/ruby/*/cache \
 && cp config/storage.sample.yml config/storage.yml \
 && cat /tmp/icestore-production.rb >> config/environments/production.rb \
 && grep -q "if Rails.env.development? || Rails.env.test?" config/initializers/zz_codidact_sites.rb \
 && sed -i 's/if Rails.env.development? || Rails.env.test?/if true/' config/initializers/zz_codidact_sites.rb \
 && grep -q "key: 'codidact_acct', domain: :all" config/initializers/session_store.rb \
 && sed -i "s/key: 'codidact_acct', domain: :all/key: 'qpixel_session'/" config/initializers/session_store.rb \
 && SECRET_KEY_BASE_DUMMY=1 bundle exec rails assets:precompile \
 && rm -rf tmp/cache log/* \
 && useradd --system --home /opt/qpixel qpixel

COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/qpixel-svc
COPY setup.rb /opt/icestore/setup.rb
COPY supervisord.conf /etc/supervisor/supervisord.conf
RUN chmod 755 /usr/local/bin/icestore-init /usr/local/bin/qpixel-svc /usr/local/lib/icestore/*.sh

LABEL org.opencontainers.image.source="https://github.com/HSinghHira/IceStore" \
      org.opencontainers.image.description="QPixel Q&A engine with MariaDB and Redis in one container"

EXPOSE 8080
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/robots.txt || exit 1
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/supervisord.conf"]
