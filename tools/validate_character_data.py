#!/usr/bin/env python3
"""Validate Essencebound's character-creation catalogues without third-party dependencies."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def load_json(relative_path: str) -> dict:
    with (ROOT / relative_path).open(encoding="utf-8") as handle:
        return json.load(handle)


def require(condition: bool, message: str) -> None:
    if not condition:
        raise SystemExit(f"FAIL: {message}")


def allocation_total(values: dict) -> int:
    return sum(values.values())


def main() -> None:
    races_doc = load_json("docs/data/races.json")
    backgrounds_doc = load_json("docs/data/backgrounds.json")
    schema = load_json("docs/data/character.schema.json")

    races = races_doc["races"]
    backgrounds = backgrounds_doc["backgrounds"]
    race_ids = [race["id"] for race in races]
    background_ids = [item["id"] for item in backgrounds]

    require(len(race_ids) == len(set(race_ids)), "race IDs must be unique")
    require(len(background_ids) == len(set(background_ids)), "background IDs must be unique")
    require(bool(races), "race catalogue must not be empty")
    require(bool(backgrounds), "background catalogue must not be empty")

    for race in races:
        slots = race["gift_slots"]
        require(len(slots) == 6, f"{race['id']} must define exactly six gift slots")
        require([slot["slot"] for slot in slots] == [1, 2, 3, 4, 5, 6],
                f"{race['id']} gift slots must be numbered 1–6")
        if race.get("selection_enabled"):
            allocation = race.get("starting_attribute_allocation")
            require(isinstance(allocation, dict),
                    f"selectable race {race['id']} needs an attribute allocation")
            require(allocation_total(allocation) == 4,
                    f"selectable race {race['id']} must allocate exactly four points")

    for background in backgrounds:
        require(allocation_total(background["attributes"]) == 4,
                f"background {background['id']} must allocate exactly four points")
        require(len(background["proficiencies"]) == 3,
                f"background {background['id']} must define three proficiencies")
        require(bool(background["equipment"]),
                f"background {background['id']} must define starting equipment")

    racial_gifts = schema["properties"]["racial_gifts"]
    require(racial_gifts["minItems"] == 6 and racial_gifts["maxItems"] == 6,
            "character save schema must require exactly six racial-gift slots")

    print(
        "PASS: "
        f"{len(races)} races, {len(backgrounds)} backgrounds, "
        "six gift slots per race, four-point selectable allocations, "
        "and six-slot save schema."
    )


if __name__ == "__main__":
    main()
