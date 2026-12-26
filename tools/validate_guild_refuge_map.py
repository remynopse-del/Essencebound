#!/usr/bin/env python3
"""Validate Essencebound's GDevelop-friendly Guild Refuge map data."""
from __future__ import annotations
import argparse
import csv
import json
from pathlib import Path


def load_tiles(path: Path, rows_expected: int, cols_expected: int) -> list[list[int]]:
    grid: list[list[int]] = []
    with path.open(newline="", encoding="utf-8") as f:
        for line_no, row in enumerate(csv.reader(f), 1):
            if not row:
                continue
            try:
                values = [int(value) for value in row]
            except ValueError as exc:
                raise ValueError(f"tile row {line_no} contains a non-integer") from exc
            if len(values) != cols_expected:
                raise ValueError(f"tile row {line_no} has {len(values)} columns; expected {cols_expected}")
            if any(value < 0 or value > 114 for value in values):
                raise ValueError(f"tile row {line_no} contains a tile id outside 0..114")
            grid.append(values)
    if len(grid) != rows_expected:
        raise ValueError(f"tile grid has {len(grid)} rows; expected {rows_expected}")
    return grid


def load_blocked(path: Path, cols: int, rows: int) -> set[tuple[int, int]]:
    blocked: set[tuple[int, int]] = set()
    with path.open(newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        if reader.fieldnames != ["column", "row"]:
            raise ValueError("blocked CSV must have column,row headers")
        for line_no, item in enumerate(reader, 2):
            c, r = int(item["column"]), int(item["row"])
            if not (0 <= c < cols and 0 <= r < rows):
                raise ValueError(f"blocked cell at line {line_no} is outside the map: {(c, r)}")
            blocked.add((c, r))
    return blocked


def validate(layout_path: Path, tiles_path: Path, blocked_path: Path) -> list[str]:
    layout = json.loads(layout_path.read_text(encoding="utf-8"))
    cols = int(layout["dimensions"]["columns"])
    rows = int(layout["dimensions"]["rows"])
    grid = load_tiles(tiles_path, rows, cols)
    blocked = load_blocked(blocked_path, cols, rows)

    poi = layout["points_of_interest"]
    ids = [item["id"] for item in poi]
    if len(ids) != len(set(ids)):
        raise ValueError("point-of-interest IDs must be unique")
    for item in poi:
        c, r = item["grid"]
        if not (0 <= c < cols and 0 <= r < rows):
            raise ValueError(f"POI {item['id']} is outside the map")

    for resource in layout["resources"]:
        c, r = resource["grid"]
        if not (0 <= c < cols and 0 <= r < rows):
            raise ValueError(f"resource {resource['id']} is outside the map")

    spawn = tuple(layout["player_spawn"]["grid"])
    if spawn in blocked:
        raise ValueError("player spawn is blocked")

    poi_by_id = {item["id"]: tuple(item["grid"]) for item in poi}
    for name in ("main_gate", "river_bridge"):
        if poi_by_id[name] in blocked:
            raise ValueError(f"{name} interaction point must remain walkable")

    if len(blocked) != int(layout["collision"]["blocked_cell_count"]):
        raise ValueError("blocked_cell_count does not match the unique blocked CSV cells")

    return [
        f"Map: {layout['name']}",
        f"Grid: {cols}x{rows} ({len(grid)} rows validated)",
        f"POIs: {len(poi)}; resources: {len(layout['resources'])}",
        f"Blocked cells: {len(blocked)} unique; spawn, gate and bridge are walkable",
    ]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--layout", type=Path, required=True)
    parser.add_argument("--tiles", type=Path, required=True)
    parser.add_argument("--blocked", type=Path, required=True)
    args = parser.parse_args()
    try:
        print("\n".join(validate(args.layout, args.tiles, args.blocked)))
    except (KeyError, ValueError, json.JSONDecodeError) as exc:
        parser.error(str(exc))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
