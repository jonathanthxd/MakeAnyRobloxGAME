"""Contrasta clase, ruta y fuente Luau de una exportación XML de Rojo con los fuentes en disco."""
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from tools import game


def check(xml):
    expected = {".".join(path): (kind, src.strip()) for path,kind,src in game.sources(game.ROOT)}
    seen = {}

    def visit(node, prefix):
        for child in node.findall("Item"):
            props = child.find("Properties")
            name = props.find("*[@name='Name']").text
            path = prefix + [name]
            kind = child.attrib["class"]
            if kind in {"Script", "ModuleScript", "LocalScript"}:
                key = ".".join(path)
                if key in seen:
                    raise ValueError("Duplicate: " + key)
                seen[key] = (kind, props.find("*[@name='Source']").text.strip())
            visit(child, path)
    visit(ET.parse(xml).getroot(), [])
    if seen != expected:
        raise ValueError("Fuentes o rutas distintas: " + repr([k for k in set(expected)|set(seen) if seen.get(k) != expected.get(k)]))
    print(f"OK · {len(seen)} fuentes coinciden con el XML.")


if __name__ == "__main__":
    check(sys.argv[1])
