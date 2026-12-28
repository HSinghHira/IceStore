# syntax=docker/dockerfile:1.7
#
# Vixipy publishes its image only on Codeberg's registry, so this builds it
# from the release source on GitHub the way upstream's Dockerfile does, plus
# one IceStore start script that keeps one session secret per install.

ARG VIXIPY_VERSION=3.6.1

FROM python:3.13.18-alpine3.23
ARG VIXIPY_VERSION

ADD https://codeload.github.com/searinminecraft/Vixipy/tar.gz/refs/tags/v${VIXIPY_VERSION} /tmp/vixipy.tgz
RUN apk add --no-cache libstdc++ su-exec \
 && apk add --no-cache --virtual .build build-base git \
 && mkdir -p /vixipy /tmp/src && tar -xzf /tmp/vixipy.tgz -C /tmp/src --strip-components=1 \
 && pip install --no-cache-dir -r /tmp/src/requirements.txt \
 && cp -a /tmp/src/vixipy /vixipy/vixipy \
 && apk del .build && rm -rf /tmp/src /tmp/vixipy.tgz \
 && addgroup -S vixipy && adduser -S -D -h /vixipy -G vixipy vixipy \
 && mkdir -p /vixipy/instance && chown -R vixipy:vixipy /vixipy

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="vixipy" \
      org.opencontainers.image.description="Vixipy ${VIXIPY_VERSION} built from source, with a per-install session secret" \
      org.opencontainers.image.version="${VIXIPY_VERSION}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /vixipy
ENV VIXIPY_PORT=8000
EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
