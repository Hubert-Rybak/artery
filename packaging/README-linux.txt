Artery
Following paths through your filesystem

Open a terminal here and run ./artery or ./artery "/path/to/a/folder".
The default folder is your home directory. Keep libwgpu_native.so next
to the executable. No installation or administrator privileges are needed.

Artery reads local file metadata. It never removes or changes scanned files.
Click a folder to zoom in, or its chevron to expand a branch. Click a file
and select Details for exact sizes. Press Ctrl+O to scan another folder,
F5 to rescan and Escape to stop or return.

This build targets Linux with glibc 2.38 or newer. It requires an X11 or
Wayland session, Vulkan, FreeType, HarfBuzz, Fontconfig, xkbcommon and XCB.
Mesa's Vulkan software renderer works on systems without a supported GPU.
Reveal needs dbus-send and a file manager serving org.freedesktop.FileManager1.

See licenses/ for the Blood and wgpu-native notices. No project license
has been selected for Artery itself.
