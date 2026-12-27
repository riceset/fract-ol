<h1 align="center">fract’ol</h1>

<p align="center"><b><i>An interactive fractal explorer written in C with MiniLibX.</i></b></p>

## Live render output

<p align="center">
  <img src="docs/assets/macos-mandelbrot.png" width="48%" alt="Mandelbrot set with the original rainbow palette">
  <img src="docs/assets/macos-julia.png" width="48%" alt="Julia set for 0.285 - 0.01i">
</p>

These PNG frames come directly from the original fractal renderer running natively on Apple Silicon macOS.

## Historical Mandelbrot and Julia captures

### Mandelbrot set
![Fractal rendered by the project](https://github.com/riceset/fract-ol/assets/48802655/eff9b775-4cd5-4a28-ade8-6802709f37f5)
![Fractal rendered by the project](https://github.com/riceset/fract-ol/assets/48802655/9a7e3464-1cc7-4bfb-82c5-6ec2e6d1cc30)


### Julia set
![Fractal rendered by the project](https://github.com/riceset/fract-ol/assets/48802655/5dae7320-ef11-49de-9869-91f9763ee7da)
![Fractal rendered by the project](https://github.com/riceset/fract-ol/assets/48802655/86275fc7-04a5-4022-bfbb-6aa732ec0da4)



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
MLX_SCREENSHOT=julia.png ./fractol julia 0.285 -0.01
sh tests/macos-smoke.sh
```

The export mode writes the original rendered framebuffer to PNG without opening a window. The interactive renderer uses the same buffer.

Built as part of the 42 graphics curriculum.
