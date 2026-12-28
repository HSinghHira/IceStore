# syntax=docker/dockerfile:1.7
#
# Solidus has no published image: this builds a store the way Solidus's own
# guide does (rails new, bundle add solidus, solidus:install with the
# starter storefront, Devise sign-in and the new admin), plus:
#   - PostgreSQL 17 (Debian's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that runs PostgreSQL inside, makes SECRET_KEY_BASE and the first admin password for this install, and sets up the store with Solidus's sample products on the first start.
#
# The daily bumper (update-upstream.yml) moves the tag below.

# Solidus 4.8 supports Ruby 3.4; a new Ruby minor waits for a Solidus that
# lists it.
# auto-update: keep-minor
FROM ruby:3.4.13-slim-trixie

USER 0:0
RUN mkdir -p /etc/postgresql-common/createcluster.d \
 && echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.d/icestore.conf \
 && apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 supervisor util-linux openssl tzdata curl bash ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# The store app. The installer skips migrations but still needs a
# database to connect to, so a throwaway cluster runs for that one step.
ARG SOLIDUS_VERSION=4.8.3
ARG RAILS_VERSION=8.0.5.2
ENV BUNDLE_SILENCE_ROOT_WARNING=1
RUN apt-get update \
 && apt-get install -y --no-install-recommends build-essential libpq-dev libyaml-dev git libvips42 nodejs \
 && rm -rf /var/lib/apt/lists/* \
 && gem install rails -v "${RAILS_VERSION}" --no-document \
 && mkdir -p /srv && cd /srv \
 && rails "_${RAILS_VERSION}_" new store --database=postgresql --asset-pipeline=sprockets --skip-git \
      --skip-docker --skip-kamal --skip-thruster --skip-ci --skip-action-cable --skip-test \
      --skip-system-test --skip-solid --skip-rubocop --skip-brakeman --skip-dev-gems -q \
 && cd /srv/store \
 && mkdir -p app/assets/config app/assets/images \
 && printf '//= link_tree ../images\n//= link_directory ../stylesheets .css\n' > app/assets/config/manifest.js \
 && bundle add solidus --version "${SOLIDUS_VERSION}" \
 && curl -fsSL "https://codeload.github.com/solidusio/solidus/tar.gz/refs/tags/v${SOLIDUS_VERSION}" | tar xz -C /tmp \
 && pg_createcluster 17 build >/dev/null && pg_ctlcluster 17 build start \
 && su postgres -c "psql -qc \"CREATE ROLE root SUPERUSER LOGIN\"" \
 && SOLIDUS_STOREFRONT_TEMPLATE="/tmp/solidus-${SOLIDUS_VERSION}/storefront/template.rb" \
      bin/rails g solidus:install --auto-accept --frontend=starter --authentication=devise \
      --payment-method=none --migrate=false --seed=false --sample=false \
 && pg_ctlcluster 17 build stop && pg_dropcluster 17 build \
 && sed -i 's/^Rails.application.configure do$/Rails.application.configure do\n  # IceStore: Tailwind output is already minified; SassC cannot read it.\n  config.assets.css_compressor = nil/' config/environments/production.rb \
 && sed -i 's/^  config.assume_ssl = true/  config.assume_ssl = ENV["RAILS_FORCE_SSL"] == "true"/; s/^  config.force_ssl = true/  config.force_ssl = ENV["RAILS_FORCE_SSL"] == "true"/' config/environments/production.rb \
 && grep -q 'css_compressor = nil' config/environments/production.rb \
 && grep -q 'force_ssl = ENV' config/environments/production.rb \
 && RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile \
# The master key rails new makes would be the same for every install:
# SECRET_KEY_BASE comes from /data/secrets.env instead.
 && rm -rf /tmp/solidus-* tmp/cache storage config/master.key config/credentials.yml.enc \
 && ln -s /data/storage storage \
 && groupadd -r solidus && useradd -r -g solidus -d /srv/store -s /usr/sbin/nologin solidus \
 && mkdir -p tmp log && chown -R solidus:solidus tmp log db

COPY run.sh /usr/local/bin/solidus-run
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/solidus-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/solidus-run /usr/local/bin/icestore-init /usr/local/bin/solidus-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="solidus" \
      org.opencontainers.image.description="Solidus with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
