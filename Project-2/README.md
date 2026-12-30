# Project 2: Multithreaded Hashing and Amdahl's Law

This project splits the hashing workload from [Project 1](../Project-1/) across CPU threads, measures how it scales from 1 to 80 threads, and compares the result with Amdahl's law.

**Result:** speedup peaked at **8.24x with 32 threads**, then leveled off.

![Speedup vs thread count](speedup.png)

## How it works

`hash-04.cpp` memory-maps the input file. Each thread takes the next record while holding a mutex, computes its hash without the lock, then stores the result.

`timed.cpp` adds timers around the serial sections.

## Results

| Threads | Wall clock (s) | User (s) | System (s) | Speedup |
|:--:|--:|--:|--:|--:|
| 1 | 14.33 | 13.69 | 0.50 | 1.00 |
| 2 | 7.63 | 14.15 | 0.59 | 1.88 |
| 3 | 5.93 | 16.02 | 0.68 | 2.42 |
| 4 | 4.66 | 16.22 | 0.78 | 3.08 |
| 5 | 3.82 | 16.02 | 0.93 | 3.75 |
| 6 | 3.37 | 16.59 | 1.02 | 4.25 |
| 7 | 2.96 | 16.49 | 1.07 | 4.84 |
| 8 | 2.74 | 16.69 | 1.20 | 5.23 |
| 16 | 1.99 | 18.33 | 2.96 | 7.20 |
| 24 | 1.85 | 18.64 | 7.66 | 7.75 |
| **32** | **1.74** | 18.39 | 16.22 | **8.24** |
| 40 | 1.88 | 17.97 | 21.03 | 7.62 |
| 48 | 1.85 | 17.55 | 28.94 | 7.75 |
| 56 | 1.83 | 17.71 | 37.13 | 7.83 |
| 64 | 1.87 | 17.48 | 44.00 | 7.66 |
| 72 | 1.86 | 17.71 | 53.49 | 7.70 |
| 80 | 1.87 | 17.70 | 42.44 | 7.66 |

## Analysis

**Scaling is close to linear at first.** From 1 to 7 threads, each added thread contributes about 0.64x of speedup: (4.84 - 1.00) / (7 - 1).

**Then contention takes over.** User time stays between 14 and 19 seconds, while system time grows from 0.5 to more than 40 seconds. The extra threads mostly add operating system overhead, which is consistent with threads waiting on the shared mutex.

### Amdahl's law

With a parallel fraction *p*, the best possible speedup on *n* threads is:

$$ \text{speedup} = \frac{1}{(1 - p) + \frac{p}{n}} $$

Timing the serial sections on the 1,000-record sample gave a serial fraction of 0.249%, which predicts:

$$ \frac{1}{0.00249 + \frac{0.99751}{16}} \approx 15.42 \text{ on 16 threads} $$

The measured speedup on 16 threads was 7.20x, less than half of that. Three things explain the gap:

- Amdahl's law assumes threads never wait for each other, but here they share a mutex.
- The serial fraction came from the small sample, while the speedups came from the full dataset.
- The original output timer stopped immediately because its object was never named, so the serial fraction was underestimated. `timed.cpp` now has the fix, but the figures above predate it.

Working backward from the measured 7.20x gives an effective serial fraction of about 8%.

## Build and run

With the included 1,000-record sample:

```bash
make DATA_PATH='"\".\""'
./hash-04 8      # 8 threads
./timed 8        # 8 threads, with timing output
```

`runTrials.sh` produces the results table and `plot_speedup.py` draws the chart.

The results were recorded before a later fix to a race condition, where a thread could read past the last record.
