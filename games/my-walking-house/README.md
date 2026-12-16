# My Walking House

Prototipo original basado en la especificación maestra adjunta. Todo el código de este juego está aislado bajo esta carpeta y se monta en Roblox con Rojo.

## Proyecto

- **Fase:** prototipo de juego; no listo para publicar.
- **Código:** `src/shared`, `src/server`, `src/client`.
- **Pruebas de aceptación:** `tests/cases.csv` contiene Q001–Q068.
- **Estado verificable:** `docs/Estado.md`, `docs/Cobertura.csv`, `work.json`.
- **Pases:** no hay IDs ni compras reales configuradas.

## Sincronizar con un lugar de desarrollo nuevo

Desde la raíz del repositorio, instala las herramientas definidas en `rokit.toml`, instala el plugin de Rojo y ejecuta:

```sh
rojo serve games/my-walking-house/default.project.json
```

Conecta Rojo a una copia de desarrollo aislada. Revisa el árbol sincronizado antes de guardar. No sincronices con la muestra del repositorio ni publiques la experiencia.

Para compilar una copia XML:

```sh
mkdir -p build
rojo build games/my-walking-house/default.project.json -o build/my-walking-house.rbxlx
```

El proyecto genera su escena al iniciar Play; la exportación de scripts sola no es evidencia de aceptación. DataStore puede quedar temporal cuando Studio no permita guardar. Consulta `docs/Estado.md` antes de retomar.
