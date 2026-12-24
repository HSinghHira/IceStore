# syntax=docker/dockerfile:1.7
#
# Fess for IceStore, in one container. Upstream runs Fess and its search
# engine (fess-opensearch, OpenSearch with the Fess plugins) as two
# containers; here both run side by side:
#   - the base is upstream's fess-opensearch image (Amazon Linux, glibc);
#   - the Fess server and its start script come from upstream's Fess image;
#   - Fess runs on a glibc Java 21 (Temurin), since the Fess image's own
#     Java is built for Alpine.
# icestore-init starts OpenSearch on 127.0.0.1:9200 as "opensearch", waits
# for it, then runs upstream's run.sh, which starts Fess as "fess".
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM ghcr.io/codelibs/fess:15.10.0 AS img-fess
# auto-update: keep-major
FROM eclipse-temurin:21.0.13.1_2-jre AS img-jre

FROM ghcr.io/codelibs/fess-opensearch:3.10.1

USER root
RUN dnf install -y util-linux openssl procps-ng fontconfig dejavu-sans-fonts \
 && dnf clean all \
 && groupadd -g 1001 fess \
 && useradd -u 1001 -g fess -d /var/lib/fess -M -s /bin/bash fess
COPY --from=img-jre /opt/java/openjdk /opt/java/openjdk
COPY --from=img-fess --chown=1001:1001 /usr/share/fess /usr/share/fess
COPY --from=img-fess --chown=1001:1001 /etc/fess /etc/fess
COPY --from=img-fess --chown=1001:1001 /etc/default/fess /etc/default/fess
RUN mkdir -p /opt/fess /var/tmp/fess /var/log/fess /var/lib/fess \
 && chown fess:fess /opt/fess /var/tmp/fess /var/log/fess /var/lib/fess \
 && test -x /usr/share/fess/run.sh && /opt/java/openjdk/bin/java -version
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV JAVA_HOME=/opt/java/openjdk \
    PATH=/opt/java/openjdk/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/share/opensearch/jdk/bin:/usr/share/opensearch/bin \
    FESS_APP_TYPE=docker \
    LANG=C.UTF-8

LABEL org.opencontainers.image.title="fess" \
      org.opencontainers.image.description="Fess with OpenSearch inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /usr/share/fess
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=240s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8080/api/v2/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
