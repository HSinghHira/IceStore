# syntax=docker/dockerfile:1.7
#
# Bugzilla in one container: upstream publishes no image, so this is
# upstream's own Dockerfile recipe (Apache with mod_perl and the Perl
# modules from the distribution) on the release tarball, on Debian, plus
# MariaDB and supervisord. The start script runs upstream's checksetup.pl
# with an answers file on every start: the first time it makes the
# database and the admin (password made for this install), later it
# applies upgrades. data/ and localconfig live in /data.
#
# The Debian tag below is moved by the daily bumper; BUGZILLA_VERSION is
# the GitHub release tag, bumped by hand together with docker/bugzilla/VERSION.

FROM debian:13.8-slim

ARG BUGZILLA_VERSION=release-5.2

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      apache2 libapache2-mod-perl2 mariadb-server mariadb-client supervisor openssl tzdata ca-certificates curl \
      patchutils graphviz \
      libappconfig-perl libdate-calc-perl libtemplate-perl libdatetime-timezone-perl libdatetime-perl \
      libemail-address-perl libemail-address-xs-perl libemail-sender-perl libemail-mime-perl \
      libdbi-perl libdbix-connector-perl libdbd-mariadb-perl libcgi-pm-perl liblocale-codes-perl \
      libmath-random-isaac-perl libmath-random-isaac-xs-perl libchart-perl libxml-perl libxml-twig-perl \
      perlmagick libgd-graph-perl libtemplate-plugin-gd-perl libsoap-lite-perl libhtml-scrubber-perl \
      libjson-rpc-perl libjson-xs-perl libdaemon-generic-perl libtheschwartz-perl libauthen-radius-perl \
      libfile-slurp-perl libencode-detect-perl libnet-ldap-perl libauthen-sasl-perl libfile-mimeinfo-perl \
      libhtml-formattext-withlinks-perl libfile-which-perl libcache-memcached-perl libio-stringy-perl \
 && rm -rf /var/lib/apt/lists/*

# Debian's Template Toolkit is older than the 3.008 Bugzilla needs, so it
# comes from CPAN, as in upstream's Dockerfile (pinned release tarball).
ARG TT_VERSION=3.101
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends cpanminus make gcc libc6-dev \
 && cpanm --notest https://www.cpan.org/authors/id/A/AB/ABW/Template-Toolkit-${TT_VERSION}.tar.gz \
 && perl -MTemplate -e 'exit($Template::VERSION >= 3.008 ? 0 : 1)' \
 && apt-get purge -y cpanminus make gcc libc6-dev && apt-get autoremove -y \
 && rm -rf /var/lib/apt/lists/* /root/.cpanm

RUN a2enmod expires headers rewrite cgi \
 && a2dismod mpm_event && a2enmod mpm_prefork \
 && sed -i 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf \
 && ln -sf /dev/stdout /var/log/apache2/access.log \
 && ln -sf /dev/stderr /var/log/apache2/error.log

ADD https://github.com/bugzilla/bugzilla/archive/refs/tags/${BUGZILLA_VERSION}.tar.gz /tmp/bugzilla.tar.gz
RUN rm -rf /var/www/html && mkdir -p /var/www/html \
 && tar -xzf /tmp/bugzilla.tar.gz -C /var/www/html --strip-components=1 \
 && rm -rf /tmp/bugzilla.tar.gz /var/www/html/docker* /var/www/html/Dockerfile* /var/www/html/data /var/www/html/localconfig
COPY 000-default.conf /etc/apache2/sites-available/000-default.conf
# mod_perl.pl recycles any Apache child over 45 MB unshared; with the Perl
# on this Debian every child is about 85 MB, so each one would exit after
# a request or two. Raise the limit to 250 MB.
RUN grep -q 'set_max_unshared_size(45_000)' /var/www/html/mod_perl.pl \
 && sed -i 's/set_max_unshared_size(45_000)/set_max_unshared_size(250_000)/' /var/www/html/mod_perl.pl \
 && ln -s /data/bugzilla/data /var/www/html/data \
 && ln -s /data/bugzilla/localconfig /var/www/html/localconfig \
 && chown -R root:www-data /var/www/html

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/bugzilla-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/bugzilla-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="bugzilla" \
      org.opencontainers.image.description="Bugzilla release with Apache, mod_perl and MariaDB in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
