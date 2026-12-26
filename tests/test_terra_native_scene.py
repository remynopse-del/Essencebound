from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class TerraNativeSceneTests(unittest.TestCase):
    def setUp(self) -> None:
        self.layout = json.loads((ROOT / "docs/data/terra_island.layout.json").read_text(encoding="utf-8"))
        self.native_layout = json.loads((ROOT / "godot/data/terra_island.layout.json").read_text(encoding="utf-8"))
        self.script = (ROOT / "godot/scripts/terra_overworld.gd").read_text(encoding="utf-8")
        self.scene = (ROOT / "godot/scenes/terra_overworld.tscn").read_text(encoding="utf-8")
        self.restoration = (ROOT / "godot/scripts/terra_restoration.gd").read_text(encoding="utf-8")

    def test_native_layout_is_exact_copy_of_authoritative_design_layout(self) -> None:
        self.assertEqual(self.native_layout, self.layout)

    def test_native_scene_is_separate_and_references_its_script(self) -> None:
        self.assertIn('path="res://scripts/terra_overworld.gd"', self.scene)
        self.assertNotIn('run/main_scene', self.scene)
        project = (ROOT / "godot/project.godot").read_text(encoding="utf-8")
        self.assertIn('run/main_scene="res://scenes/main.tscn"', project)

    def test_layout_dimensions_and_authored_content(self) -> None:
        self.assertEqual(self.layout["dimensions"], {"columns": 80, "rows": 60, "logical_tiles": 4800})
        self.assertEqual(len(self.layout["points_of_interest"]), 33)
        self.assertEqual(len(self.layout["resources"]), 20)
        self.assertEqual(len(self.layout["biomes"]), 6)

    def test_native_renderer_uses_supplied_atlas_and_32px_regions(self) -> None:
        self.assertIn("res://assets/terra/Terra_Overworld/Terrain/spritesheet.png", self.script)
        self.assertIn("const TILE_PX := 32", self.script)
        self.assertIn("draw_texture_rect_region", self.script)
        self.assertIn("for diagonal in range(columns + rows - 1)", self.script)

    def test_renderer_has_touch_and_keyboard_movement(self) -> None:
        self.assertIn('Input.get_vector("move_left", "move_right", "move_up", "move_down")', self.script)
        self.assertIn("InputEventScreenDrag", self.script)
        self.assertIn("touch_direction", self.script)

    def test_restoration_buildings_are_stage_gated_and_use_house_atlas(self) -> None:
        self.assertIn("BUILDING_ATLAS_PATH", self.script)
        self.assertIn("func set_restoration_stage(next_stage: int)", self.script)
        self.assertIn("if building_atlas == null or restoration_stage < 1:", self.script)
        self.assertIn('"id": "guild_hall", "stage": 1', self.script)
        self.assertIn('"id": "blacksmith", "stage": 2', self.script)
        self.assertIn('"id": "ritual_hall", "stage": 3', self.script)
        self.assertIn('"id": "monster_research", "stage": 4', self.script)
        self.assertIn("const BUILDING_SCALE := 0.5", self.script)

    def test_restoration_manager_uses_layout_costs_and_persists_stage(self) -> None:
        for stage in self.layout["restoration_stages"][1:]:
            self.assertIn(f'"stage": {stage["stage"]}', json.dumps(self.layout))
            for resource, amount in stage["cost"].items():
                self.assertIn(f'"{resource}": {amount}', json.dumps(self.layout))
        self.assertIn('const SAVE_PATH := "user://terra_restoration.cfg"', self.restoration)
        self.assertIn("func check_advance(candidate_inventory: Dictionary = {})", self.restoration)
        self.assertIn("func advance(candidate_inventory: Dictionary = {})", self.restoration)
        self.assertIn("next_inventory[resource]", self.restoration)
        self.assertIn("config.save(SAVE_PATH)", self.restoration)
        self.assertIn('config.set_value("terra", "inventory", next_inventory.duplicate(true))', self.restoration)
        self.assertIn('config.set_value("terra", "gathered_nodes", next_gathered.duplicate())', self.restoration)
        self.assertIn("func gather_node(node_id: String, resource: String, amount: int)", self.restoration)
        self.assertIn("const VALID_RESOURCES := [\"wood\", \"stone\", \"fiber\", \"herbs\", \"food\", \"ore\", \"monster_cores\"]", self.restoration)
        self.assertIn("restoration_manager.stage_changed.connect(_on_restoration_stage_changed)", self.script)
        self.assertIn("func try_advance_restoration(inventory: Dictionary)", self.script)
        self.assertIn("func _build_restoration_hud()", self.script)
        self.assertIn("func _interact_nearby()", self.script)
        self.assertIn("restoration_manager.gather_node(", self.script)
        self.assertIn("restore_button.pressed.connect(_restore_next_stage)", self.script)
        for resource in {node["type"] for node in self.layout["resources"]}:
            self.assertIn(resource, self.restoration)

    def test_restoration_manager_rejects_progress_after_final_stage(self) -> None:
        self.assertIn("if current_stage >= MAX_STAGE:", self.restoration)
        self.assertIn('"reason": "Terra is fully restored."', self.restoration)
        self.assertIn("if save_error != OK:", self.restoration)

    def test_terra_hud_exposes_stage_costs_and_persistent_inventory(self) -> None:
        self.assertIn('const SAVE_PATH := "user://terra_restoration.cfg"', self.restoration)
        self.assertIn('config.set_value("terra", "restoration_stage", next_stage)', self.restoration)
        self.assertIn('config.set_value("terra", "inventory", next_inventory.duplicate(true))', self.restoration)
        self.assertIn('config.set_value("terra", "gathered_nodes", next_gathered.duplicate())', self.restoration)
        self.assertIn('"NEXT: %s\\nRequired: %s"', self.script)
        self.assertIn('"INTERACT / GATHER  [E]"', self.script)

    def test_renderer_reads_authored_land_and_biome_polygons(self) -> None:
        self.assertIn('layout.get("landmass", {}).get("polygon", [])', self.script)
        self.assertIn('layout.get("biomes", [])', self.script)
        self.assertIn('layout.get("points_of_interest", [])', self.script)


if __name__ == "__main__":
    unittest.main()
