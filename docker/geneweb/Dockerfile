# syntax=docker/dockerfile:1.7
#
# GeneWeb publishes no image, so this one is built from the release's source
# the way upstream's docker/Dockerfile does it (OCaml build stage, then a
# Debian runtime with upstream's geneweb-launch.sh), plus one IceStore start
# script that makes the data folder writable and starts upstream's script as
# the geneweb user.
#
# The daily bumper (update-upstream.yml) moves the image tags below; the
# GeneWeb release is the ARG.

ARG GENEWEB_VERSION=v7.1.0-beta2

# auto-update: keep-minor
FROM ocaml/opam:debian-13-ocaml-4.14 AS img-build
ARG GENEWEB_VERSION
ENV OPAMYES=yes OPAMJOBS=2 DUNE_PROFILE=release
USER 0:0
RUN export DEBIAN_FRONTEND=noninteractive \
 && apt-get update \
 && apt-get install -yq --no-install-recommends \
      m4 libgmp-dev libpcre2-dev libipc-system-simple-perl xdot zlib1g-dev pkg-config curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*
USER opam
WORKDIR /home/opam/geneweb
ADD --chown=opam:opam https://codeload.github.com/geneweb/geneweb/tar.gz/refs/tags/${GENEWEB_VERSION} /tmp/geneweb.tar.gz
RUN tar -xzf /tmp/geneweb.tar.gz --strip-components=1 \
 && opam update \
 && eval "$(opam env)" \
 && opam install . --deps-only \
 && opam install ancient \
 && ocaml ./configure.ml --sosa-zarith --gwd-caching \
 && make distrib

FROM debian:trixie-20261218-slim

ENV GENEWEB_HOME=/usr/local/share/geneweb
ENV GENEWEB_DATA_PATH=${GENEWEB_HOME}/share/data
ENV GWSETUP_IP=127.0.0.1

RUN apt-get update -q \
 && apt-get install -qy --no-install-recommends openssl adduser netcat-openbsd libgmp10 libpcre2-8-0 zlib1g \
 && rm -rf /var/lib/apt/lists/* \
 && adduser --system --group --uid 1000 --home ${GENEWEB_HOME} --shell /bin/bash geneweb

WORKDIR ${GENEWEB_HOME}
RUN mkdir -p bin etc log share/data share/dist
COPY --from=img-build /home/opam/geneweb/distribution share/dist
COPY --from=img-build /home/opam/geneweb/docker/geneweb-launch.sh bin/geneweb-launch.sh
COPY icestore-init.sh /usr/local/bin/icestore-init
# gwd's -cache-in-memory (the ancient library) aborts with an assertion on
# this release, so the launch script starts gwd without it.
RUN sed -i 's/-cache-in-memory \${GENEWEB_DB}//' bin/geneweb-launch.sh \
 && chmod +x bin/geneweb-launch.sh /usr/local/bin/icestore-init \
 && touch log/gwsetup.log log/gwd.log \
 && chown -R geneweb:geneweb .

LABEL org.opencontainers.image.title="geneweb" \
      org.opencontainers.image.description="GeneWeb genealogy, built from the upstream release" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 2317
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["bin/geneweb-launch.sh"]
