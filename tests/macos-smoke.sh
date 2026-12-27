#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
test "$(uname -s)" = Darwin
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
make
MLX_SCREENSHOT="$tmp/mandelbrot.png" ./fractol mandelbrot
MLX_SCREENSHOT="$tmp/julia.png" ./fractol julia 0.285 -0.01
for frame in "$tmp/mandelbrot.png" "$tmp/julia.png"; do
    test -s "$frame"
    sips -g pixelWidth "$frame" | grep -q 'pixelWidth: 900'
    sips -g pixelHeight "$frame" | grep -q 'pixelHeight: 900'
done
if cmp -s "$tmp/mandelbrot.png" "$tmp/julia.png"; then
    echo "Expected different fractal images" >&2
    exit 1
fi
if ./fractol invalid; then
    echo "Expected invalid fractal to fail" >&2
    exit 1
fi
echo "macOS renderer smoke test passed."
