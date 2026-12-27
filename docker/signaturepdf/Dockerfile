# syntax=docker/dockerfile:1.7
#
# Signature PDF, as upstream ships it, with Apache's stock default site
# turned off. Upstream's site only answers for SERVERNAME (localhost by
# default), so a browser that opens the app by the ZimaOS IP got Apache's
# 403 page. With the default site off, Signature PDF's own site answers for
# every address.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM xgaia/signaturepdf:1.11.0

RUN a2dissite 000-default

LABEL org.opencontainers.image.title="signaturepdf" \
      org.opencontainers.image.description="Signature PDF that answers on any address" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /usr/local/signaturepdf
ENTRYPOINT ["/usr/local/signaturepdf/entrypoint.sh"]
