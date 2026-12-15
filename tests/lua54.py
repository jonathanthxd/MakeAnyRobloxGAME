"""Prueba opcional en Linux con liblua5.4. Solo ejecuta fuentes revisadas del propio proyecto."""
import ctypes as c
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
lib = c.CDLL("liblua5.4.so.0")
P, S, I = c.c_void_p, c.c_char_p, c.c_int


def bind(name, ret, *args):
    func = getattr(lib, name)
    func.argtypes, func.restype = list(args), ret
    return func


def run(code, execute=True):
    state = bind("luaL_newstate", P)()
    try:
        bind("luaL_openlibs", None, P)(state)
        r = bind("luaL_loadstring", I, P, S)(state, code.encode())
        if not r and execute:
            r = bind("lua_pcallk", I, P, I, I, I, c.c_longlong, P)(state, 0, 0, 0, 0, None)
        if r:
            raise ValueError(bind("lua_tolstring", S, P, I, P)(state, -1, None).decode())
    finally:
        bind("lua_close", None, P)(state)


if __name__ == "__main__":
    for folder in ("src", "mcp"):
        for p in (ROOT / folder).rglob("*.luau"):
            run(p.read_text(), False)
    pre = ""
    for folder in ["src/server", "library/modules"]:
        for script in (ROOT / folder).glob("*.luau"):
            if ".server." in script.name:
                continue
            pre += f'package.preload["../{folder}/{script.stem}"] = function()\n'
            pre += script.read_text(encoding="utf-8") + '\nend\n'
    run(pre + (ROOT / "tests/rules.luau").read_text())
