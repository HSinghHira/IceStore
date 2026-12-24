# syntax=docker/dockerfile:1.7
#
# Minimal Git Server, as upstream ships it (Alpine, OpenSSH, git-shell),
# plus one IceStore start script:
#   - writes /srv/config.yml from the app settings (GIT_USER,
#     SSH_PUBLIC_KEYS, GIT_HOSTNAME), or copies /srv/data/config.yml when
#     you keep your own there, so no file has to exist before install;
#   - serves a small help page (clone address, host key fingerprints) with
#     BusyBox httpd on 8080, so the dashboard icon opens something useful.
# Then upstream's entrypoint makes the accounts and runs sshd.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/mcarbonne/minimal-git-server:2.1.20

RUN apk add --no-cache busybox-extras

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="minimal-git-server" \
      org.opencontainers.image.description="Minimal Git Server configured from environment variables, with a help page" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 22 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/sbin/sshd", "-D"]
