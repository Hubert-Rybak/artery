# Building Artery

For a ready-to-run app, [download Artery from GitHub Releases](https://github.com/Hubert-Rybak/artery/releases/latest). These instructions are for contributors.

## Prerequisites

Install [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28) and Git. Keep the compiler’s `std-store` alongside the executable. The first dependency fetch needs network access. Start in the extracted source directory, or clone the repository with Git.

```sh
git clone https://github.com/Hubert-Rybak/artery.git
cd artery
blood --version
```

## Linux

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

### Linux packages

After building, run [`./scripts/package-linux.sh`](scripts/package-linux.sh) for a portable archive in `build/`. With `dpkg-deb` installed, the same command creates a Debian package with the [desktop launcher](packaging/artery.desktop) and [icon](assets/artery.svg). The script reads third-party notices from the Blood SDK. Set `BLOOD_SDK` to the extracted SDK directory if your installation keeps them elsewhere.

To run a portable build, unpack the archive and launch `./artery` inside the extracted directory. To install a locally built Debian package, run `sudo apt install ./build/artery_*.deb` with a single package in the directory.

## macOS

Use an Apple Silicon Mac with macOS 15+ and Xcode Command Line Tools 16.3 or newer.

```sh
blood pkg fetch
blood build --release --frozen -o artery
./artery "$HOME"
```

## Windows

Blood’s Windows backend is experimental. Use x64 Windows 10 or 11, Visual Studio Build Tools with Desktop development with C++, a Windows SDK, Clang 19+ and LLD. See the [Blood Windows guide](https://github.com/anomalyco/blood/blob/v0.0.28/docs/windows-bootstrap.md). Run the [Windows build script](scripts/build-windows.ps1) from PowerShell 7.3+ with the x64 Visual Studio developer environment active.

```powershell
.\scripts\build-windows.ps1 -Test
.\build\Artery.exe "$HOME"
```

The script checks the lockfile and creates a temporary Blood workspace for the native tests and build. Blood 0.0.28 rejects inline assembly in Windows SDK headers when compiling external UI packages. The workspace uses the Win32 UI from the exact Blood commit recorded in the lockfile and leaves the source checkout and SDK cache unchanged.

Artery uses Win32, Direct3D 12 and DirectWrite. The [release script](.github/release/windows.ps1) packages the app with the Microsoft Visual C++ runtime DLL from Visual Studio. It uses Inno Setup 6 for the per-user installer.

## Tests

On Windows, pass `-Test` to the build script above. On Linux and macOS, run these checks from the repository root.

```sh
blood pkg fetch
blood check --frozen
blood lint src/
blood test --engine native
```

The tests cover startup, live summaries, cancellation, real temporary trees, links, zero-sized entries, grouped tiles, sorting, search, tree expansion and scrolling. Deletion tests use temporary directories and include protected roots, changed contents, replacement files, Unicode names and external link targets. Use disposable fixtures for manual deletion checks. For UI changes, exercise a small window, an empty directory and a directory with many entries. Keep `package.lock` with changes to the dependency graph.

To recreate the screenshot, run `python3 scripts/sample.py ./Workspace` on a filesystem that supports sparse files. Start Artery on `./Workspace`, choose **Logical** and expand **Video**. The script requires a new directory. Its 36 files have about 38 GiB of apparent size.

## Creating a release

The [Desktop release workflow](.github/workflows/release.yml) builds on GitHub-hosted Windows x64, macOS ARM64, Linux x64 and Linux ARM64 runners. It verifies the SDK checksums, runs the native tests and packages each build. The Windows job installs the setup executable into a temporary directory, the macOS job verifies the extracted app’s signature, and each Linux job opens both packages under Xvfb, cancels a deletion and then confirms it on a disposable directory. The Linux jobs also capture the startup chooser. The packaged apps render a scan of the repository’s `assets` directory. The workflow saves those screenshots separately for review, skipping the render on Mac runners without a Metal device.

1. Update the version in [package.blood](package.blood) and review [the release notes](packaging/release-notes.md). Keep the `@TAG@` placeholder in asset URLs.
2. Push the changes to `master`. A packaging change triggers a preview build. You can also use **Run workflow** in [GitHub Actions](https://github.com/Hubert-Rybak/artery/actions/workflows/release.yml) to test a branch.
3. Once the preview succeeds, push the matching version tag, such as `v1.1.0`, at the tested commit. Tag builds run from scratch. Only a tag push can publish an official release.
4. The publish job requires all seven packages. It generates `SHA256SUMS.txt`, uploads a draft, downloads the files again and compares them byte for byte before publication. A rerun can repair a draft. It refuses to overwrite an existing public release.

When upgrading Blood, update [workspace.blood](workspace.blood), the [SDK checksums](.github/release/blood.sha256), the [Windows source pin](scripts/build-windows.ps1), [the scanner snapshot](vendor/bdu/README.md) and the dependency lock together.
