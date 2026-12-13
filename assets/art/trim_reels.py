"""Losslessly trim transparent padding from the exported reel PNGs."""

import json
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parent
BORDER = 2


def trim(folder: Path) -> None:
    manifest = json.loads((folder / "manifest.json").read_text())
    metadata = folder / "trim.json"
    previous = json.loads(metadata.read_text()) if metadata.exists() else {}
    result = {}
    groups = manifest.get("phases", {"default": manifest})
    files = {
        frame["file"]
        for group in groups.values()
        for clip in group["animations"].values()
        for frame in clip["frames"]
    }
    for name in sorted(files):
        path = folder / name
        if not path.is_file():
            continue
        importer = path.with_suffix(".png.import")
        if importer.exists() and "\ncompress/mode=0\n" not in importer.read_text():
            continue
        with Image.open(path) as source:
            image = source.convert("RGBA")
        if name in previous and list(image.size) == previous[name][2:4]:
            result[name] = previous[name]
            continue
        bounds = image.getchannel("A").getbbox()
        if bounds:
            x, y, right, bottom = bounds
            box = (max(0, x - BORDER), max(0, y - BORDER),
                   min(image.width, right + BORDER), min(image.height, bottom + BORDER))
        else:
            box = (0, 0, 1, 1)
        if box == (0, 0, image.width, image.height):
            continue
        cropped = image.crop(box)
        result[name] = [*box[:2], *cropped.size, *image.size]
        cropped.save(path)
    metadata.write_text(json.dumps(result, separators=(",", ":")) + "\n")


if __name__ == "__main__":
    for kind in ("boss", "fx", "hero"):
        trim(ROOT / kind)
