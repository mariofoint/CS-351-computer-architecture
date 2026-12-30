# Project 4: CUDA Programming

Two CUDA programs compared with single-threaded CPU versions: a fractal renderer and a parallel `std::iota`.

**Result:** the GPU rendered the fractal **6.7x faster** than the CPU, but lost on `iota` at every size.

## Fractal renderer

`julia.cu` renders a 1024 x 1024 image with one GPU thread per pixel, in blocks of 32 x 32. Each thread iterates `z = z² + c` up to 1,000 times and picks a color from the number of steps it takes to escape.

<img src="julia.png" alt="Mandelbrot set rendered with CUDA" width="512">

| Version | Wall clock (s) |
|---|---:|
| CPU, single thread (Ryzen 5 5600H) | 0.721 |
| GPU (RTX 3050 Laptop) | **0.107** |

Each time is the median of three runs of the whole program, including startup and writing the image. The CPU and GPU images match in 99.86% of pixels. The rest differ because of small floating-point differences.

The course named this program "Julia". Because it starts at `z = 0` and uses the pixel position as `c`, the image it draws is the Mandelbrot set. A Julia set would fix `c` and start `z` at the pixel position.

## `iota`: GPU vs CPU

`iota` fills an array with consecutive values. `iota.cu` does this with a CUDA kernel, and `iota.cpp` uses the standard library.

### Course server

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

\* Recorded with a 32-bit index that overflows past about 2.1 billion elements, so this run did not fill the whole array. The kernel now uses a 64-bit index, but this size has not been timed again.

### Laptop

Run with the 64-bit index on a Ryzen 5 5600H and an RTX 3050 Laptop GPU (4 GB). Each time is the median of three runs. Larger arrays did not fit in GPU memory.

| Array length | GPU wall clock (s) | CPU wall clock (s) |
|---:|---:|---:|
| 10 | 0.104 | 0.008 |
| 1,000 | 0.111 | 0.010 |
| 1,000,000 | 0.123 | 0.011 |
| 5,000,000 | 0.125 | 0.017 |
| 100,000,000 | 0.487 | 0.181 |

### Why the GPU did not win

I expected the GPU to pull ahead at around a million elements, but the CPU was faster at every size on both machines.

- **Startup cost:** even the smallest GPU runs take about 0.2 seconds on the server and 0.1 seconds on the laptop.
- **Too little work:** `iota` does one addition per element, so there is little computation to speed up.
- **Memory transfer:** the program copies the full array to the GPU and back. The first copy is unnecessary, because the kernel overwrites every value.

The fractal is a better fit for a GPU, which is why it won there: each pixel needs up to 1,000 iterations and only three bytes are copied back.

## Build and run

```bash
make iota.cpu julia.cpu     # CPU versions, any C++ compiler
make iota.gpu julia.gpu     # GPU versions, needs the CUDA Toolkit

./iota.gpu 1000000
./julia.gpu                 # writes julia.ppm
```

`./runTrials.sh ./iota.gpu` runs the full set of `iota` sizes.

On Windows, double-click `run-windows.bat`. It builds everything with Visual Studio and the CUDA Toolkit, times both versions, and writes `results.md`.
