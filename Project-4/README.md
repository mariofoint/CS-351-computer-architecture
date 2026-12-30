# Project 4: CUDA Programming

Two CUDA programs compared with CPU versions: a parallel `std::iota` and a fractal renderer.

## Fractal renderer

`julia.cu` renders a 1024 x 1024 image with one GPU thread per pixel, in blocks of 32 x 32. Each thread iterates `z = z² + c` up to 1,000 times and picks a color from the number of steps it takes to escape.

<img src="julia.png" alt="Mandelbrot set rendered with CUDA" width="512">

The course named this program "Julia". Because it starts at `z = 0` and uses the pixel position as `c`, the image it draws is the Mandelbrot set. A Julia set would fix `c` and start `z` at the pixel position.

## `iota`: GPU vs CPU

`iota` fills an array with consecutive values. `iota.cu` does this with a CUDA kernel, and `iota.cpp` uses the standard library.

| Array length | GPU wall clock (s) | CPU wall clock (s) |
|---:|---:|---:|
| 10 | 0.28 | 0.00 |
| 100 | 0.20 | 0.00 |
| 1,000 | 0.20 | 0.00 |
| 10,000 | 0.21 | 0.00 |
| 100,000 | 0.20 | 0.00 |
| 1,000,000 | 0.21 | 0.00 |
| 5,000,000 | 0.24 | 0.02 |
| 100,000,000 | 0.86 | 0.59 |
| 500,000,000 | 3.51 | 2.96 |
| 1,000,000,000 | 6.89 | 5.85 |
| 5,000,000,000 | 48.15* | 37.17 |

\* Recorded with a 32-bit index that overflows past about 2.1 billion elements, so this run did not fill the whole array. The kernel now uses a 64-bit index, but the timing has not been repeated.

### Why the GPU did not win

I expected the GPU to pull ahead at around a million elements, but the CPU was faster at every size.

- **Startup cost:** even the smallest runs take about 0.2 seconds on the GPU.
- **Too little work:** `iota` does one addition per element, so there is little computation to speed up.
- **Memory transfer:** the program copies the full array to the GPU and back. The first copy is unnecessary, because the kernel overwrites every value.

The fractal is a better fit for a GPU: each pixel needs up to 1,000 iterations and only three bytes are copied back.

## Build and run

```bash
make iota.cpu julia.cpu     # CPU versions, any C++ compiler
make iota.gpu julia.gpu     # GPU versions, needs the CUDA Toolkit

./iota.gpu 1000000
./julia.gpu                 # writes julia.ppm
```

`./runTrials.sh ./iota.gpu` runs the full set of `iota` sizes.

On Windows, double-click `run-windows.bat`. It builds everything with Visual Studio and the CUDA Toolkit, times both versions, and writes `results.md`.
