#!/bin/bash
# Runs a program from the official MongoDB image, copied whole to
# /opt/rootfs/mongo, with that image's own loader and libraries (it is
# Ubuntu inside; this image is Alpine). No chroot, so no /proc or /dev
# mounts and no privileges are needed.
#   mongo-run.sh mongod [args...]
ROOT=/opt/rootfs/mongo
# The real loader file: /lib64/ld-linux-*.so.2 is an absolute symlink, which
# would point at this image's own loader.
LOADER=
for f in "$ROOT"/usr/lib/*-linux-gnu/ld-linux-*.so.* "$ROOT"/lib/*-linux-gnu/ld-2.*.so; do
    if [[ -f $f && ! -L $f ]]; then LOADER=$f; break; fi
done
if [[ -z $LOADER ]]; then
    echo "[mongo] no loader found in $ROOT" >&2
    exit 1
fi
LIBS=$(ls -d "$ROOT"/usr/lib/*-linux-gnu "$ROOT"/lib/*-linux-gnu 2>/dev/null | paste -sd: -)
prog=$1; shift
exec "$LOADER" --library-path "$LIBS" "$ROOT/usr/bin/$prog" "$@"
