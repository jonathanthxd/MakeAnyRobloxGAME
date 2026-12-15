# MakeAnyRobloxGAME

Biblioteca de producción de juegos de Roblox para ChatGPT Work y Codex con Roblox Studio MCP. Convierte una idea o especificación en un juego independiente mediante planificación, implementación, pruebas y correcciones autónomas.

## Empezar con ChatGPT

Conecta Roblox Studio MCP y pega el mensaje de [PROMPT.md](PROMPT.md) en un chat con acceso a este repositorio privado. Adjunta tu idea o documento completo. El agente debe organizar sus pasos y continuar hasta verificar la entrega.

## Contenido

| Ruta | Uso |
| --- | --- |
| [AGENTS.md](AGENTS.md) | Instrucciones de ejecución autónoma |
| [docs](docs) | Flujo de Studio, producción, rutas y criterios de entrega |
| [library](library/README.md) | 41 guías especializadas y cuatro módulos reutilizables |
| [.agents/skills](.agents/skills) | Seis skills propias para producción y pruebas |
| [src](src) | Juego de ejemplo con lógica de servidor, escena y HUD |
| [examples](examples) | Seis variantes locales para abrir en Studio |
| [tools](tools) | Generador de proyectos, empaquetado y verificación |
| [mcp](mcp) | Inspección, pruebas e instalador para lugares locales nuevos |
| [kit](kit) | Guía interactiva y paquetes originales |
| [plantillas](plantillas) | Registro de recursos y pruebas |
| [tests](tests) | Pruebas automáticas y simulaciones |

## Trabajar con archivos locales

Requiere Python 3.10+. Para Rojo y herramientas de análisis instala Rokit según [Studio](docs/STUDIO.md).

```powershell
python tools/game.py new ../MiJuego --name "Mi juego" --mode libre --idea "Mi idea"
python tools/game.py status ../MiJuego
```

El modo libre prepara un proyecto para desarrollar desde cero. También existen islas, circuito, reparto, equipo, refugio y taller. El agente adapta la base a la idea completa. La construcción genera Game.rbxlx e Install.luau en build de la copia. Abre el lugar en Studio para probarlo.

```powershell
python tools/game.py build ../MiJuego
python tools/game.py checklist ../MiJuego
python tools/game.py gate ../MiJuego
```

El último comando exige requisitos y evidencias reales. Consulta [verificación](docs/VERIFICACION.md). Las pruebas de biblioteca incluyen compilación Luau, Rojo, simulaciones y controles del generador en [GitHub Actions](.github/workflows/check.yml).

## Alcance

Las muestras ofrecen seis recorridos pequeños. Los demás géneros se desarrollan según la especificación del usuario. Studio MCP y las pruebas reales son necesarios para acreditar la experiencia en el motor. Las compras y la publicación requieren configuración y autorización específicas. Consulta [avisos de terceros](THIRD_PARTY_NOTICES.md).
