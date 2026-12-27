<h1 align="center">fract’ol</h1>

<p align="center"><b><i>An interactive fractal explorer written in C with MiniLibX.</i></b></p>

## Mandelbrot and Julia

### Mandelbrot set
![Fractal rendered by the project](https://github.com/riceset/fract-ol/assets/48802655/eff9b775-4cd5-4a28-ade8-6802709f37f5)
![Fractal rendered by the project](https://github.com/riceset/fract-ol/assets/48802655/9a7e3464-1cc7-4bfb-82c5-6ec2e6d1cc30)


### Julia set
![Fractal rendered by the project](https://github.com/riceset/fract-ol/assets/48802655/5dae7320-ef11-49de-9869-91f9763ee7da)
![Fractal rendered by the project](https://github.com/riceset/fract-ol/assets/48802655/86275fc7-04a5-4022-bfbb-6aa732ec0da4)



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

The two optional Julia parameters define its complex constant. The implementation uses iterative complex-number calculations to determine pixel colors and includes key-based zoom.

Built as part of the 42 graphics curriculum.
