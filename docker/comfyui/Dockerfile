# syntax=docker/dockerfile:1.7
#
# ComfyUI for IceStore, in one container.
#
# Upstream publishes no runtime image, so it is built here from one release
# tag of github.com/Comfy-Org/ComfyUI, the way upstream's manual install does
# it: PyTorch first (the CPU build, since a ZimaOS box usually has no NVIDIA
# card set up for Docker), then requirements.txt and manager_requirements.txt
# (ComfyUI-Manager, for installing custom nodes and models from the web page).
# Everything a person makes or adds lives in /data (see icestore-init.sh).
#
# To update, change COMFYUI_REF below (and x-casaos.version in the compose
# file), bump docker/comfyui/VERSION and rebuild.

ARG COMFYUI_REF=v0.48.2

# ComfyUI recommends Python 3.12 to 3.14; held to 3.13.x so custom nodes'
# compiled wheels keep matching.
# auto-update: keep-minor
FROM python:3.13.18-slim-trixie
ARG COMFYUI_REF
ENV DEBIAN_FRONTEND=noninteractive PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 VIRTUAL_ENV=/opt/venv

# git: ComfyUI-Manager clones custom nodes. libgl1/libglib2.0-0: OpenCV,
# which many custom nodes use. curl: health check and the CREDENTIALS banner.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends git curl ca-certificates libgl1 libglib2.0-0 tzdata; \
    rm -rf /var/lib/apt/lists/*; \
    python -m venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"

ADD https://github.com/Comfy-Org/ComfyUI/archive/refs/tags/${COMFYUI_REF}.tar.gz /tmp/src.tar.gz
RUN set -eux; \
    mkdir -p /app; \
    tar -xzf /tmp/src.tar.gz -C /app --strip-components=1; \
    rm /tmp/src.tar.gz; \
    pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu; \
    pip install -r /app/requirements.txt -r /app/manager_requirements.txt; \
    python -c "import torch; print('torch', torch.__version__)"; \
    find /opt/venv -name '__pycache__' -type d -prune -exec rm -rf {} +

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="comfyui" \
      org.opencontainers.image.description="ComfyUI node-based image generation, built from upstream source, CPU PyTorch, with ComfyUI-Manager" \
      org.opencontainers.image.version="${COMFYUI_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
EXPOSE 8188
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8188/system_stats || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
