<h1 align="center">fract’ol</h1>

<p align="center"><b><i>An interactive fractal explorer written in C with MiniLibX.</i></b></p>

## Fresh renders

<p align="center">
  <img src="docs/assets/macos-mandelbrot.png" width="48%" alt="Mandelbrot set in the original rainbow palette">
  <img src="docs/assets/macos-julia.png" width="48%" alt="Julia set with constant −0.8 + 0.156i">
</p>
<p align="center"><img src="docs/assets/macos-julia-spiral.png" width="55%" alt="Julia set with constant −0.7 + 0.27015i"></p>

*Actual frames captured from this project's renderer running on Apple Silicon on 27 December 2026. The native framebuffer export is in the [macOS support PR](https://github.com/riceset/fract-ol/pull/1).*

## Getting started

This repository uses the Linux MiniLibX implementation. Build on Linux with a C compiler, Make, and X11 development libraries (including the X11 headers). On macOS, use a compatible Linux environment rather than assuming the Linux library links natively.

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

The two Julia parameters define its complex constant. The implementation uses iterative complex-number calculations to determine pixel colors and includes key-based zoom.

Built as part of the 42 graphics curriculum.
