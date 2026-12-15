#!/usr/bin/env python3
"""Proyectos locales, archivos para Studio y comprobación de evidencias. Python 3.10+."""
import argparse
import hashlib
import json
import re
import shutil
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MODES = ("libre", "islas", "circuito", "reparto", "equipo", "refugio", "taller")
MAPPING = {
    "shared": ("ReplicatedStorage", "TFLShared"),
    "server": ("ServerScriptService", "TFLServer"),
    "client": ("StarterPlayer", "StarterPlayerScripts", "TFLClient"),
}
CORE = ("entrada", "objetivo", "resultado", "repeticion", "errores", "guardado_proyecto")
EXTRA = {"multijugador": ("dos_clientes", "reingreso"), "movil": ("tactil",),
         "persistencia": ("guardado_datos", "recuperacion"), "compras": ("recibo_repetido",)}
CONFIG = Path("src/shared/Config.luau")


def need(condition, message):
    if not condition:
        raise ValueError(message)


def as_json(obj):
    return json.dumps(obj, ensure_ascii=False, indent=2) + "\n"


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("x", encoding="utf-8", newline="\n") as f:
        f.write(data)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def literal(value):
    """Lua string, incluso si el usuario aporta comillas, corchetes o saltos."""
    need(all(ord(c) >= 32 or c in "\n\t\r" for c in value), "Carácter de control no admitido")
    return json.dumps(value, ensure_ascii=False)


def snapshot(root):
    out = {}
    for p in sorted((root / "src").rglob("*")):
        need(not p.is_symlink(), f"Enlace simbólico en src: {p}")
        if p.is_file():
            out[p.relative_to(root).as_posix()] = digest(p.read_bytes())
    return out


def fingerprint(root):
    managed = snapshot(root)
    for extra in ("default.project.json", "game.json"):
        if (root / extra).is_file():
            managed[extra] = digest((root / extra).read_bytes())
    return digest(as_json(managed).encode())


