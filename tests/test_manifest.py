import copy
import json
from pathlib import Path
import unittest
from scripts.run import validate

class ManifestTests(unittest.TestCase):
    def setUp(self):
        self.task = {"name": "test", "platforms": ["ubuntu-24.04"],
                     "timeout_seconds": 5, "commands": [["python", "--version"]]}

    def test_valid(self):
        self.assertEqual(validate(self.task), self.task)

    def test_invalid(self):
        for key, value in [
            ("name", "../x"), ("platforms", ["self-hosted"]),
            ("platforms", ["ubuntu-24.04"] * 2),
            ("timeout_seconds", 0), ("timeout_seconds", True),
            ("timeout_seconds", 1201), ("commands", ["echo hi"]),
            ("commands", [[]]), ("commands", [[1]]),
            ("commands", [["python", None]])]:
            with self.subTest(key=key, value=value):
                task = copy.deepcopy(self.task)
                task[key] = value
                with self.assertRaises(ValueError):
                    validate(task)

    def test_repository_manifest(self):
        path = Path(__file__).resolve().parents[1] / "sandbox.json"
        validate(json.loads(path.read_text(encoding="utf-8")))

if __name__ == "__main__":
    unittest.main()
