#!/usr/bin/env python3
"""P3-064: the 25 revived features stay reachable from lib/main.dart."""

from __future__ import annotations

import contextlib
import io
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts" / "nav"))

import reachability_scan as scan  # noqa: E402

SCREEN = "class AboutUsScreen {\n  static const String routeKey = 'me/about';\n}\n"
APP = (
    "import 'screens/about.dart';\n"
    "final routes = <String, WidgetBuilder>{\n"
    "    AboutUsScreen.routeKey: (_) => const AboutUsScreen(),\n"
    "  };\n"
)
CARD = """id: P3-061
req_ids:
- REV-24
acceptance_criteria:
- id: AC1
  text: Given the hub Me, when the learner opens it, then the entry point leads to /me/about and each route is
    registered in my_app.dart
"""


def item(route="/me/about", hub="Me"):
    return scan.RevItem(
        "REV-24", "About Us", "P3-061", hub,
        (scan.Target(route, "screens/about.dart", "AboutUsScreen"),),
    )


class FixtureCase(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.put("lib/main.dart", "import 'my_app.dart';\n")
        self.put("lib/my_app.dart", APP)
        self.put("lib/screens/about.dart", SCREEN)
        self.put("docs/build/cards/P3/P3-061.yaml", CARD)

    def put(self, rel, text):
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def run_scan(self, items=None, baseline=(), minimum=0):
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = scan.run(self.root, items or (item(),), baseline, minimum)
        return code, out.getvalue() + err.getvalue()


class ReachabilityTest(FixtureCase):
    def test_registered_and_imported_item_passes(self):
        code, output = self.run_scan()
        self.assertEqual(code, 0, output)

    def test_unreachable_item_fails_and_is_named(self):
        self.put("lib/main.dart", "void main() {}\n")
        code, output = self.run_scan()
        self.assertEqual(code, 1)
        self.assertIn("REV-24", output)
        self.assertIn("About Us", output)

    def test_commented_out_import_does_not_count(self):
        self.put("lib/main.dart", "// import 'my_app.dart';\n/* import 'my_app.dart'; */\n")
        self.assertEqual(self.run_scan()[0], 1)

    def test_unregistered_route_fails(self):
        self.put("lib/my_app.dart", APP.replace("AboutUsScreen.routeKey", "'other'"))
        code, output = self.run_scan()
        self.assertEqual(code, 1)
        self.assertIn("/me/about", output)

    def test_route_building_another_screen_fails(self):
        self.put("lib/my_app.dart", APP.replace("const AboutUsScreen()", "const OtherScreen()"))
        self.assertEqual(self.run_scan()[0], 1)

    def test_dead_route_key_fails_without_a_hub_entry(self):
        self.put("lib/my_app.dart", APP.replace("AboutUsScreen.routeKey", "'/me/about'"))
        self.assertEqual(self.run_scan()[0], 1)

    def test_dead_route_key_passes_with_warning_when_hub_opens_it(self):
        app = APP.replace("AboutUsScreen.routeKey", "'/me/about'")
        self.put("lib/my_app.dart", "import 'navigation/hub_me.dart';\n" + app)
        self.put("lib/navigation/hub_me.dart", "final page = AboutUsScreen();\n")
        code, output = self.run_scan()
        self.assertEqual(code, 0, output)
        self.assertIn("WARN", output)


class CardMatchTest(FixtureCase):
    def test_route_missing_from_card_fails(self):
        self.put("docs/build/cards/P3/P3-061.yaml", CARD.replace("/me/about", "/me/other"))
        code, output = self.run_scan()
        self.assertEqual(code, 1)
        self.assertIn("P3-061", output)

    def test_hub_mismatch_fails(self):
        self.put("docs/build/cards/P3/P3-061.yaml", CARD.replace("hub Me", "hub Play"))
        self.assertEqual(self.run_scan()[0], 1)

    def test_rev_id_missing_from_card_fails(self):
        self.put("docs/build/cards/P3/P3-061.yaml", CARD.replace("REV-24", "REV-18"))
        self.assertEqual(self.run_scan()[0], 1)


class DropTest(FixtureCase):
    def test_drop_excludes_consolidated_and_deleted_screens(self):
        self.put("lib/screens/classroom/old_screen.dart", "class OldScreen {}\n")
        self.put("lib/main.dart", "import 'my_app.dart';\nimport 'screens/classroom/old_screen.dart';\n")
        baseline = ("screens/about.dart", "screens/classroom/old_screen.dart", "screens/gone_screen.dart")
        self.assertEqual(self.run_scan(baseline=baseline, minimum=1)[0], 0)
        code, output = self.run_scan(baseline=baseline, minimum=2)
        self.assertEqual(code, 1)
        self.assertIn("net of consolidation", output)


class RepoTest(unittest.TestCase):
    def test_table_covers_rev_01_to_25(self):
        self.assertEqual([i.rev for i in scan.ITEMS], [f"REV-{n:02d}" for n in range(1, 26)])

    def test_repo_passes(self):
        result = subprocess.run(
            [sys.executable, str(ROOT / "scripts/nav/reachability_scan.py")],
            capture_output=True, text=True, check=False,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def test_ci_runs_the_scan(self):
        workflow = (ROOT / ".github/workflows/audit.yml").read_text(encoding="utf-8")
        self.assertIn("python3 scripts/nav/reachability_scan.py", workflow)


if __name__ == "__main__":
    unittest.main()
