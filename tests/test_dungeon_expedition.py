from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class DungeonExpeditionContractTests(unittest.TestCase):
    def setUp(self) -> None:
        self.layout = json.loads((ROOT / "docs/data/terra_island.layout.json").read_text(encoding="utf-8"))
        self.native_layout = json.loads((ROOT / "godot/data/terra_island.layout.json").read_text(encoding="utf-8"))
        self.dungeon = (ROOT / "godot/scripts/dungeon_expedition.gd").read_text(encoding="utf-8")
        self.terra = (ROOT / "godot/scripts/terra_restoration.gd").read_text(encoding="utf-8")
        self.overworld = (ROOT / "godot/scripts/terra_overworld.gd").read_text(encoding="utf-8")

    def test_dungeon_gate_unlocks_at_survivor_outpost(self) -> None:
        outpost = next(stage for stage in self.layout["restoration_stages"] if stage["stage"] == 1)
        self.assertIn("dungeon_gate", outpost["unlocks"])
        self.assertIn('if poi_id == "dungeon_gate":', self.overworld)
        self.assertIn("if restoration_stage < 1:", self.overworld)

    def test_expedition_state_is_persistent_and_resumable(self) -> None:
        self.assertIn('const SAVE_PATH := "user://dungeon_expedition.cfg"', self.dungeon)
        for key in ("active", "expedition_id", "current_floor", "cleared_floors", "salvage", "boss_victories"):
            self.assertIn(f'"{key}"', self.dungeon)
        self.assertIn("func configure()", self.dungeon)
        self.assertIn("func snapshot() -> Dictionary", self.dungeon)

    def test_every_tenth_floor_requires_boss_defeat(self) -> None:
        self.assertIn("const BOSS_INTERVAL := 10", self.dungeon)
        self.assertIn("func is_boss_floor", self.dungeon)
        self.assertIn("if is_boss_floor() and not boss_defeated:", self.dungeon)
        self.assertIn("The floor boss must be defeated before the floor can be cleared.", self.dungeon)
        self.assertIn("There is no scheduled boss on this floor.", self.dungeon)

    def test_salvage_is_game_design_and_cores_are_boss_gated(self) -> None:
        self.assertIn('result["monster_cores"] = 1 if floor_number < 30 else 2', self.dungeon)
        self.assertIn('"early": {"wood": 2, "stone": 1, "fiber": 1, "food": 1}', self.dungeon)
        self.assertIn('"middle": {"wood": 2, "stone": 2, "fiber": 1, "food": 1, "ore": 1}', self.dungeon)
        self.assertIn('"deep": {"wood": 1, "stone": 2, "fiber": 1, "food": 1, "ore": 2, "herbs": 1}', self.dungeon)
        self.assertIn("prototype balance, not source-canon drops", self.dungeon)
        self.assertNotIn('"essence"', self.dungeon.lower())

    def test_floor_completion_is_transactional_and_requires_active_run(self) -> None:
        self.assertIn("func complete_current_floor(boss_defeated: bool = false)", self.dungeon)
        self.assertIn("if not active:", self.dungeon)
        self.assertIn("var old_salvage := salvage.duplicate(true)", self.dungeon)
        self.assertIn("current_floor = old_floor", self.dungeon)
        self.assertIn("const MAX_FLOOR := 100", self.dungeon)

    def test_extraction_deposits_once_and_survives_retry(self) -> None:
        self.assertIn("func deposit_expedition_salvage(expedition_id: String, salvage: Dictionary)", self.terra)
        self.assertIn("func has_processed_expedition(expedition_id: String)", self.terra)
        self.assertIn("if processed_expeditions.has(expedition_id):", self.terra)
        self.assertIn("if not terra_manager.has_processed_expedition(expedition_id):", self.dungeon)
        self.assertIn("func extract_to_terra(terra_manager: RefCounted)", self.dungeon)
        self.assertIn('poi_id == "refuge_portal" and dungeon_manager.active', self.overworld)

    def test_dungeon_gate_and_expedition_status_are_connected_to_terra_hud(self) -> None:
        self.assertIn('const DUNGEON_SCRIPT = preload("res://scripts/dungeon_expedition.gd")', self.overworld)
        self.assertIn("dungeon_manager.expedition_changed.connect(_on_expedition_changed)", self.overworld)
        self.assertIn("func _refresh_expedition_hud()", self.overworld)
        self.assertIn("Return to the Portal of Refuge to extract.", self.overworld)

    def test_native_layout_remains_authoritative_copy(self) -> None:
        self.assertEqual(self.native_layout, self.layout)


if __name__ == "__main__":
    unittest.main()
