"""Run in the Graphify script's uv environment with python -m unittest discover."""

import importlib.util
from pathlib import Path
import tempfile
import unittest


spec = importlib.util.spec_from_file_location(
    "project_graphify", Path(__file__).resolve().parents[1] / "graphify-project.py"
)
project = importlib.util.module_from_spec(spec)
spec.loader.exec_module(project)


class QmlDependenciesTest(unittest.TestCase):
    def extract(self, files):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            for name, content in files.items():
                path = root / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content)
            extraction, issues = project.extract_qml(root, [Path(p) for p in files])
        self.assertEqual(issues, [])
        return extraction

    def test_imports_aliases_singletons_and_literal_loaders(self):
        result = self.extract({
            "shell.qml": '''import QtQuick
import qs.services
import "panels" as Panels
Item {
    property int value: Settings.value
    Panels.Panel {}
    Loader { source: "panels/Panel.qml" }
    // Ignored {}
    property string ignored: "Ignored {}"
}''',
            "services/Settings.qml": "pragma Singleton\nimport QtQuick\nQtObject {}",
            "panels/Panel.qml": "import QtQuick\nItem {}",
            "Ignored.qml": "import QtQuick\nItem {}",
        })
        edges = result["edges"]
        self.assertEqual({e["target"] for e in edges}, {
            "services_settings_component", "panels_panel_component",
        })
        panel_edge = next(e for e in edges if e["target"] == "panels_panel_component")
        self.assertEqual({e["kind"] for e in panel_edge["evidence"]}, {
            "instantiates", "references_qml_path",
        })
        self.assertTrue(all(e["confidence_score"] == 1.0 for e in edges))

    def test_same_names_resolve_in_local_directory(self):
        result = self.extract({
            "a/Main.qml": 'import QtQuick\nimport "../b"\nItem { Card {} }',
            "a/Card.qml": "import QtQuick\nItem {}",
            "b/Card.qml": "import QtQuick\nItem {}",
        })
        self.assertEqual([e["target"] for e in result["edges"]], ["a_card_component"])

    def test_ambiguous_imports_and_inline_types_are_not_guessed(self):
        result = self.extract({
            "Main.qml": '''import QtQuick
import "a"
import "b"
Item { component Local: Item {} Local {} Card {} }''',
            "Local.qml": "import QtQuick\nItem {}",
            "a/Card.qml": "import QtQuick\nItem {}",
            "b/Card.qml": "import QtQuick\nItem {}",
        })
        self.assertEqual(result["edges"], [])

    def test_removed_files_are_absent_from_next_extraction(self):
        files = {
            "Main.qml": 'import QtQuick\nItem { Loader { source: "Child.qml" } }',
            "Child.qml": "import QtQuick\nItem {}",
        }
        self.assertEqual(len(self.extract(files)["edges"]), 1)
        del files["Child.qml"]
        result = self.extract(files)
        self.assertEqual(len(result["nodes"]), 1)
        self.assertEqual(result["edges"], [])

    def test_empty_placeholders_are_not_reported_as_syntax_errors(self):
        result = self.extract({"Empty.qml": ""})
        self.assertTrue(result["nodes"][0]["empty_placeholder"])
        self.assertEqual(result["edges"], [])


if __name__ == "__main__":
    unittest.main()
