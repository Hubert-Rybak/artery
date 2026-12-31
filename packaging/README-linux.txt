Artery
Following paths through your filesystem

Run ./artery to choose a drive or folder. To scan a specific folder
directly, run ./artery "/path/to/a/folder". Keep libwgpu_native.so next
to the executable. No installation or administrator privileges are needed.

The tree and map update as the scan runs. Click to select, double-click
a folder to zoom in, or use its chevron to expand a branch. Details shows
exact sizes. Press Ctrl+O to choose another folder, F5 to rescan and
Escape to stop or return.

After scanning, select a subfolder and choose Delete. Check the exact
path before confirming. Permanent deletion skips the trash and removes
the folder and all of its contents, including hidden files. It cannot
be undone. The scan root is protected.

This build targets Linux with glibc 2.38 or newer. It requires an X11 or
Wayland session, Vulkan, FreeType, HarfBuzz, Fontconfig, xkbcommon and XCB.
Mesa's Vulkan software renderer works on systems without a supported GPU.
Reveal needs dbus-send and a file manager serving org.freedesktop.FileManager1.

See licenses/ for the Blood and wgpu-native notices. No project license
has been selected for Artery itself.
