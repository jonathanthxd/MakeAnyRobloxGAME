"""Verifica que Rojo empaquete todas las fuentes del juego en las clases y rutas esperadas."""
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
GAME = ROOT / "games" / "my-walking-house"

def name_of(item):
    props = item.find("Properties")
    if props is None:
        return None
    name = props.find("*[@name='Name']")
    return name.text if name is not None else None

def map_items(xml_path):
    result = {}
    def walk(node, prefix):
        for child in node.findall("Item"):
            name = name_of(child)
            if not name:
                continue
            path = ".".join(prefix + [name])
            result[path] = child.attrib.get("class")
            walk(child, prefix + [name])
    walk(ET.parse(xml_path).getroot(), [])
    return result

def check(xml_path):
    seen = map_items(xml_path)
    expected = {
        "ReplicatedStorage.MWH.Config": "ModuleScript",
        "ReplicatedStorage.MWH.Domain": "ModuleScript",
        "ServerScriptService.MWHServer.Bootstrap": "Script",
        "ServerScriptService.MWHServer.Services.ProfileStore": "ModuleScript",
        "ServerScriptService.MWHServer.Services.WorldBuilder": "ModuleScript",
        "ServerScriptService.MWHServer.Services.BuildService": "ModuleScript",
        "ServerScriptService.MWHServer.Services.EconomyService": "ModuleScript",
        "StarterPlayer.StarterPlayerScripts.MWHClient.Bootstrap": "LocalScript",
    }
    for path, class_name in expected.items():
        if seen.get(path) != class_name:
            raise ValueError(f"{path}: se esperaba {class_name}, se obtuvo {seen.get(path)}")
    print(f"OK: {len(expected)} rutas de My Walking House empaquetadas.")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Uso: check_mwh_rojo.py archivo.rbxlx")
    check(sys.argv[1])
