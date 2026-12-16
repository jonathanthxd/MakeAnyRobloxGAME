# My Walking House

Proyecto de Roblox independiente basado en la especificación maestra 1.0. La carpeta conserva las fuentes del juego dentro del repositorio de biblioteca, sin mezclar su runtime con los ejemplos reutilizables.

## Estado

Implementación en curso. La conexión MCP disponible apunta a otro lugar guardado; no se cambia ni publica. La entrega solo se declara lista después de probar el lugar final en Studio y cubrir A01–A18.

## Construcción

Requiere Rojo 7 y la versión de Rokit fijada por el repositorio:

```powershell
cd games/my-walking-house
rojo build -o MyWalkingHouse.rbxlx
```

Abre el archivo generado en un lugar local de desarrollo. No sincronices con un lugar publicado ni actives acceso a datos de producción. Prueba datos persistentes solo en una experiencia de desarrollo con claves separadas y API Services habilitado por su propietario.

## Principios de integración

- La fase, la economía, las recompensas, la propiedad de objetos y el guardado pertenecen al servidor.
- El cliente envía intenciones válidas y representa el estado confirmado.
- Los identificadores de pases quedan vacíos hasta que existan activos verificados y autorizados.
- Ninguna compra, publicación o llamada a datos de producción forma parte del desarrollo automático.
- Los criterios abiertos y las pruebas que no se hayan ejecutado se mantienen explícitos en `work.json`, `docs/Cobertura.csv` y `docs/Estado.md`.
