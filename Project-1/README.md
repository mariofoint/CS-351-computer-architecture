# Project 1: Hash Function Benchmarking

Five C++ programs compute the same 1,000,000 hashes but read the data and manage memory differently. All five produce identical output, so the timing differences come from input and memory handling alone.

## Results

| Program | Input | Buffer | `-g` (s) | `-O2` (s) | Peak memory, `-O2` |
|---|---|---|---:|---:|---:|
| `hash-00` | Text, `ifstream >>` | None | 348.98 | 337.42 | 2.9 MB |
| `hash-01` | Binary, `ifstream::read` | Heap (`new`) | 17.93 | 7.99 | 2.9 MB |
| `hash-02` | Binary, `ifstream::read` | Stack (`alloca`) | 15.77 | 8.33 | 3.5 MB |
| `hash-03` | Binary, `ifstream::read` | Fixed stack array | 16.32 | 8.25 | 3.5 MB |
| `hash-04` | Binary, `mmap` | Memory-mapped file | **14.44** | **7.45** | 5.0 GB |

Times are wall-clock seconds from one run each. Raw output is in [`timing-results.txt`](timing-results.txt) and [`timing-O2.txt`](timing-O2.txt), with charts in the [benchmark spreadsheet](https://docs.google.com/spreadsheets/d/1tNG9vrWuLn6D0Co16cfZzOTQR_sw3dt_qCETI8RTG7U/edit?usp=sharing).

## Analysis

- **Text parsing dominates `hash-00`.** It spends 342 of its 349 seconds in user time, so the cost is converting text to numbers rather than waiting on the disk. Optimizing the program's own code barely helps, because the work happens inside the standard library.
- **Binary input is the biggest win.** Switching from text to binary cut the `-g` time from 349 to 18 seconds.
- **Allocation strategy matters little.** Heap allocation was about 2 seconds slower than `alloca` without optimization. With `-O2`, the three buffered versions were within 0.35 seconds of each other.
- **`mmap` is fastest but shows the highest memory use.** The mapped file's pages count toward the process's resident memory as they are read. They are file-backed, so the operating system can reclaim them.
- **Higher optimization levels added little.** `-O3` and `-funroll-loops` made no meaningful difference over `-O2`.

## Build and run

The full dataset lives on the course server. To try the binary versions with the included sample:

```bash
make DATA_PATH='"\"../Project-2\""' hash-01 hash-02 hash-03 hash-04
./hash-04        # writes hash-04.txt
```

`hash-00` needs a text version of the data, `Data.txt`, which is not included.

With the full dataset, `run-all.sh` times the current build and `run-O2.sh` rebuilds with `-O2` first.
