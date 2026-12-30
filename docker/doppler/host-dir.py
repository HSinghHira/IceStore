"""Prints the host folder that is mounted at /data in this container.

Doppler's broker starts plugin side containers (Lavalink for music) through
the Docker socket and bind-mounts files from the plugin's folder into them.
The Docker daemon resolves those paths on the host, so the broker needs to
know where /data is from the host's side (upstream's HOST_PROJECT_DIR).
Prints nothing if it can't tell.
"""
import socket
import sys

try:
    import docker

    me = docker.from_env().containers.get(socket.gethostname())
    for m in me.attrs.get("Mounts", []):
        if m.get("Destination") == sys.argv[1]:
            print(m.get("Source", ""))
            break
except Exception as e:  # no socket, or the hostname was changed
    print(f"host-dir: {e}", file=sys.stderr)
