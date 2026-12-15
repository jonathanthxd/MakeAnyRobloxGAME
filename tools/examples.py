"""Reconstruye las seis instantáneas de ejemplo dentro de esta biblioteca."""
from pathlib import Path
import tempfile
from game import MODES, ROOT, build, create

NAMES = ("Jardines del viento", "Circuito del bosque", "Correo de las islas", "Luz en equipo", "La isla segura", "Taller de nubes")

if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as d:
        dest = ROOT / "examples"
        dest.mkdir(exist_ok=True)
        for mode, title in zip(MODES[1:], NAMES):
            project = Path(d) / mode
            create(project, title, "Ejemplo de " + mode, mode)
            data = (Path(build(project)) / "Game.rbxlx").read_bytes()
            target = dest / (mode + ".rbxlx")
            if target.exists() and target.read_bytes() != data:
                raise SystemExit(f"Conserva aparte {target} antes de regenerar el ejemplo")
            target.write_bytes(data)
            print(target.name)
