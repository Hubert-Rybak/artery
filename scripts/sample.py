"""Generate a small, synthetic filesystem for exploring Artery in Logical mode."""
from pathlib import Path
import sys

library = {
    "Video": {"Coastline.mov": 6930, "Opening shot.mp4": 3720, "Night drive.mp4": 2180,
              "Titles.mov": 1130, "Interview.mkv": 890, "Trailer.webm": 450},
    "Photography": {"Contacts.psd": 2910, "Panorama.tiff": 1870, "Studio.psd": 1360,
                    "Retouched.tif": 1100, "Landscape.raw": 780, "Poster.png": 380},
    "Backups": {"Desktop.zip": 3400, "Projects.tar.gz": 1240, "Photos.7z": 1080},
    "Music": {"Recordings.wav": 1260, "Live mix.flac": 1150, "Sessions.wav": 732, "Demo.aiff": 420},
    "Downloads": {"System.iso": 1070, "Installer.exe": 590, "Fonts.zip": 225, "Annual report.pdf": 162},
    "Documents": {"Portfolio.pdf": 815, "Research.pdf": 408, "Presentation.pptx": 275},
    "Projects": {"Textures.psd": 580, "Showreel.mp4": 310, "Assets.zip": 195},
    "Applications": {"Studio.app": 530, "Player.app": 270},
    "Records": {"Catalog.db": 390, "History.csv": 176},
    "Source": {"Bundle.js": 154, "Dataset.json": 120, "Index.html": 8},
}
root = Path(sys.argv[1])
root.mkdir()
for name, files in library.items():
    folder = root / name
    folder.mkdir()
    for filename, mib in files.items():
        with (folder / filename).open("xb") as file:
            file.truncate(mib * 1024**2)
