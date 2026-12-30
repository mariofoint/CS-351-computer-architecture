# CS-351: Computer Architecture

Performance projects from CS-351 at Sonoma State University (Spring 2025, instructor Dave Shreiner). They cover I/O and memory benchmarking, CPU threading, GPU shaders and CUDA.

| Project | What it covers | Key result |
|---|---|---|
| [1: Hash benchmarking](Project-1/) | Five ways to read and hash the same data | Binary input ran about 20x faster than text parsing |
| [2: Multithreaded hashing](Project-2/) | `std::thread` scaling and Amdahl's law | 8.24x speedup, peaking at 32 threads |
| [3: Procedural WebGL](Project-3/) | Shapes generated entirely in a vertex shader | Triangle, polygon and rotating star with no vertex buffers |
| [4: CUDA](Project-4/) | GPU `iota` and a fractal renderer | The GPU rendered the fractal 6.7x faster than one CPU thread, but lost on `iota` |

<img src="Project-4/julia.png" alt="Fractal rendered by the CUDA program" width="380"> <img src="Project-2/speedup.png" alt="Speedup vs thread count" width="560">

## Built with

C++20, CUDA, WebGL 2 and GLSL, Make, Bash, Python and Matplotlib

## Getting started

Each folder has its own README with build steps.

```bash
git clone https://github.com/mariofoint/CS-351-computer-architecture.git
cd CS-351-computer-architecture
```

- **Projects 1 and 2** need Linux, Make and a C++20 compiler. A 1,000-record sample, `Project-2/Data.bin`, is included.
- **Project 3** runs in any browser that supports WebGL 2.
- **Project 4** needs an NVIDIA GPU and the CUDA Toolkit for the `.gpu` programs. The `.cpu` versions need only a C++ compiler.

## Credits

The course supplied starter code, including the Project 1 hash programs, the Project 2 threaded program, the Project 4 CPU versions and CUDA scaffolding, the Makefiles and helper headers. My work is the CUDA kernels, the shaders, the timing instrumentation, the benchmarks and the analysis.

## Author

Mario Lucido · [Portfolio](https://mariofoint.github.io/)
