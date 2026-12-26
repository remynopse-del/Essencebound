import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "docs" / "data"


class TerraIslandMapTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.terra = json.loads((DATA / "terra_island.layout.json").read_text(encoding="utf-8"))
        cls.essences = json.loads((DATA / "hwfwm_essence_catalogue.json").read_text(encoding="utf-8"))
        cls.bosses = json.loads((DATA / "hwfwm_boss_candidates.json").read_text(encoding="utf-8"))
        cls.pois = json.loads((DATA / "hwfwm_dungeon_poi_catalogue.json").read_text(encoding="utf-8"))

    def test_island_is_larger_than_previous_guild_map(self):
        dims = self.terra["dimensions"]
        self.assertEqual((dims["columns"], dims["rows"]), (80, 60))
        self.assertGreater(dims["logical_tiles"], 44 * 36)

    def test_poi_and_resource_ids_are_unique_and_in_bounds(self):
        for key in ("points_of_interest", "resources"):
            rows = self.terra[key]
            ids = [row["id"] for row in rows]
            self.assertEqual(len(ids), len(set(ids)))
            for row in rows:
                x, y = row["grid"]
                self.assertTrue(0 <= x < 80 and 0 <= y < 60)
        self.assertEqual(len(self.terra["points_of_interest"]), 33)
        self.assertEqual(len(self.terra["resources"]), 20)

    def test_terra_starts_barren_with_only_core_infrastructure_active(self):
        active = {p["id"] for p in self.terra["points_of_interest"] if p["initial_state"] == "active"}
        self.assertEqual(active, {"refuge_portal", "system_beacon", "first_camp", "freshwater_spring"})

    def test_restoration_costs_and_unlocks_exist(self):
        stages = self.terra["restoration_stages"]
        self.assertEqual([s["stage"] for s in stages], [0, 1, 2, 3, 4])
        self.assertTrue(all("unlocks" in s for s in stages))
        self.assertTrue(all("cost" in s for s in stages[1:]))

    def test_boss_schedule_and_gacha_weights_are_explicit(self):
        self.assertIn("Every 10th", self.terra["dungeon"]["boss_floor_rule"])
        policy = self.terra["essence_acquisition"]
        self.assertIn("every tenth", policy["subsequent_draw"])
        self.assertIn("Vendors do not sell Essences to players", policy["vendors"])
        weights = policy["rarity_weights"]["tiers"]
        self.assertEqual(sum(x["weight_percent"] for x in weights), 100)
        self.assertEqual([x["rarity"] for x in weights], ["Common", "Uncommon", "Rare", "Epic", "Legendary"])
        self.assertEqual(policy["rarity_weights"]["status"], "provisional_balance_only")
        self.assertIn("Confluence", policy["confluence_exception"])

    def test_essence_catalogue_keeps_book_and_community_evidence_separate(self):
        entries = self.essences["essence_entries"]
        self.assertEqual(len(entries), 147)
        self.assertEqual(sum(x["book_attested"] for x in entries), 67)
        self.assertEqual(sum(x["gacha_eligible"] for x in entries), 66)
        self.assertEqual(sum(not x["book_attested"] for x in entries), 80)
        self.assertTrue(all(not x["gacha_eligible"] for x in entries if not x["book_attested"]))
        self.assertEqual(len(self.essences["confluence_entries"]), 32)
        restricted = [x for x in entries if x.get("restricted")]
        self.assertIn("Death", [x["name"] for x in restricted])

    def test_boss_and_poi_catalogues_are_source_tagged(self):
        entries = self.bosses["monster_candidates"]
        self.assertEqual(len(entries), 37)
        self.assertEqual(sum(x["boss_candidate"] for x in entries), 27)
        self.assertTrue(all(x["boss_variant"].startswith("ESSENCEBOUND ORIGINAL") for x in entries if x["boss_candidate"]))
        self.assertEqual(len(self.pois["poi_types"]), 23)
        self.assertEqual(self.terra["dungeon"]["poi_catalogue_ref"], "docs/data/hwfwm_dungeon_poi_catalogue.json")

    def test_law_and_scofox_are_not_falsely_claimed_verified(self):
        self.assertIn("law_verified", self.terra["source_policy"]["law_boundary"])
        self.assertIn("Scofox", self.terra["source_policy"]["scofox_boundary"])
        self.assertIn("not silently promoted", self.terra["source_policy"]["execution"])
        assets = self.terra["asset_sources"]
        self.assertGreaterEqual(len(assets), 18)
        self.assertTrue(any("isometric tileset.zip" in x["file"] for x in assets))
        self.assertTrue(any("FL_Houses_Demo_v1.0.zip" in x["file"] for x in assets))
        self.assertTrue(any("user confirms" in x["use"].lower() or "authorizes" in x["use"].lower() for x in assets))


if __name__ == "__main__":
    unittest.main()
