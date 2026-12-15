# syntax=docker/dockerfile:1.7
#
# TINCatan ("tinc is not catan") for IceStore.
#
# Upstream publishes no image, release or tag, so it is built here from one
# pinned commit of github.com/seansegal/tincisnotcatan, the way upstream's
# own Dockerfile does it (mvn package, then the jar with dependencies). The
# game reads its pages and pictures from src/main/resources at run time, so
# those stay next to the jar. No database and no login: games live in
# memory until the app restarts.
#
# To update, change TINCATAN_REF below (and x-casaos.version in the compose
# file), bump docker/tincatan/VERSION and rebuild.

ARG TINCATAN_REF=f7d098c51037cb586147c1bbd5b18c2239df7b32

# The game is Java 8 code; held so the daily bumper doesn't move the image
# to a newer JDK (the newest maven tag of this shape is on Java 27).
# auto-update: hold
FROM maven:3.9.11-eclipse-temurin-8
ARG TINCATAN_REF

ADD https://github.com/seansegal/tincisnotcatan/archive/${TINCATAN_REF}.tar.gz /tmp/src.tar.gz
RUN set -eux; \
    mkdir -p /tmp/src /app/target; \
    tar -xzf /tmp/src.tar.gz -C /tmp/src --strip-components=1; \
    cd /tmp/src; \
    mvn -B -q -DskipTests package; \
    cp target/catan-1.0-jar-with-dependencies.jar /app/target/; \
    mkdir -p /app/src/main; \
    cp -a src/main/resources /app/src/main/resources; \
    cd /; rm -rf /tmp/src /tmp/src.tar.gz /root/.m2; \
    useradd --system --no-create-home --home-dir /app catan; \
    mkdir -p /app/data; chown catan /app/data

LABEL org.opencontainers.image.title="tincatan" \
      org.opencontainers.image.description="TINCatan, the browser board game, built from source" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
USER catan
ENV PORT=4567
EXPOSE 4567
ENTRYPOINT ["java", "-jar", "/app/target/catan-1.0-jar-with-dependencies.jar"]
