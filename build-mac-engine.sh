#!/bin/bash
# Builds the Apple Silicon engine from official source, because the ready-made one can't legally be shared
# (it was built with --enable-nonfree). Needs only Apple's command line tools.
#   scripts/build-mac-engine.sh <empty work folder, no spaces in its path>
set -euo pipefail
W="$1"; OUT="$(cd "$(dirname "$0")/.." && pwd)/engine/mac-arm64"; P="$W/out"; J=$(( $(sysctl -n hw.ncpu) - 2 ))
export MACOSX_DEPLOYMENT_TARGET=13.0
mkdir -p "$W" "$P/lib/pkgconfig" "$P/include" "$P/bin"; cd "$W"
get() { [ -d "$1" ] || { curl -fsSL "$2" -o "$1.tgz"; mkdir "$1.new"; tar xzf "$1.tgz" -C "$1.new" --strip-components 1; mv "$1.new" "$1"; }; }
get ffmpeg https://codeload.github.com/FFmpeg/FFmpeg/tar.gz/refs/tags/n6.1.1 &
get x264 https://codeload.github.com/mirror/x264/tar.gz/refs/heads/stable &
get zimg https://codeload.github.com/sekrit-twc/zimg/tar.gz/refs/tags/release-3.0.5 &
wait
ls -la ./*.tgz

( cd x264 && ./configure --prefix="$P" --enable-static --enable-pic --disable-cli --disable-opencl >x264.log && make -j$J >>x264.log 2>&1 && make install >>x264.log ) &
A=$!
# zimg's own build needs autotools, so compile its files directly.
( cd zimg && mkdir -p o
  find src/zimg -name '*.cpp' ! -path '*/x86/*' | xargs -P $J -I{} sh -c 'clang++ -std=c++14 -O2 -DNDEBUG -DZIMG_ARM -Isrc/zimg -c "$1" -o "o/$(echo "$1" | tr / _).o"' _ {}
  rm -f "$P/lib/libzimg.a"; ar rcs "$P/lib/libzimg.a" o/*.o; cp src/zimg/api/zimg.h "$P/include/" ) &
B=$!
wait $A; wait $B

# A stand-in for pkg-config that knows these two libraries.
cat > "$P/bin/pkgc" <<S
#!/bin/sh
for a; do case "\$a" in --version) echo 0.29; exit;; --cflags) echo "-I$P/include"; exit;; --libs) L=1;; *x264*) N=x264;; *zimg*) N="zimg -lc++";; --*) ;; *[a-z]*) case "\$a" in *x264*|*zimg*) ;; *) exit 1;; esac;; esac; done
[ -n "\$N" ] || exit 1
[ -n "\$L" ] && echo "-L$P/lib -l\$N"; exit 0
S
chmod +x "$P/bin/pkgc"
cd ffmpeg
./configure --prefix="$P" --pkg-config="$P/bin/pkgc" --enable-gpl --enable-version3 --enable-libx264 --enable-libzimg --enable-zlib \
  --disable-autodetect --disable-shared --enable-static --disable-doc --disable-ffplay --disable-network --disable-debug \
  --extra-cflags="-I$P/include" --extra-ldflags="-L$P/lib" > configure.log || { tail -20 configure.log; tail -30 ffbuild/config.log; exit 1; }
make -j$J ffmpeg ffprobe > make.log 2>&1 || { grep -E 'error|Undefined' -A5 make.log | head -40; exit 1; }
mkdir -p "$OUT"; cp ffmpeg ffprobe "$OUT/"
"$OUT/ffmpeg" -hide_banner -L | head -5
