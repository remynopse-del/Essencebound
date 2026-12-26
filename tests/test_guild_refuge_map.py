import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from validate_guild_refuge_map import validate  # noqa: E402


class GuildRefugeMapTests(unittest.TestCase):
    def test_v2_map_data_is_consistent(self):
        report = validate(
            ROOT / "docs/maps/guild_refuge.layout.json",
            ROOT / "docs/maps/guild_refuge_v2.tiles.csv",
            ROOT / "docs/maps/guild_refuge_v2.blocked.csv",
        )
        self.assertIn("Grid: 44x36", report[1])
        self.assertIn("13", report[2])


if __name__ == "__main__":
    unittest.main()
