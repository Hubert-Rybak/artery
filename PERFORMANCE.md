# Measuring Artery

The [Blood benchmark](src/bench.blood) measures the same tree walk, extension index, root folder summary and initial treemap used in the desktop app. It includes the worker’s live summaries and file identity tracking. It excludes process startup, window creation, display sampling, GPU rendering, volume capacity queries and the optional ranking of all descendants when you open **Largest files**.

## Run it on a folder

With [Blood and the build prerequisites](BUILDING.md#prerequisites) installed, run these commands from the checkout.

```sh
blood pkg fetch
blood build artery.bench.main --release --frozen -o artery-bench
./artery-bench "$HOME"
./scripts/measure.sh "$HOME"
```

The executable prints counts, allocated and logical bytes, and three durations in microseconds. The [measurement script](scripts/measure.sh) makes one warm-up pass followed by five separate runs, then prints the median of the five sums. It accepts several directory paths. Review the error and exclusion counts before comparing totals.

| Field | Work measured |
| --- | --- |
| `scan_us` | Read metadata, build the node and name arenas, account for hard links and roll sizes up the tree. |
| `index_us` | Intern file extensions, order the root’s immediate children and calculate file type totals and directory colors. |
| `map_us` | Build the initial nested tile groups and their weights. The window computes geometry at its current size. |

## Warm filesystem measurements

These are local measurements of the Artery 1.1.0 scanner and benchmark on Debian 13 x86-64, overlayfs, an AMD EPYC 9V74 with a four-CPU quota, Blood 0.0.28 and Clang 19.1.7. The benchmark used Blood’s standard release settings. Times are milliseconds. Individual columns show independent medians, so their sum can differ from the median total.

| Layout | Walk | Index | Map | Total | Fastest to slowest |
| --- | ---: | ---: | ---: | ---: | ---: |
| 100,000 files in one directory | 129.3 | 19.6 | 2.86 | **152.5** | 112.8–160.3 |
| 100,000 files in 1,000 directories | 64.6 | 2.9 | 0.05 | **68.7** | 66.1–77.9 |
| 1,000,000 files in 1,000 directories | 708.6 | 30.9 | 0.37 | **739.8** | 650.4–857.4 |

The headless benchmark peaked at **79.4 MiB** resident memory, measured with Linux `getrusage` for the child process. The desktop app also holds window and renderer resources. During a rescan it retains the previous tree so you can cancel without losing it.

### Inputs

- Both 100,000-file trees contained one byte per file. File names used eight decimal digits starting at zero, cycling through `mp4 txt mov md blood PDF so zip js gif`. The second tree used one numbered directory per 100 files.
- The million-file tree used directories `0000` through `0999`. Each held 1,000 names such as `0042-0000.jpg` through `0042-0999.pdf`, cycling through `jpg mp4 txt json cpp TS mov md zip pdf`. Every hundredth file, including the first in each folder, contained 4,096 bytes. The other 990,000 files were empty.
- All runs completed with zero errors and exclusions. Allocated totals were 412,565,504, 413,716,480 and 77,860,864 bytes respectively, matching `du -sB1` on these Linux fixtures. The million-file logical total was 40,960,000 bytes.

Cache state, device latency, filesystem, mount options, concurrent activity and the shape of the tree all matter. Cold drives and network shares can take considerably longer. The [sparse screenshot sample](scripts/sample.py) is useful for visual checks but too small to benchmark throughput.

## Keeping the interface responsive

- The scanner shares bounded per-worker summaries with the window. A fixed-size heap tracks the largest files in the root. Progress and cancellation checks run between directory batches so a large flat folder can update before it finishes.
- Names stay in a compact byte arena. A parallel array uses eight bytes per entry to check identities before permanent deletion. A short ASCII suffix cache checks the entire normalized key before reuse. Longer or non-ASCII suffixes use the full string table.
- Directory summaries use an explicit stack. The active folder retains file IDs, and sorting all descendants is deferred until requested.
- The list draws visible rows only. Longer queries narrow previously sorted results in place. The treemap bounds nesting and combines small siblings into selectable groups.
