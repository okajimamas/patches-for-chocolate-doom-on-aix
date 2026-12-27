#!/bin/sh
# Copyright 2026 okajimamas. SPDX-License-Identifier: MIT
# Builds SDL2 (static, X11 video only) and Chocolate Doom (no sound, no network) on AIX 7.3 with GCC.
# Usage: X11=<X11 dir> [PREFIX=/opt/chocolate-doom] [WORK=./work] [JOBS=2] sh build-aix.sh <SDL2 source> <Chocolate Doom source>
set -eu
SDL=$(cd "${1:?SDL2 source dir}" && pwd); DOOM=$(cd "${2:?Chocolate Doom source dir}" && pwd)
: "${X11:?folder with include/X11 and lib/libX11.a}"
PREFIX=${PREFIX:-/opt/chocolate-doom}
JOBS=${JOBS:-2}
mkdir -p "${WORK:=./work}"; WORK=$(cd "$WORK" && pwd)
F=/opt/freeware
PATH=$F/bin:/usr/bin:/usr/sbin:/etc; export PATH
OBJECT_MODE=64; export OBJECT_MODE
L="-maix64 -pthread -L$X11/lib -L$F/lib -Wl,-bbigtoc -Wl,-blibpath:$X11/lib:$F/lib/pthread/ppc64:$F/lib:/usr/lib:/lib"

mkdir -p "$WORK/sdl"; cd "$WORK/sdl"
CC="gcc -maix64" CFLAGS="-O2 -pthread" CPPFLAGS="-I$X11/include" LDFLAGS="$L" \
AR="ar -X64" NM="/usr/bin/nm -X64 -B" RANLIB="ranlib -X64" MAKE=gmake \
CONFIG_SHELL=$F/bin/bash PKG_CONFIG_PATH="$X11/lib/pkgconfig:$X11/share/pkgconfig" \
nice -n 19 $F/bin/bash "$SDL/configure" --prefix="$WORK/sdl-inst" --disable-shared --enable-static \
  --x-includes="$X11/include" --x-libraries="$X11/lib" --disable-x11-shared \
  --disable-video-opengl --disable-video-opengles --disable-video-vulkan --disable-video-wayland --disable-video-kmsdrm \
  --disable-altivec --disable-dbus --disable-ime --disable-ibus --disable-fcitx --disable-libudev --disable-hidapi \
  --disable-joystick --disable-haptic --disable-sensor \
  --disable-alsa --disable-pulseaudio --disable-jack --disable-sndio --disable-pipewire --disable-esd --disable-arts --disable-nas
nice -n 19 gmake -j "$JOBS"
gmake install

nice -n 19 cmake -G Ninja -S "$DOOM" -B "$WORK/doom" -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_C_COMPILER=gcc -DCMAKE_C_FLAGS="-maix64 -pthread -I$X11/include" -DCMAKE_EXE_LINKER_FLAGS="$L" \
  -DCMAKE_SKIP_RPATH=ON -DCMAKE_PREFIX_PATH="$WORK/sdl-inst" -DENABLE_SDL2_MIXER=OFF -DENABLE_SDL2_NET=OFF \
  -DCMAKE_DISABLE_FIND_PACKAGE_SampleRate=ON -DCMAKE_DISABLE_FIND_PACKAGE_PNG=ON -DCMAKE_DISABLE_FIND_PACKAGE_FluidSynth=ON
nice -n 19 ninja -C "$WORK/doom" -j "$JOBS" chocolate-doom
mkdir -p "$PREFIX/bin"
cp "$WORK/doom/src/chocolate-doom" "$PREFIX/bin/"
echo "Installed: $PREFIX/bin/chocolate-doom"
