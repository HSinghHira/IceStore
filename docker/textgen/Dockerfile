# syntax=docker/dockerfile:1.7
#
# TextGen (text-generation-webui) from its release, with upstream's
# "portable" CPU requirements (llama.cpp, no PyTorch), plus one IceStore
# start script that makes the web UI password and the API key for this
# install. Models, chats and settings live in /data (upstream's user_data).
# The llama.cpp wheel makes its library links on first import; that is done
# here as root, because the app runs as a user that can't write there.
#
# The daily bumper (update-upstream.yml) moves the Python tag below.

# auto-update: keep-minor
FROM python:3.13.18-slim-trixie

ARG TEXTGEN_VERSION=v4.9
WORKDIR /app
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl ca-certificates openssl git util-linux libgomp1 \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL "https://codeload.github.com/oobabooga/textgen/tar.gz/refs/tags/${TEXTGEN_VERSION}" \
      | tar xz --strip-components=1 \
 && pip install --no-cache-dir -r requirements/portable/requirements_cpu_only.txt \
 && python -c "import llama_cpp_binaries, sys; getattr(llama_cpp_binaries, 'get_binary_path', lambda: None)()" \
 && ls -l "$(python -c 'import llama_cpp_binaries, os; print(os.path.dirname(llama_cpp_binaries.__file__))')/bin/libllama.so.0" \
 && mv user_data /app/user_data.dist \
 && useradd --uid 1000 --home-dir /data --shell /usr/sbin/nologin textgen

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="textgen" \
      org.opencontainers.image.description="TextGen on the CPU with a per-install password and API key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV GRADIO_ANALYTICS_ENABLED=False HF_HUB_DISABLE_TELEMETRY=1
EXPOSE 7860 5000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["python", "server.py"]
