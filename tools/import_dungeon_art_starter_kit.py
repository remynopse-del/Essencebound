#!/usr/bin/env python3
"""Safely install the user-supplied Essencebound dungeon art starter kit."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
KIT_PREFIX = "Essencebound_Dungeon_Art_Starter_Kit/"
ASSET_PREFIX = KIT_PREFIX + "godot/assets/dungeon/pixel_dungeon/"


def safe_relative(name: str) -> PurePosixPath:
    path = PurePosixPath(name)
    if path.is_absolute() or ".." in path.parts or not path.parts:
        raise ValueError(f"Unsafe archive path: {name}")
    return path


def install(archive_path: Path) -> int:
    with ZipFile(archive_path) as archive:
        names = archive.namelist()
        manifest_name = KIT_PREFIX + "asset_manifest.json"
        if manifest_name not in names:
            raise ValueError("Dungeon art manifest is missing.")
        manifest = json.loads(archive.read(manifest_name))
        expected = {entry["path"].removeprefix("godot/assets/dungeon/pixel_dungeon/"): entry for entry in manifest["files"] if entry["path"].startswith("godot/assets/dungeon/pixel_dungeon/")}
        selected = [name for name in names if name.startswith(ASSET_PREFIX) and not name.endswith("/")]
        if len(selected) != len(expected):
            raise ValueError("Archive contents do not match the asset manifest.")
        destinations: set[Path] = set()
        staged: list[tuple[Path, bytes]] = []
        for name in selected:
            rel = safe_relative(name[len(ASSET_PREFIX):])
            entry = expected.get(rel.as_posix())
            if entry is None:
                raise ValueError(f"Unmanifested asset: {rel}")
            data = archive.read(name)
            if len(data) != int(entry["size_bytes"]):
                raise ValueError(f"Size mismatch: {rel}")
            if hashlib.sha256(data).hexdigest() != entry["sha256"]:
                raise ValueError(f"SHA-256 mismatch: {rel}")
            destination = ROOT / "godot/assets/dungeon/pixel_dungeon" / Path(*rel.parts)
            if destination in destinations:
                raise ValueError(f"Duplicate destination: {destination}")
            destinations.add(destination)
            staged.append((destination, data))
        for destination, data in staged:
            destination.parent.mkdir(parents=True, exist_ok=True)
            temporary = destination.with_suffix(destination.suffix + ".tmp")
            temporary.write_bytes(data)
            temporary.replace(destination)
    return len(staged)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("archive", type=Path, help="Essencebound_Dungeon_Art_Starter_Kit.zip")
    args = parser.parse_args()
    print(f"Installed {install(args.archive)} verified dungeon art files.")
