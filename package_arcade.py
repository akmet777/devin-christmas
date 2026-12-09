#!/usr/bin/env python3
"""Export the Web build and zip it for Devin Arcade.

    python3 package_arcade.py [--godot /path/to/Godot]

Writes build/web/ (the export plus the Arcade's logo, thumbnail and icon) and
build/crunch-before-christmas-arcade.zip with index.html at the top level.
"""
import argparse
import os
import shutil
import subprocess
import zipfile

ROOT = os.path.dirname(os.path.abspath(__file__))
WEB = os.path.join(ROOT, "build", "web")
ZIP = os.path.join(ROOT, "build", "crunch-before-christmas-arcade.zip")
EXTRAS = ["logo.png", "thumbnail.png", "icon.png"]
LIMITS = {"zip": 50 << 20, "unpacked": 150 << 20, "file": 50 << 20, "files": 400}


def main() -> None:
    global WEB, ZIP
    parser = argparse.ArgumentParser()
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--web", default=WEB, help="export folder")
    parser.add_argument("--zip", default=ZIP, help="zip to write")
    args = parser.parse_args()
    WEB, ZIP = os.path.abspath(args.web), os.path.abspath(args.zip)
    shutil.rmtree(WEB, ignore_errors=True)
    os.makedirs(WEB)
    project = os.path.join(ROOT, "project.godot")
    with open(project, encoding="utf-8") as handle:
        settings = handle.read()
    try:
        subprocess.run([args.godot, "--headless", "--path", ROOT, "--export-release", "Web",
                        os.path.join(WEB, "index.html")], check=True)
    finally:
        # Godot reformats project.godot when it exports; keep the file as written.
        with open(project, "w", encoding="utf-8") as handle:
            handle.write(settings)
    for name in EXTRAS:
        source = os.path.join(ROOT, "arcade", name)
        if os.path.exists(source):
            shutil.copy2(source, os.path.join(WEB, name))
        else:
            print(f"warning: arcade/{name} is missing")
    files = sorted(os.listdir(WEB))
    unpacked = sum(os.path.getsize(os.path.join(WEB, f)) for f in files)
    if os.path.exists(ZIP):
        os.remove(ZIP)
    with zipfile.ZipFile(ZIP, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for name in files:
            archive.write(os.path.join(WEB, name), name)
    packed = os.path.getsize(ZIP)
    for name in files:
        print(f"{os.path.getsize(os.path.join(WEB, name)) / 1e6:8.2f} MB  {name}")
    print(f"{len(files)} files, {unpacked / 1e6:.1f} MB unpacked, {packed / 1e6:.1f} MB zipped -> {ZIP}")
    problems = []
    if packed > LIMITS["zip"]:
        problems.append("zip over 50 MB")
    if unpacked > LIMITS["unpacked"]:
        problems.append("unpacked over 150 MB")
    if len(files) > LIMITS["files"]:
        problems.append("over 400 files")
    problems += [f"{f} over 50 MB" for f in files if os.path.getsize(os.path.join(WEB, f)) > LIMITS["file"]]
    if problems:
        raise SystemExit("Arcade limits: " + ", ".join(problems))


if __name__ == "__main__":
    main()
