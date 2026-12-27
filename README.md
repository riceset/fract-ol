<h1 align="center">fract’ol</h1>

<p align="center"><b><i>An interactive fractal explorer written in C with MiniLibX.</i></b></p>

## Fresh renders

<p align="center">
  <img src="docs/assets/macos-mandelbrot.png" width="48%" alt="Mandelbrot set in the original rainbow palette">
  <img src="docs/assets/macos-julia.png" width="48%" alt="Julia set with constant −0.8 + 0.156i">
</p>
<p align="center"><img src="docs/assets/macos-julia-spiral.png" width="55%" alt="Julia set with constant −0.7 + 0.27015i"></p>

*Actual frames captured from this project's renderer running on Apple Silicon on 27 December 2026. The included native framebuffer export uses the same image as the interactive renderer.*

## Getting started

On macOS, install the Xcode command-line tools (`xcode-select --install`). The Makefile selects a native AppKit/CoreGraphics backend; no XQuartz or OpenGL is required. On Linux, it retains the bundled X11 MiniLibX backend (install Clang, Make, X11 and Xext development headers).

```sh
git clone https://github.com/riceset/fract-ol.git
cd fract-ol
make
./fractol mandelbrot
```

Choose the fractal on the command line:

```sh
./fractol mandelbrot
./fractol julia 0.285 -0.01
```

Julia requires two parameters defining its complex constant. The implementation uses iterative complex-number calculations to determine pixel colors.

| Control | Action |
| --- | --- |
| Arrow keys or H/J/K/L | Pan |
| Z / X | Zoom in / out |
| Scroll | Zoom in / out |
| C | Cycle the five color palettes |
| Esc | Close |

## Capture a frame (macOS)

```sh
MLX_SCREENSHOT=mandelbrot.png ./fractol mandelbrot
MLX_SCREENSHOT=julia.png ./fractol julia -0.8 0.156
MLX_SCREENSHOT=julia-spiral.png ./fractol julia -0.7 0.27015
sh tests/macos-smoke.sh
```

The export mode writes the original rendered framebuffer to PNG without opening a window. The interactive renderer uses the same buffer.

Built as part of the 42 graphics curriculum.
