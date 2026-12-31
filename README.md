<p align="center">
  <img src="assets/artery.svg" width="92" height="92" alt="">
</p>
<h1 align="center">Artery</h1>
<p align="center"><strong>Following paths through your filesystem</strong></p>
<p align="center">
  <a href="#build-and-run">Build and run</a> ·
  <a href="#explore-a-scan">Explore a scan</a> ·
  <a href="#how-artery-counts-space">Disk accounting</a> ·
  <a href="PERFORMANCE.md">Benchmarks</a> ·
  <a href="#contributing">Contributing</a>
</p>

Artery is a read-only desktop disk usage analyzer written in [Blood](https://github.com/anomalyco/blood). Pick a folder or a mounted volume to see where its space goes. Expand branches side by side, jump straight to the largest files, or follow a colored rectangle down to a single file.

Inspired by [WinDirStat](https://windirstat.net/) and [TreeSize](https://www.jam-software.com/treesize), Artery uses Blood’s native **ui.kit** controls and a GPU-rendered treemap. Scanning stays local. Artery reads filesystem metadata and leaves file contents alone.

![Artery with an expanded Video folder, a ranked file list and a treemap of a sample media library](assets/artery.png)

*The Linux desktop app in Logical mode. The [sample library](scripts/sample.py) uses sparse files to demonstrate large sizes.*

In a [warm Linux benchmark](PERFORMANCE.md), Artery scanned one million files, indexed their extensions and prepared the first treemap in a median **724 ms**. Actual times depend on the drive, filesystem and cache state.

## Build and run

Install [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28) and Git. Keep the compiler’s `std-store` alongside the executable. The first dependency fetch needs network access. From a source archive, start in the extracted folder. To clone the repository instead, run the following.

```sh
git clone https://github.com/Hubert-Rybak/artery.git
cd artery
blood --version
```

### Linux

Tested on Debian 13 x86-64 with Clang 19, X11 and Mesa Vulkan. Blood also supplies a Wayland backend. Install a Vulkan driver for your GPU or use Mesa’s software renderer.

```sh
sudo apt install clang-19 lld-19 curl unzip patchelf mesa-vulkan-drivers \
  libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev \
  libfreetype-dev libharfbuzz-dev libfontconfig-dev
./scripts/build-linux.sh
./build/artery "$HOME"
```

The [build script](scripts/build-linux.sh) downloads and verifies wgpu-native v29.0.1.1 for x86-64 or ARM64, then builds a release binary. Keep `libwgpu_native.so` beside `artery` when moving it. Set `CC` to select a newer Clang. Blood defaults to x86-64-v3 on x86-64. Set `BLOOD_CPU=generic` before building to support older processors.

Linux uses a built-in folder browser. Paste a path and choose **Go** to browse it, or **Scan folder** to start immediately. **Reveal** uses `/usr/bin/dbus-send` and the desktop’s `org.freedesktop.FileManager1` service.

#### Linux packages

After building, run [`./scripts/package-linux.sh`](scripts/package-linux.sh) for a portable archive in `build/`. With `dpkg-deb` installed, the same command creates a Debian package with the [desktop launcher](packaging/artery.desktop) and [icon](assets/artery.svg). The script reads third-party notices from the Blood SDK. Set `BLOOD_SDK` to the extracted SDK directory if your installation keeps them elsewhere.

To run a portable build, unpack the archive and launch `./artery` inside the extracted directory. To install the x86-64 Debian package, run `sudo apt install ./artery_0.1.0_amd64.deb` from the directory containing the package.

### macOS

Targeted at Apple Silicon, macOS 15+ and Xcode Command Line Tools 16.3+. The macOS build has not been run on hardware yet.

```sh
blood pkg fetch
blood build --release --frozen -o artery
./artery "$HOME"
```

### Windows

Blood’s Windows backend is experimental. Use x64 Windows 10 or 11, Visual Studio Build Tools with Desktop development with C++, a Windows SDK, Clang 19+ and LLD. See the [Blood Windows guide](https://github.com/anomalyco/blood/blob/v0.0.28/docs/windows-bootstrap.md). Run in a Developer PowerShell with the x64 tools active.

```powershell
blood pkg fetch
blood build --release --frozen -o artery.exe
.\artery.exe "$HOME"
```

Artery targets Win32, Direct3D 12 and DirectWrite through Blood. Windows execution still needs verification.

## Explore a scan

With no argument Artery starts at your home folder. Pass a directory as the first argument to start elsewhere. Choose **Open folder** to switch roots.

| Goal | Action |
| --- | --- |
| Compare branches | Click a chevron in **Contents** to expand or collapse a directory in place. |
| Zoom | Click a folder name or its map header. Click a parent in the path bar to jump back. **Up** selects the folder you just left, and **Root** returns to the start. |
| Find a large file | Open **Largest files** to rank all descendants of the current folder. Search by filename or click the column header to change the sort. |
| Compare extensions | Open **File types** and select an extension. Legend colors filter by broader category. |
| Inspect a path | Hover to preview it. Click a file or right-click an entry to select it, then choose **Details** for its full path, exact sizes, modification time and hard-link information. |
| Locate an item | Use **Copy path**, **Reveal** in your file manager, or **Show in folder** to jump to the containing folder inside Artery. |
| See what was missed | Click the errors and exclusions count to review affected paths. Select one to locate it in the tree. |
| Refresh | **Rescan** starts again at the scan root. **Stop scan** keeps the previous completed snapshot. |

**Shortcuts** &nbsp; Ctrl/Cmd+O opens a folder, Ctrl/Cmd+I shows details, Alt+Up goes to the parent, F5 rescans and Escape stops a scan or dismisses a filter or panel. Page Up, Page Down, Home and End move through long lists.

### Reading the map

Area compares the sizes of positive-sized entries. The current directory’s own overhead has no tile. Colors identify file categories. Folder headers surround nested tiles, and a collapsed folder takes the color of its largest category by bytes. Small siblings share a tile. Select a group or a numbered range to inspect its members in the list. Items with zero bytes remain in the list.

## How Artery counts space

- **On disk** measures allocated blocks, including directory overhead where reported. **Logical** measures apparent file lengths. A sparse file can be huge in one view and nearly absent in the other.
- Switching modes preserves the selected path, search and file type filter. A numbered range closes when the size ranking changes.
- Hidden entries are included. Symbolic links are listed separately in **Contents** and their targets are never followed. Artery stays on the starting filesystem and skips kernel virtual filesystems. Scan another mount directly to inspect it.
- Hard-linked data is charged once. Shared bytes can belong to a common ancestor, so immediate child totals need not add up to the parent. Snapshots, compression and copy-on-write sharing can also make allocated bytes differ from space you could reclaim.
- A scan is a point-in-time estimate. Files can change while the scanner runs. Read errors leave a partial result and are reported in the window.

## Under the hood

Artery uses the [bdu scanner](vendor/bdu/README.md) from Blood 0.0.28. It runs in a background task with work stealing, descriptor-relative traversal and a compact arena of names and node IDs. The UI receives progress while the worker builds the extension index and initial map. Navigating a completed scan uses the in-memory tree.

The [virtual list](src/scroll.blood) draws just the visible rows. [Treemap layout](src/map.blood) uses weighted binary splits and bounded nesting. [Search](src/actions.blood) filters previously ranked IDs in place as a query grows. See [performance notes](PERFORMANCE.md) for measurements and the standalone benchmark.

## Contributing

Bug reports and focused changes are welcome. Include the OS, Blood version, size mode, and a small reproduction. Replace private paths with synthetic names before sharing screenshots or logs.

```sh
blood pkg fetch
blood check --frozen
blood lint src/
blood test --engine native
```

The tests cover real temporary trees, links, zero-sized entries, grouped tiles, sort and search behavior, tree expansion, and scroll bounds. For UI changes, exercise a small window, an empty directory and a directory with many entries. Keep `package.lock` with changes to the dependency graph.

To recreate the screenshot, run `python3 scripts/sample.py ./Workspace` on a filesystem that supports sparse files. Start Artery on `./Workspace`, choose **Logical** and expand **Video**. The script requires a new directory. Its 36 files have about 38 GiB of apparent size.

## Credits and licensing

Blood, its UI toolkit and bdu are distributed under the [Blood project’s MIT license](vendor/bdu/LICENSE). Linux rendering uses [wgpu-native](https://github.com/gfx-rs/wgpu-native) under [MIT](packaging/wgpu-native/LICENSE.MIT) or [Apache 2.0](packaging/wgpu-native/LICENSE.APACHE). Artery’s own source has no project license selected yet.
