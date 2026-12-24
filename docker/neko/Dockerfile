# syntax=docker/dockerfile:1.7
#
# Neko (Firefox), as upstream ships it (Debian, supervisord), plus one
# IceStore start script that:
#   - makes this install's admin and user passwords on the first start
#     (kept in /icestore) instead of upstream's shared neko / admin;
#   - turns the [ZIMAOS-IP-ADDRESS] placeholder in NEKO_WEBRTC_NAT1TO1 into
#     a clear log line instead of a broken WebRTC address;
#   - gives the Firefox profile folder to the neko user;
#   - prints the sign-in in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/m1k1o/neko/firefox:3.2.0

# One WebRTC port, the same number inside and outside (published as 7509).
ENV NEKO_WEBRTC_UDPMUX=7509 \
    NEKO_WEBRTC_TCPMUX=7509

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="neko" \
      org.opencontainers.image.description="Neko virtual browser (Firefox) with per-install passwords" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/supervisord", "-c", "/etc/neko/supervisord.conf"]
