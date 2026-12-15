import copy
import json
from pathlib import Path
import tempfile
import unittest
from xml.etree import ElementTree as ET
import zipfile

from tools import game

ROOT = game.ROOT


class Projects(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.dst = Path(self.tmp.name) / "Prueba"
        game.create(self.dst, 'Viento "verde" 🌱', "Atravesar un jardín.", "islas")

    def put(self, path, value):
        (self.dst / path).write_text(game.as_json(value), encoding="utf-8")

    def test_all_modes_and_xml(self):
        for mode in game.MODES[1:]:
            p = Path(self.tmp.name) / mode
            game.create(p, 'Juego "A" ' + mode, 'Petición externa ]=] " <tag> &', mode)
            out = Path(game.build(p))
            root = ET.parse(out / "Game.rbxlx")
            scripts = [e.text for e in root.findall(".//ProtectedString")]
            self.assertCountEqual(scripts, [f.read_text(encoding="utf-8") for f in (p/"src").rglob("*.luau")])
            self.assertEqual(len(scripts), 6)
            self.assertIn('Mode = "'+mode+'"', (p/game.CONFIG).read_text())
            self.assertEqual(game.read(out / "manifest.json")["revision"], game.fingerprint(p))
            self.assertEqual(str(out), game.build(p))

    def test_no_overwrite(self):
        with self.assertRaises(ValueError):
            game.create(self.dst, "Nombre", "Idea")
        f = Path(game.build(self.dst)) / "Game.rbxlx"
        f.write_text("local edit")
        with self.assertRaises(ValueError):
            game.build(self.dst)
        self.assertEqual(f.read_text(), "local edit")

    def test_clean_project_waits_for_implementation(self):
        clean = self.dst.parent / "Nuevo"
        game.create(clean, "Nuevo", "Mi idea")
        with self.assertRaises(ValueError):
            game.build(clean)
        game.write(clean/"src/server/App.server.luau", 'print("start")')
        game.write(clean/"src/client/App.client.luau", 'print("view")')
        self.assertTrue((Path(game.build(clean))/"Game.rbxlx").exists())

    def test_no_collision(self):
        p = self.dst / "src/server/Main.luau"
        game.write(p, "return 1")
        with self.assertRaises(ValueError):
            game.build(self.dst)

    def test_unmapped_content(self):
        game.write(self.dst / "src/unknown.txt", "not covered")
        with self.assertRaises(ValueError):
            game.build(self.dst)

    def test_custom_unsupported_map(self):
        project = game.read(self.dst / "default.project.json")
        project["tree"]["Workspace"] = {"$className":"Workspace"}
        self.put("default.project.json", project)
        with self.assertRaises(ValueError):
            game.build(self.dst)

    def test_status_and_gate(self):
        self.assertEqual(json.loads(game.status(self.dst))["blockers"], [])
        with self.assertRaises(ValueError):
            game.gate(self.dst)
        spec, work = (game.read(self.dst / p) for p in ("game.json", "work.json"))
        spec["requirements"] = [{"id":"R1", "request":"Balizas", "acceptance":"Activar seis"}]
        self.put("game.json", spec)
        work["tasks"] = [{"title":"Encender", "covers":["R1"], "status":"done"}]
        self.put("work.json", work)
        with self.assertRaisesRegex(ValueError, "muestra"):
            game.gate(self.dst)
        game.write(self.dst / "src/shared/Extra.luau", "return 42")
        data = b"synthetic test fixture"
        artifact = self.dst / "evidence/fixture.txt"
        artifact.write_bytes(data)
        cases = [dict(id=k, steps="Simular", observed="Solo fixture", status="pass", clients=2,
                      file="fixture.txt", sha256=game.digest(data)) for k in
                 (*game.CORE,"R1","tactil","dos_clientes","reingreso")]
        report = dict(revision=game.fingerprint(self.dst), studio="Simulador de prueba", cases=cases, open_issues=[])
        self.put("evidence/report.json", report)
        self.assertIn("Cobertura", game.gate(self.dst))
        for change in ({"clients":1}, {"file":"../game.json"}, {"status":"failed"}, {"sha256":"0"}):
            altered = copy.deepcopy(report)
            next(c for c in altered["cases"] if c["id"]=="dos_clientes").update(change)
            self.put("evidence/report.json", altered)
            with self.assertRaises(ValueError):
                game.gate(self.dst)
        self.put("evidence/report.json", dict(report, cases=cases[:-1]))
        with self.assertRaisesRegex(ValueError, "reingreso"):
            game.gate(self.dst)
        self.put("evidence/report.json",report)
        artifact.write_bytes(b"changed")
        with self.assertRaisesRegex(ValueError,"alterada"):
            game.gate(self.dst)
        game.write(self.dst / "src/shared/Changed.luau", "return 1")
        with self.assertRaisesRegex(ValueError,"revisión"):
            game.gate(self.dst)

    def test_checklist_is_pending_and_never_overwrites(self):
        with self.assertRaises(ValueError):
            game.checklist(self.dst)
        spec = game.read(self.dst / "game.json")
        spec["features"]["compras"] = True
        spec["features"]["persistencia"] = True
        spec["requirements"] = [{"id":"R1"}]
        self.put("game.json", spec)
        out = Path(game.checklist(self.dst))
        pending = game.read(out)
        self.assertTrue(all(c["status"]=="pending" for c in pending["cases"]))
        keys = {c["id"] for c in pending["cases"]}
        self.assertTrue({"R1","guardado_datos","recuperacion","recibo_repetido","dos_clientes"} <= keys)
        out.write_text("local")
        self.assertEqual(Path(game.checklist(self.dst)).read_text(), "local")

    def test_example_scripts(self):
        for mode in game.MODES[1:]:
            tree = ET.parse(ROOT / "examples" / (mode+".rbxlx"))
            codes = [e.text for e in tree.findall(".//ProtectedString")]
            self.assertEqual(6, len(codes))
            self.assertTrue(any('Mode = "'+mode+'"' in s for s in codes))
            for p in (ROOT/"src").rglob("*.luau"):
                if p.name!="Config.luau":
                    self.assertIn(p.read_text(encoding="utf-8"), codes)

    def test_source_archive(self):
        for f in (ROOT/"kit").rglob("*.zip"):
            with zipfile.ZipFile(f) as z:
                self.assertIsNone(z.testzip())
                self.assertFalse(any(".." in Path(k).parts or k.startswith("/") for k in z.namelist()))
        self.assertEqual(len(list((ROOT/"library/skills").glob("*/SKILL.md"))),41)


if __name__ == "__main__":
    unittest.main()
