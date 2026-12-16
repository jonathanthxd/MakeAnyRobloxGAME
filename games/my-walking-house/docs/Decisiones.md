# Decisiones de desarrollo

| ID | Decisión | Motivo | Estado |
|---|---|---|---|
| D01 | Proyecto separado en `games/my-walking-house` | La biblioteca no debe quedar acoplada al runtime de un juego. | Adoptada |
| D02 | Rama `game/my-walking-house` | Aislar los cambios y mantener intacta `main`. | Adoptada |
| D03 | El lugar activo no es destino de escritura | Es una experiencia guardada con datos existentes; el contrato requiere lugar de desarrollo propio. | Adoptada |
| D04 | Geometría original hecha con piezas nativas mientras no haya activos verificados | Evita depender de modelos ajenos o IDs inventados. | Adoptada |
| D05 | Compra estética solo con pase real configurado y verificado | No gastar Robux ni crear transacciones ficticias durante desarrollo. | Adoptada |
| D06 | Guardado con esquema versionado y fallos explícitos | Una lectura fallida jamás debe reemplazar un perfil existente. | Pendiente de implementación |
