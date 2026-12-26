import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAP_PATH = ROOT / "docs" / "data" / "terra_island.layout.json"


class TerraIslandMapTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads(MAP_PATH.read_text(encoding="utf-8"))

    def test_island_is_larger_than_previous_guild_map(self):
        dims = self.data["dimensions"]
        self.assertEqual((dims["columns"], dims["rows"]), (80, 60))
        self.assertGreater(dims["logical_tiles"], 44 * 36)

    def test_poi_and_resource_ids_are_unique_and_in_bounds(self):
        for key in ("points_of_interest", "resources"):
            rows = self.data[key]
            ids = [row["id"] for row in rows]
            self.assertEqual(len(ids), len(set(ids)))
            for row in rows:
                x, y = row["grid"]
                self.assertTrue(0 <= x < 80 and 0 <= y < 60)

    def test_terra_starts_barren_with_only_core_infrastructure_active(self):
        active = {p["id"] for p in self.data["points_of_interest"] if p["initial_state"] == "active"}
        self.assertEqual(active, {"refuge_portal", "system_beacon", "first_camp", "freshwater_spring"})

    def test_restoration_costs_and_unlocks_exist(self):
        stages = self.data["restoration_stages"]
        self.assertEqual([s["stage"] for s in stages], [0, 1, 2, 3, 4])
        self.assertTrue(all("unlocks" in s for s in stages))
        self.assertTrue(all("cost" in s for s in stages[1:]))

    def test_boss_and_essence_gate_is_explicit(self):
        self.assertIn("Every 10th", self.data["dungeon"]["boss_floor_rule"])
        policy = self.data["essence_acquisition"]
        self.assertIn("every tenth", policy["subsequent_draw"])
        self.assertIn("Vendors do not sell Essences to players", policy["vendors"])
        weights = policy["rarity_weights"]["tiers"]
        self.assertEqual(sum(x["weight_percent"] for x in weights), 100)
        self.assertEqual(policy["rarity_weights"]["status"], "provisional_balance_only")

    def test_unverified_law_rules_are_not_claimed(self):
        boundary = self.data["source_policy"]["law_boundary"]
        self.assertIn("No detailed", boundary)
        self.assertIn("not silently promoted", self.data["source_policy"]["execution"])


if __name__ == "__main__":
    unittest.main()
