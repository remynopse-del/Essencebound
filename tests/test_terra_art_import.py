from __future__ import annotations

import json
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from import_terra_art_starter_kit import import_archive


class TerraAssetImporterTests(unittest.TestCase):
    def make_archive(self, path: Path, contents: list[dict], members: dict[str, bytes]) -> None:
        with zipfile.ZipFile(path, "w") as zf:
            zf.writestr("asset_manifest.json", json.dumps({"contents": contents}))
            for name, data in members.items():
                zf.writestr(name, data)

    def test_imports_manifest_files_and_writes_hash_report(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            archive = root / "kit.zip"
            self.make_archive(archive, [{"path": "UI/frame.png", "source": "UI.zip:frame.png"}], {"UI/frame.png": b"image-data"})
            report = import_archive(archive, root / "project")
            dest = root / "project/godot/assets/terra/UI/frame.png"
            self.assertEqual(dest.read_bytes(), b"image-data")
            self.assertEqual(report["imported_files"], 1)
            self.assertEqual(report["items"][0]["size_bytes"], 10)
            saved = json.loads((root / "project/godot/assets/terra/ASSET_IMPORT_REPORT.json").read_text())
            self.assertEqual(saved["items"][0]["sha256"], report["items"][0]["sha256"])

    def test_rejects_parent_traversal_before_writing(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            archive = root / "kit.zip"
            self.make_archive(archive, [{"path": "../escape.txt", "source": "bad"}], {"../escape.txt": b"bad"})
            with self.assertRaisesRegex(ValueError, "Unsafe archive path"):
                import_archive(archive, root / "project")
            self.assertFalse((root / "escape.txt").exists())

    def test_rejects_duplicate_manifest_paths(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            archive = root / "kit.zip"
            rows = [{"path": "UI/a.png", "source": "a"}, {"path": "UI/a.png", "source": "b"}]
            self.make_archive(archive, rows, {"UI/a.png": b"a"})
            with self.assertRaisesRegex(ValueError, "Duplicate manifest destination"):
                import_archive(archive, root / "project")

    def test_rejects_manifest_member_missing_from_archive(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            archive = root / "kit.zip"
            self.make_archive(archive, [{"path": "UI/missing.png", "source": "missing"}], {})
            with self.assertRaisesRegex(ValueError, "missing from archive"):
                import_archive(archive, root / "project")

    def test_rejects_windows_and_backslash_paths(self) -> None:
        for bad in ("C:/escape.txt", "UI\\escape.png"):
            with self.subTest(path=bad), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                archive = root / "kit.zip"
                self.make_archive(archive, [{"path": bad, "source": "bad"}], {bad: b"bad"})
                with self.assertRaises(ValueError):
                    import_archive(archive, root / "project")


if __name__ == "__main__":
    unittest.main()
