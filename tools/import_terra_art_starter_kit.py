#!/usr/bin/env python3
"""Safely import the curated Essencebound Terra Art Starter Kit into Godot."""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import tempfile
import zipfile
from pathlib import Path, PurePosixPath
from typing import Any


def _safe_relative_path(value: Any) -> PurePosixPath:
    if not isinstance(value, str) or not value or "\\" in value or "\x00" in value:
        raise ValueError(f"Invalid manifest path: {value!r}")
    rel = PurePosixPath(value)
    if rel.is_absolute() or any(part in {"", ".", ".."} for part in rel.parts):
        raise ValueError(f"Unsafe archive path: {value!r}")
    if rel.parts and re.match(r"^[A-Za-z]:", rel.parts[0]):
        raise ValueError(f"Drive-qualified archive path is not allowed: {value!r}")
    return rel


def _sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def import_archive(archive: Path, project_root: Path) -> dict[str, Any]:
    archive = archive.expanduser().resolve(strict=True)
    root = project_root.expanduser().resolve()
    target = root / "godot" / "assets" / "terra"
    if not archive.is_file():
        raise ValueError(f"Archive is not a regular file: {archive}")

    with zipfile.ZipFile(archive) as zf:
        names = zf.namelist()
        if len(names) != len(set(names)):
            raise ValueError("Archive contains duplicate member names")
        try:
            manifest_bytes = zf.read("asset_manifest.json")
        except KeyError as exc:
            raise ValueError("Archive is missing asset_manifest.json") from exc
        try:
            manifest = json.loads(manifest_bytes)
        except (UnicodeDecodeError, json.JSONDecodeError) as exc:
            raise ValueError("asset_manifest.json is not valid UTF-8 JSON") from exc
        if not isinstance(manifest, dict) or not isinstance(manifest.get("contents"), list):
            raise ValueError("Manifest must contain a contents array")

        planned: list[tuple[PurePosixPath, bytes, str]] = []
        seen: set[str] = set()
        for index, item in enumerate(manifest["contents"]):
            if not isinstance(item, dict) or "path" not in item or "source" not in item:
                raise ValueError(f"Manifest item {index} must contain path and source")
            rel = _safe_relative_path(item["path"])
            normalized = rel.as_posix()
            if normalized in seen:
                raise ValueError(f"Duplicate manifest destination: {normalized}")
            seen.add(normalized)
            try:
                info = zf.getinfo(normalized)
            except KeyError as exc:
                raise ValueError(f"Manifest file is missing from archive: {normalized}") from exc
            if (info.external_attr >> 16) & 0o170000 == 0o120000:
                raise ValueError(f"Symbolic-link archive member is not allowed: {normalized}")
            planned.append((rel, zf.read(info), str(item["source"])))

        if not planned:
            raise ValueError("Manifest contains no files to import")

    target.mkdir(parents=True, exist_ok=True)
    target_real = target.resolve(strict=True)
    if not target_real.is_relative_to(root):
        raise ValueError("Import target resolves outside the project root")
    for rel, _, _ in planned:
        destination = target_real.joinpath(*rel.parts)
        if not destination.parent.resolve().is_relative_to(target_real):
            raise ValueError(f"Destination escapes import directory: {rel}")
        if destination.exists() and destination.is_dir():
            raise ValueError(f"Destination is a directory, expected a file: {rel}")

    report_items = []
    for rel, data, source in planned:
        destination = target_real.joinpath(*rel.parts)
        destination.parent.mkdir(parents=True, exist_ok=True)
        if not destination.parent.resolve().is_relative_to(target_real):
            raise ValueError(f"Destination parent escaped during import: {rel}")
        with tempfile.NamedTemporaryFile(dir=destination.parent, prefix=f".{destination.name}.", delete=False) as tmp:
            tmp.write(data)
            temp_path = Path(tmp.name)
        os.replace(temp_path, destination)
        report_items.append({
            "path": destination.relative_to(root).as_posix(),
            "source": source,
            "size_bytes": len(data),
            "sha256": _sha256(data),
        })

    report = {
        "project": "Essencebound",
        "source_archive": archive.name,
        "imported_files": len(report_items),
        "target": target_real.relative_to(root).as_posix(),
        "items": report_items,
        "runtime_validation": "not_performed",
        "note": "Files imported only. TileSet slicing, animation timing, pivots, collision footprints, scene wiring and Godot runtime still require validation.",
    }
    report_path = target_real / "ASSET_IMPORT_REPORT.json"
    report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive", required=True, help="Path to Essencebound_Terra_Art_Starter_Kit.zip")
    parser.add_argument("--project-root", default=".", help="Essencebound repository root")
    args = parser.parse_args()
    try:
        report = import_archive(Path(args.archive), Path(args.project_root))
    except (OSError, zipfile.BadZipFile, ValueError) as exc:
        parser.error(str(exc))
    print(f"Imported {report['imported_files']} files to {report['target']}")
    print(f"Report: {Path(args.project_root).resolve() / report['target'] / 'ASSET_IMPORT_REPORT.json'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
