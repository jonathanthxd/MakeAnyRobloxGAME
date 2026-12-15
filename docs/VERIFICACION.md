# Qué significa terminar

El agente mantiene la matriz y reúne las pruebas. No debe entregar esta labor al usuario por comodidad. La versión a evaluar es el lugar guardado con su arte y código, aun si los scripts se generan por separado.

## 1. Matriz de aceptación

Tras leer el encargo completo, completa `game.json` en el proyecto generado. Conserva el título, la base y la idea original. Registra las decisiones de alcance de acuerdo con el género, marca las capacidades realmente necesarias e identifica cada sección o referencia visual. Las filas no pueden perderse al cambiar de herramienta o sesión. Ejemplo de estructura para una mecánica, no una lista exhaustiva.

```json
{
  "title": "Mensajeros del cielo",
  "idea": "Entregar pedidos en islas móviles",
  "base": "reparto",
  "features": {"movil": true, "multijugador": true, "persistencia": false, "compras": false},
  "decisions": ["Las islas esperan al mensajero durante el embarque"],
  "requirements": [
    {"id":"R1","source":"Idea, movimiento","request":"Islas que se desplazan","acceptance":"El avatar embarca y completa un ciclo de movimiento sin caer ni atravesar el suelo"},
    {"id":"R2","source":"Idea, entrega","request":"Entregar pedidos","acceptance":"Recoger en origen y entregar en destino aumenta exactamente una vez el contador"}
  ]
}
```

En `work.json`, conserva `baseline` tal como lo generó la herramienta. Añade tareas a `tasks`, con `title`, `covers` (lista de IDs), `status` y si procede dependencias. Usa estados pending, active, blocked y done. Guarda las causas en `blockers` y la acción que permite retomar en `next`. Una tarea de diseño no satisface por sí sola un requisito de jugabilidad. Si el agente solo tiene MCP y GitHub, usa la misma estructura en un registro de trabajo persistente disponible o [esta plantilla](../plantillas/ENTREGA.md). El jugador no debe recibir documentos privados mediante ReplicatedStorage.

## 2. Casos básicos

| ID | Qué observar y comprobar |
| --- | --- |
| entrada | Primera sesión con avatar válido, controles, guía y cámara. El jugador entiende cómo empezar |
| objetivo | Ejecutar la acción principal con el control normal. Feedback, reglas y puntuación corresponden a la intención |
| resultado | Victoria, derrota, cancelación o final libre según el diseño. Resultado consistente al repetir una entrada |
| repeticion | Segunda ronda o sesión, menús cerrados, conexiones y temporizadores sin duplicar. Reaparición y recuperación |
| errores | Primer error de Output en servidor y cliente, advertencias relevantes, estado estable al final y regresiones reparadas |
| guardado_proyecto | Guardar en el destino autorizado, volver a abrir la versión entregada y confirmar escena, controles y ruta crítica |
| R1, R2, … | Un caso adicional por cada requisito del pedido, incluidos ajustes visuales. Revisa las fuentes originales otra vez |

## 3. Casos condicionales

| Característica en game.json | Casos | Evidencia mínima |
| --- | --- | --- |
| multijugador | dos_clientes, reingreso | Al menos dos clientes separados. Una acción simultánea, un cliente que sale y otro que entra, visibilidad compartida y privada |
| movil | tactil | Perfil, resolución, orientación y uso real de controles táctiles en simulador o dispositivo. Sin solapamientos o textos ilegibles |
| persistencia | guardado_datos, recuperacion | Reingreso con datos intactos y fallo controlado de lectura o escritura que no borra progreso |
| compras | recibo_repetido | Mismo identificador de recibo repetido sin duplicación. Distinguir pruebas simuladas de una validación real autorizada |

Para otros sistemas añade requisitos específicos. Por ejemplo, atascos y retorno de cámara en vehículos, llegada tardía en grupos, localización, partidas largas, eventos de tiempo y varios niveles de calidad gráfica. Si el encargo fija un objetivo de rendimiento, mide en el hardware indicado y documenta lo que no esté disponible.

## 4. Obtener la evidencia

1. Inspecciona y guarda las fuentes. Corrige problemas estáticos. Compila el proyecto apropiado a su flujo. Los tests de una biblioteca no prueban el juego final.
2. Si usas la CLI, ejecuta `python tools/game.py checklist RUTA`. Recibirás la ruta de un JSON pendiente por revisión, con todos los casos requeridos. No se sobrescribe un borrador existente. `python tools/game.py status RUTA` enumera trabajo y cobertura necesarios.
3. Entra en Play, prueba la ruta normal sin comandos que concedan éxito, contrasta las medidas del servidor y del cliente y revisa pantalla y consola. Guarda capturas, resultados medidos o registros reales en `evidence/` con rutas relativas. Retira datos privados y nunca incluyas credenciales. Se puede compartir una traza entre casos si contiene claramente la evidencia de todos.
4. Si un caso falla, abre la incidencia, corrige su causa y repite los casos afectados. Cuando cambian game.json, las fuentes o el mapeo, la huella del proyecto cambia. Vuelve a comprobar la entrega final y conserva la evidencia anterior por separado. Registra también la versión del escenario editado a mano, fuera de esa huella.
5. Cuando corresponda, guarda una copia completa del archivo de Studio o su versión en el lugar autorizado. Reabre esa copia y verifica el recorrido final. Para `guardado_proyecto` incluye la referencia exacta a esa versión en `observed`. No reemplaces una versión con mapa por la salida de una compilación parcial.
6. El agente completa `studio` con la sesión y versión, y `open_issues` con lo que siga fallando. En cada caso apunta `steps`, `observed`, `file` relativo a evidence, `sha256` y `status`. Para `dos_clientes` registra el entero `clients`. Calcula cada huella con `python tools/game.py hash RUTA/evidence/archivo`. Solo usa pass cuando se haya observado el resultado correcto.
7. Conserva el informe completo en `evidence/report.json`. Ejecuta `python tools/game.py gate RUTA`. Vuelve al trabajo si falta algo. Fuera de la CLI aplica las mismas comprobaciones directamente contra los resultados del MCP.

El validador verifica cobertura, estructura, cambios respecto al punto de partida, bloqueos, archivos y huellas. No puede acreditar por sí solo que el agente haya jugado, que una captura sea auténtica, que se haya trasladado todo el documento de diseño o que un mapa externo no haya cambiado. La revisión en Studio y la comparación humana o por el agente siguen siendo necesarias.

## 5. Entregar con precisión

- **Listo para jugar en Studio** cuando la versión guardada funciona, se cumplieron los criterios y no quedan defectos relevantes sin resolver.
- **Construido, verificación pendiente** si faltan pruebas en el motor, dispositivos u otro requisito. Continúa todo lo que sí esté al alcance. Explica la dependencia concreta y el punto de reanudación si no puedes resolverla.
- **Publicado** solo tras una publicación autorizada y confirmada en el destino correcto. Verifica también acceso y permisos de recursos.

Entrega una ruta jugable, controles, resumen de funciones, versión, fuentes, evidencia real, limitaciones y cambios que el agente decidió por su cuenta. No presentes objetivos estimados como datos observados.
