#!/bin/bash
# Runs a program from the official MongoDB 4.4 image, copied whole to
# /opt/rootfs/mongo, with that image's own loader and libraries (it is
# Ubuntu 20.04 inside; this image is newer). No chroot, so no /proc or /dev
# mounts and no privileges are needed.
#   mongo-run.sh mongod [args...]   or   mongo-run.sh mongo [args...]
ROOT=/opt/rootfs/mongo
# The real loader file, not /lib64/ld-linux-*.so.2: that is an absolute
# symlink, which would point at this image's own, newer loader.
LOADER=$(ls "$ROOT"/lib/*-linux-gnu/ld-2.*.so "$ROOT"/usr/lib/*-linux-gnu/ld-2.*.so 2>/dev/null | head -n 1)
if [[ -z $LOADER ]]; then
    echo "[mongo] no loader found in $ROOT" >&2
    exit 1
fi
LIBS=$(ls -d "$ROOT"/lib/*-linux-gnu "$ROOT"/usr/lib/*-linux-gnu 2>/dev/null | paste -sd: -)
prog=$1; shift
exec "$LOADER" --library-path "$LIBS" "$ROOT/usr/bin/$prog" "$@"
