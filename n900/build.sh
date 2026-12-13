#!/bin/bash
# Cross build of PumpkinOS for the Nokia N900 (Maemo 5, armel, glibc 2.5).
#
#   CC=/path/to/maemo-gcc SDLROOT=/path/to/sdl2 n900/build.sh [MODULE...]
#
# CC       cross compiler using a Maemo 5 sysroot
# SDLROOT  SDL2 built for Maemo (with include/ and lib/); on the phone it is
#          expected in /opt/sdl2
# Without arguments all modules needed on the phone are built.
set -u

P="$(cd "$(dirname "$0")/.." && pwd)"
: "${CC:?set CC to a Maemo 5 cross compiler}"
: "${SDLROOT:?set SDLROOT to the SDL2 build for Maemo}"
T="${CROSS:-arm-linux-gnueabi}"
LOG="$(mktemp -d)"

mkdir -p "$P/bin" "$P/lib" "$P/tools" "$P/vfs/app_card/PALM/Programs" "$P/vfs/app_install" "$P/vfs/app_storage"

# tools running on the build machine
for t in pilrc prcbuild; do
    make -s --no-print-directory -C "$P/src/$t" PUMPKINOS="$P" > "$LOG/$t.log" 2>&1 \
        || { tail -20 "$LOG/$t.log"; echo "FAILED $t"; exit 1; }
done

for m in ${@:-libpit lua libpumpkin libos liblsdl2 BOOT Launcher Preferences Command vi LuaSyntax Japanese compat libaalsa linux}; do
    extra=()
    [ "$m" = liblsdl2 ] && extra=(CUSTOMFLAGS="-I$SDLROOT/include -I$SDLROOT/include/SDL2" LIBS="-L$SDLROOT/lib -lSDL2 -Wl,-rpath,/opt/sdl2/lib")
    echo "== $m"
    make -s --no-print-directory -j"$(nproc)" -C "$P/src/$m" PUMPKINOS="$P" OSNAME=GNU/Linux MACHINE=arm TYPE=release \
        OPTIMIZATION="-O2 -g -fno-strict-aliasing -fno-tree-vectorize -mno-unaligned-access" \
        CC="$CC -DCLOCK_MONOTONIC_RAW=4 -D_GNU_SOURCE" CSTD=-std=gnu99 AR="$T-ar" NM="$T-nm -j -u" STRIP=true "${extra[@]}" \
        > "$LOG/$m.log" 2>&1 \
        || { grep -m12 -E "error|Error|undefined" "$LOG/$m.log"; echo "FAILED $m (log: $LOG/$m.log)"; exit 1; }
done
echo "built: $P/bin, $P/vfs/app_install"
