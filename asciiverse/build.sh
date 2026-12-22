#!/bin/sh
# Builds gnuski. Linux: run inside alpine:3.22 for a fully static binary
# (ncurses linked in); macOS: run on the runner with CC_ARCH set to x86_64
# or arm64, linking the system's ncurses.
#   docker run --rm -v "$PWD":/src -w /src alpine:3.22 sh asciiverse/build.sh
# Leaves ./gnuski. Upstream's Makefile is one gcc line; its variables are
# overridden here rather than patched.
set -eu
if [ -n "${MSYSTEM:-}" ]; then
  # Windows (MSYS2): against PDCurses in the console, linked statically
  # (asciiverse/win-pdcurses.sh); asciiverse/win/ncurses.h stands in for
  # <ncurses.h>, and winpthreads gives clock_gettime()
  sh asciiverse/win-pdcurses.sh
  pdc=$(cygpath -m "$PWD/build/pdcurses"); aw=$(cygpath -m "$PWD/asciiverse")
  rm -f gnuski.exe
  "${CC:-cc}" -std=gnu11 -O2 -DPDC_WIDE -DPDC_FORCE_UTF8 -I"$pdc" -I"$aw/win" \
    -include "$aw/win-compat.h" -o gnuski.exe main.c objects.c "$pdc/pdcurses.a" -static -lpthread
  strip gnuski.exe
  exit 0
elif [ -f /etc/alpine-release ]; then
  apk add --no-cache build-base ncurses-dev ncurses-static >/dev/null
  libs="-static -lncursesw"
else
  libs="-lncurses"
fi
cc="cc${CC_ARCH:+ -arch $CC_ARCH}"
rm -f gnuski
make CC="$cc" FLAGS="-O2 -Wall -o gnuski" LIBS="$libs"
strip gnuski
