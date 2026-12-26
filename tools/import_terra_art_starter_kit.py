#!/usr/bin/env python3
"""Import the curated Essencebound Terra Art Starter Kit into a Godot project."""
from __future__ import annotations
import argparse
import json
import zipfile
from pathlib import Path, PurePosixPath

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--archive", required=True, help="Path to Essencebound_Terra_Art_Starter_Kit.zip")
    parser.add_argument("--project-root", default=".", help="Essencebound repository root")
    args = parser.parse_args()
    archive = Path(args.archive).expanduser().resolve()
    root = Path(args.project_root).expanduser().resolve()
    target = root / "godot" / "assets" / "terra"
    if not archive.is_file():
        parser.error(f"Archive does not exist: {archive}")
    target.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(archive) as zf:
        manifest = json.loads(zf.read("asset_manifest.json"))
        written = []
        for item in manifest.get("contents", []):
            rel = PurePosixPath(item["path"])
            if rel.is_absolute() or ".." in rel.parts:
                raise ValueError(f"Unsafe archive path: {rel}")
            destination = target.joinpath(*rel.parts)
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_bytes(zf.read(str(rel)))
            written.append({"path": str(destination.relative_to(root)), "source": item["source"]})
    report = {
        "project": "Essencebound",
        "source_archive": archive.name,
        "imported_files": len(written),
        "target": str(target.relative_to(root)),
        "items": written,
        "runtime_validation": "not_performed",
        "note": "Assets imported only. TileSet atlas slicing, animation frame definitions, pivots, collision footprints and Godot runtime still require validation."
    }
    report_path = target / "ASSET_IMPORT_REPORT.json"
    report_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(f"Imported {len(written)} files to {target}")
    print(f"Report: {report_path}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
