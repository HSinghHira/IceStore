# syntax=docker/dockerfile:1.7
#
# vLLM (CPU), as upstream ships it (vllm/vllm-openai-cpu), plus one IceStore start script
# that gives every install its own API key (made on first start, kept with the
# model cache), serves the model named in VLLM_MODEL and prints the key in
# a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM vllm/vllm-openai-cpu:v0.36.0

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="vllm" \
      org.opencontainers.image.description="vLLM (CPU) with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["vllm", "serve"]
