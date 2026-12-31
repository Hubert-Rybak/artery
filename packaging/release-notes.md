**Following paths through your filesystem**

Artery 1.1.0 opens with a drive and folder chooser. Pick a location to see the tree and treemap fill in as the scanner works. You can stop a rescan and return to your last completed results.

- Compare sizes in a compact folder tree with expandable branches, size bars and a volume free-space indicator.
- Drag the divider or put the map below the tree. Switch between file type and depth colors, and toggle labels, the legend or 3D shading.
- Click once to select a folder, double-click to zoom in, or use the chevron to expand in place.

**Permanent folder deletion is available after scanning.** Select a subfolder and choose **Delete**. Review the path, size and item count. **Delete permanently** skips the trash and removes everything in that folder, including hidden items. This cannot be undone.

Artery protects the scan root and checks the contents against the scan before removing anything. The progress view counts items checked and items removed separately. If an error interrupts deletion, any items already removed stay deleted. Artery refreshes the scan after each attempt.

### Choose a download

| Platform | Download | Getting started |
| --- | --- | --- |
| Windows 10 or 11, x64 | [Installer](https://github.com/Hubert-Rybak/artery/releases/download/@TAG@/Artery-Windows-x64-Setup.exe) · [Portable ZIP](https://github.com/Hubert-Rybak/artery/releases/download/@TAG@/Artery-Windows-x64.zip) | Run the installer or unzip and open Artery.exe. |
| macOS 15+, Apple Silicon | [App ZIP](https://github.com/Hubert-Rybak/artery/releases/download/@TAG@/Artery-macOS-arm64.zip) | Unzip and move Artery.app to Applications. |
| Linux, x64 | [Debian package](https://github.com/Hubert-Rybak/artery/releases/download/@TAG@/Artery-Linux-x64.deb) · [Portable archive](https://github.com/Hubert-Rybak/artery/releases/download/@TAG@/Artery-Linux-x64.tar.gz) | Install the package or extract and launch the artery executable. |
| Linux, ARM64 | [Debian package](https://github.com/Hubert-Rybak/artery/releases/download/@TAG@/Artery-Linux-arm64.deb) · [Portable archive](https://github.com/Hubert-Rybak/artery/releases/download/@TAG@/Artery-Linux-arm64.tar.gz) | Install the package or extract and launch the artery executable. |

Windows requires Direct3D 12. The Windows builds are unsigned. The macOS app has an ad hoc signature and is not notarized. Your OS may display a security warning. Linux requires glibc 2.38+, X11 or Wayland, and a Vulkan driver.

All packages were built on GitHub Actions. [SHA-256 checksums](https://github.com/Hubert-Rybak/artery/releases/download/@TAG@/SHA256SUMS.txt) are available for each download.
