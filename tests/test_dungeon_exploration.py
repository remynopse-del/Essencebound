from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class DungeonExplorationTests(unittest.TestCase):
    def setUp(self) -> None:
        self.scene = (ROOT / "godot/scripts/dungeon_exploration.gd").read_text(encoding="utf-8")
        self.terra = (ROOT / "godot/scripts/terra_overworld.gd").read_text(encoding="utf-8")
        self.expedition = (ROOT / "godot/scripts/dungeon_expedition.gd").read_text(encoding="utf-8")
        self.scene_file = ROOT / "godot/scenes/dungeon_expedition.tscn"
        self.layout = json.loads((ROOT / "docs/data/terra_island.layout.json").read_text(encoding="utf-8"))

    def test_native_dungeon_scene_is_separate_and_scripted(self) -> None:
        self.assertTrue(self.scene_file.exists())
        self.assertIn("dungeon_exploration.gd", self.scene_file.read_text(encoding="utf-8"))
        self.assertIn("extends Node2D", self.scene)

    def test_gate_starts_or_resumes_the_native_dungeon_scene(self) -> None:
        self.assertIn('get_tree().change_scene_to_file("res://scenes/dungeon_expedition.tscn")', self.terra)
        self.assertIn("if not dungeon_manager.active:", self.terra)
        self.assertIn("restoration_stage < 1", self.terra)

    def test_procedural_rooms_and_corridors_are_generated(self) -> None:
        self.assertIn("func _build_floor()", self.scene)
        self.assertIn("rooms.append(candidate)", self.scene)
        self.assertIn("floor_cells[cursor] = true", self.scene)
        self.assertIn("const MAP_W := 40", self.scene)
        self.assertIn("const MAP_H := 28", self.scene)

    def test_user_supplied_dungeon_art_is_referenced(self) -> None:
        self.assertIn("Dungeon_Tileset.png", self.scene)
        self.assertIn("Dungeon_Character.png", self.scene)
        self.assertIn("skeleton_v1_%d.png", self.scene)
        self.assertIn("animation_clock", self.scene)

    def test_player_controls_and_touch_buttons_exist(self) -> None:
        for key in ("KEY_W", "KEY_UP", "KEY_SPACE", "button_down", "button_up", "ATTACK"):
            self.assertIn(key, self.scene)

    def test_combat_is_required_before_floor_completion(self) -> None:
        self.assertIn("if enemies.is_empty():", self.scene)
        self.assertIn("func _clear_floor()", self.scene)
        self.assertIn("expedition.complete_current_floor(boss_floor and boss_defeated)", self.scene)
        self.assertIn("func _attack_enemy(index: int)", self.scene)

    def test_boss_floor_needs_boss_defeat_and_no_essence_drop(self) -> None:
        self.assertIn("expedition.is_boss_floor()", self.scene)
        self.assertIn("boss_defeated = true", self.scene)
        self.assertIn("const BOSS_INTERVAL := 10", self.expedition)
        self.assertNotIn('"essence"', self.expedition.lower())

    def test_salvage_is_only_banked_at_terra_portal(self) -> None:
        self.assertIn("func _return_to_terra()", self.scene)
        self.assertIn('change_scene_to_file("res://scenes/terra_overworld.tscn")', self.scene)
        self.assertIn('poi_id == "refuge_portal" and dungeon_manager.active', self.terra)
        self.assertIn("extract_to_terra(restoration_manager)", self.terra)


if __name__ == "__main__":
    unittest.main()