def create(destination, name, idea, mode="libre"):
    need(not (ROOT / "game.json").exists(), "Ya estás en un juego. Usa la biblioteca para crear otro.")
    destination = Path(destination).resolve()
    need(not destination.exists(), "El destino ya existe. Reanuda el proyecto o usa una ruta nueva.")
    need(not destination.is_relative_to(ROOT / "src"), "El destino no puede estar dentro del código base.")
    need(mode in MODES, "Modo desconocido")
    need(name.strip() and len(name) <= 100 and all(ord(x) >= 32 for x in name), "Título vacío, largo o inválido")
    need(idea.strip(), "Falta la idea o su especificación")
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=destination.parent) as scratch:
        tmp = Path(scratch) / "project"
        tmp.mkdir()
        for file in (".gitattributes", ".gitignore", "rokit.toml", "selene.toml", "stylua.toml"):
            shutil.copyfile(ROOT / file, tmp / file)
        shutil.copytree(ROOT / ".vscode", tmp / ".vscode")
        shutil.copytree(ROOT / "tools", tmp / "tools", ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
        shutil.copytree(ROOT / "mcp", tmp / "mcp")
        shutil.copytree(ROOT / "docs", tmp / "docs")
        shutil.copytree(ROOT / "library", tmp / "library")
        shutil.copytree(ROOT / "plantillas", tmp / "plantillas")
        shutil.copyfile(ROOT / "THIRD_PARTY_NOTICES.md", tmp / "THIRD_PARTY_NOTICES.md")
        if (ROOT / ".agents").is_dir():
            shutil.copytree(ROOT / ".agents", tmp / ".agents")
        for file in ("AGENTS.md", "PROMPT.md"):
            shutil.copyfile(ROOT / file, tmp / file)
        shutil.copyfile(ROOT / "plantillas/RECURSOS.csv", tmp / "RECURSOS.csv")
        mapping = read(ROOT / "default.project.json")
        mapping["name"] = "Game"
        write(tmp / "default.project.json", as_json(mapping))
        if mode == "libre":
            for key in MAPPING:
                (tmp / "src" / key).mkdir(parents=True)
            shutil.copyfile(ROOT / "src/server/Guard.luau", tmp / "src/server/Guard.luau")
        else:
            shutil.copytree(ROOT / "src", tmp / "src")
        config = (ROOT / CONFIG).read_text(encoding="utf-8")
        config = re.sub(r'Mode = "[^"]*"', 'Mode = ' + literal(mode), config, count=1)
        config = re.sub(r'Title = "[^"]*"', lambda _: 'Title = ' + literal(name), config, count=1)
        (tmp / CONFIG).write_text(config, encoding="utf-8")
        spec = {"title": name, "idea": idea, "base": mode,
                "features": {"movil": True, "multijugador": True, "persistencia": False, "compras": False},
                "requirements": [], "decisions": []}
        write(tmp / "game.json", as_json(spec))
        write(tmp / "work.json", as_json({"baseline": snapshot(tmp), "tasks": [], "blockers": [], "next": "Desglosar game.json y ejecutar"}))
        write(tmp / "evidence/README.md", "Guarda aquí las pruebas del juego. Sigue docs/VERIFICACION.md.\n")
        write(tmp / "README.md", "# Proyecto de Roblox\n\nConsulta AGENTS.md y game.json. Continúa desde work.json.\n")
        need(not destination.exists(), "El destino acaba de crearse, se cancela la escritura")
        tmp.rename(destination)
    return str(destination)


def sources(root):
    need((root / "src").is_dir() and not (root / "src").is_symlink(), "src no es un directorio local")
    project = read(root / "default.project.json")
    allowed = {"$className": "DataModel", "$ignoreUnknownInstances": True}
    for key, path in MAPPING.items():
        node = allowed
        for service in path[:-1]:
            node = node.setdefault(service, {"$className": service, "$ignoreUnknownInstances": True})
        node[path[-1]] = {"$path": "src/" + key}
    need(project.get("tree") == allowed and project.get("emitLegacyScripts") is True,
         "Mapeo personalizado. Usa Rojo y actualiza la prueba de correspondencia para tu proyecto.")
    need(not (project.keys() - {"tree", "name", "emitLegacyScripts", "servePlaceIds", "servePort"}),
         "Opciones de proyecto no soportadas por el exportador básico. Usa Rojo.")
    files, seen, types = [], {}, set()
    for rel in snapshot(root):
        segments = Path(rel).parts
        need(len(segments) >= 3 and segments[1] in MAPPING, "Ruta no gestionada: " + rel)
        path = [*MAPPING[segments[1]], *segments[2:-1]]
        filename = segments[-1]
        match = re.fullmatch(r"([A-Za-z_][A-Za-z_0-9]*?)(\.client|\.server)?\.luau", filename)
        need(match and match[1].lower() != "init", "Usa Rojo para formatos avanzados. Archivo: " + rel)
        cls = {".server": "Script", ".client": "LocalScript", None: "ModuleScript"}[match[2]]
        need(cls == "ModuleScript" or (segments[1], cls) in {("server","Script"),("client","LocalScript")},
             "Contexto de script inválido: " + rel)
        for folder in path:
            need(re.fullmatch(r"[A-Za-z_][A-Za-z_0-9]*", folder), "Nombre de carpeta incompatible: " + folder)
        path.append(match[1])
        for i in range(1, len(path) + 1):
            original = ".".join(path[:i])
            ident = original.lower()
            record = (original, "folder" if i < len(path) else rel)
            need(seen.setdefault(ident, record) == record, "Conflicto en " + original)
        source = (root / rel).read_text(encoding="utf-8-sig")
        need(source.strip() and all(ord(c) >= 32 or c in "\n\t\r" for c in source), "Fuente vacía o inválida: " + rel)
        files.append((path, cls, source))
        types.add(cls)
    need({"Script", "LocalScript"} <= types, "Aún faltan el arranque de servidor o el de cliente.")
    return files


def xml(files):
    root = ET.Element("roblox", version="4")
    for key in ("null", "nil"):
        ET.SubElement(root, "External").text = key
    nodes = {(): root}
    for path, cls, source in files:
        for i, name in enumerate(path, 1):
            key = tuple(path[:i])
            if key in nodes:
                continue
            kind = cls if i == len(path) else (name if i == 1 or key == ("StarterPlayer", "StarterPlayerScripts") else "Folder")
            ref = "RBX" + digest(".".join(key).encode())[:32].upper()
            it = ET.SubElement(nodes[key[:-1]], "Item", {"class": kind, "referent": ref})
            prop = ET.SubElement(it, "Properties")
            ET.SubElement(prop, "string", name="Name").text = name
            if i == len(path):
                ET.SubElement(prop, "ProtectedString", name="Source").text = source
            nodes[key] = it
    ET.indent(root)
    return ET.tostring(root, encoding="unicode") + "\n"


def installer(files, version):
    entries = []
    for path, cls, code in files:
        destination = "{" + ",".join(map(literal, path)) + "}"
        entries.append("{" + destination + "," + literal(cls) + "," + literal(code) + "}")
    begin = "-- Instalador local · " + version + "\nlocal files = {\n" + ",\n".join(entries) + "\n}\n"
    return begin + (ROOT / "mcp/InstallTemplate.lua.txt").read_text(encoding="utf-8")


def build(root):
    root = Path(root).resolve()
    stamp = fingerprint(root)
    files = sources(root)
    out = root / "build" / stamp[:16]
    need(not (root / "build").is_symlink() and not out.is_symlink(), "Destino de build enlazado")
    outputs = {"Game.rbxlx": xml(files), "Install.luau": installer(files, stamp),
               "manifest.json": as_json({"revision":stamp, "scripts":[
                   {"path":".".join(p), "class":c, "sha256":digest(s.encode())} for p,c,s in files]})}
    need(fingerprint(root) == stamp, "Proyecto modificado durante la construcción")
    for name, data in outputs.items():
        p = out / name
        if p.exists():
            need(not p.is_symlink() and p.read_bytes() == data.encode(), "Se conserva una copia editada. Mueve antes " + str(p))
        else:
            write(p, data)
    return str(out)


def inside(root, relative):
    need(isinstance(relative, str) and relative and not Path(relative).is_absolute(), "Ruta de evidencia inválida")
    p = (root / relative).resolve()
    need(p.is_relative_to(root) and p.is_file() and p != root / "report.json", "Falta evidencia local: " + relative)
    return p


def text(value):
    return isinstance(value, str) and value.strip().lower() not in {"","todo","tbd","pendiente","n/a","...","ok"}


def requirements(spec):
    required = set(CORE)
    for item in spec["requirements"]:
        key = item["id"]
        need(isinstance(key, str) and re.fullmatch(r"R[0-9]+", key), "ID de requisito inválido")
        need(key not in required, "Requisito duplicado: " + key)
        required.add(key)
    for key, items in EXTRA.items():
        if spec["features"][key]:
            required.update(items)
    return sorted(required)


def checklist(root):
    spec = read(root / "game.json")
    need(spec.get("requirements"), "Define primero los requisitos de la idea")
    version = fingerprint(root)
    path = root / "evidence" / ("pending-" + version[:16] + ".json")
    need(not path.parent.is_symlink() and not path.is_symlink(), "Ruta de evidencias enlazada")
    if not path.exists():
        cases = []
        for key in requirements(spec):
            case = {"id":key, "status":"pending", "steps":"", "observed":"", "file":"", "sha256":""}
            if key == "dos_clientes":
                case["clients"] = 0
            cases.append(case)
        write(path, as_json({"revision":version, "studio":"", "open_issues":[], "cases":cases}))
    return str(path)


def gate(root):
    """Comprueba consistencia y cobertura. No determina si una captura o un registro es auténtico."""
    spec, work = read(root / "game.json"), read(root / "work.json")
    need(work.get("blockers") == [], "Hay bloqueos sin resolver")
    req = spec.get("requirements")
    need(isinstance(req, list) and req, "Falta la matriz de requisitos")
    ids = set()
    for item in req:
        key = item["id"]
        need(re.fullmatch(r"R[0-9]+", key) and key not in ids, "ID de requisito inválido o repetido")
        need(text(item["request"]) and text(item["acceptance"]), "Requisito sin criterio concreto: " + key)
        ids.add(key)
    tasks = work.get("tasks")
    need(isinstance(tasks, list) and tasks, "Faltan tareas ejecutadas")
    covered = set()
    for task in tasks:
        need(task["status"] == "done" and text(task["title"]), "Trabajo pendiente")
        need(isinstance(task["covers"],list) and set(task["covers"]) <= ids, "Tarea sin trazabilidad")
        covered.update(task["covers"])
    need(covered == ids, "Requisitos sin implementar: " + str(sorted(ids-covered)))
    features = spec["features"]
    need(set(features) == set(EXTRA) and all(isinstance(v, bool) for v in features.values()), "Faltan decisiones de alcance")
    current = snapshot(root)
    need(isinstance(work.get("baseline"),dict) and work["baseline"], "Falta la huella inicial")
    need(any(p != CONFIG.as_posix() and work["baseline"].get(p) != h for p,h in current.items()),
         "La muestra no cuenta como entrega. Implementa la idea.")
    required = set(requirements(spec))
    proofs = (root / "evidence").resolve()
    need(proofs.parent == root and proofs.name == "evidence", "Carpeta de evidencia fuera del proyecto")
    report = read(proofs / "report.json")
    need(report["revision"] == fingerprint(root), "Las pruebas pertenecen a otra revisión")
    need(text(report["studio"]) and report["open_issues"] == [], "Falta una sesión real o hay incidencias abiertas")
    need(isinstance(report["cases"], list), "Casos inválidos")
    found = set()
    for case in report["cases"]:
        key = case["id"]
        need(key not in found and case["status"] == "pass", "Caso repetido o fallido: " + key)
        need(text(case["steps"]) and text(case["observed"]), "Faltan pasos o resultado real en " + key)
        if key == "dos_clientes":
            need(type(case.get("clients")) is int and case["clients"] >= 2, "Falta la prueba con dos clientes")
        file = inside(proofs, case["file"])
        need(file.stat().st_size > 0 and digest(file.read_bytes()) == case["sha256"], "Evidencia alterada: " + key)
        found.add(key)
    need(required <= found, "Pruebas pendientes: " + ", ".join(sorted(required-found)))
    return f"Cobertura documentada de {len(found)} casos. Contrasta las evidencias con Studio. Sin publicación."


def status(root):
    work = read(root / "work.json")
    left = [task["title"] for task in work["tasks"] if task["status"] != "done"]
    spec = read(root / "game.json")
    return as_json({"revision": fingerprint(root), "pending": left,
                    "required_cases": requirements(spec), "blockers": work["blockers"], "next": work["next"]})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    subs = parser.add_subparsers(dest="command", required=True)
    new = subs.add_parser("new")
    new.add_argument("path", type=Path)
    new.add_argument("--name", required=True)
    new.add_argument("--mode", choices=MODES, default="libre")
    args = new.add_mutually_exclusive_group(required=True)
    args.add_argument("--idea")
    args.add_argument("--spec", type=Path)
    for command in ("build", "status", "gate", "hash", "checklist"):
        subs.add_parser(command).add_argument("path", type=Path, default=Path.cwd(), nargs="?")
    cli = parser.parse_args()
    root = cli.path.resolve()
    if cli.command == "new":
        print(create(root, cli.name, cli.spec.read_text(encoding="utf-8-sig") if cli.spec else cli.idea, cli.mode))
    elif cli.command == "hash":
        print(digest(root.read_bytes()) if root.is_file() else fingerprint(root))
    else:
        print({"build": build, "gate": gate, "status": status, "checklist": checklist}[cli.command](root))


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, KeyError, TypeError, AttributeError) as exc:
        sys.exit("Pendiente · " + str(exc))
