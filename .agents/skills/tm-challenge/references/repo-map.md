# Mapa del repo y patrón de diseño

Verificado contra el checkout inicial. Si el repo cambió, manda el código.

## Arquitectura

```
main.lua            arranque, teclado, bucle, F5. Mezcla tu juego con la infraestructura
conf.lua            ventana 960x540, redimensionable, t.version = "11.4"
src/mundo.lua       física, colisiones, estado. Lua puro, sin love.*  ← aquí va la lógica
src/pintar.lua      dibujo del mundo y del panel de requisitos         ← aquí va lo visual
src/util.lua        reloj, limitar, contar, porcentaje (¡con trampas!)
src/requisitos.lua  cliente del goteo (INFRA)
src/decision.lua    pantalla del minuto 30 y tecla E (INFRA)
src/plan.lua        pantalla del plan sellado (INFRA)
src/hilo_red.lua    hilo de red: https de LÖVE / curl oculto (INFRA)
src/json.lua        decodificador JSON (INFRA)
tests/correr.lua    corredor: lista FIJA de specs
tests/*_spec.lua    cada spec exporta function(t) con t(nombre, function(esperar) ... end)
```

Patrón: **separación en tres capas + bucle de juego**.

| Capa | Responsabilidad | Prohibido |
|---|---|---|
| `mundo` | Estado y reglas. `mundo.nuevo(ancho, alto, nivel)`, `m:actualizar(dt, entrada)`, `m:reiniciar()` (la instancia es `mundo` en `main.lua`, el módulo `mundoJuego`) | `love.*`, leer teclado, dibujar |
| `pintar` | Lee el estado y dibuja (`pintar.mundo(m)`) | Decidir reglas, mutar el mundo |
| `main` | Traduce teclado → tabla `entrada` `{izquierda, derecha, saltar}`, llama a mundo y pintar | Lógica de juego |

Contrato de entrada: `main.lua` hace `pcall(mundo:actualizar, dt, entrada)` y
`pcall(pintar.mundo, mundo)`. Un error tuyo se enseña en pantalla y **no tumba el
reloj**; se limpia con `R` o recargando.

Para añadir comportamiento sigue la misma forma: nuevos campos en las tablas del
mundo (componentes como tablas planas), una función pura por regla, y `pintar`
solo las lee. Detalle de patrones permitidos en [triage](triage.md#patrones-permitidos).

## Dónde engancha cada tipo de requisito

| Requisito típico | Mundo | Pintar | Main |
|---|---|---|---|
| Monedas, marcador, vidas, meta | listas/contadores en `mundo`, colisión con `solapan` | HUD | — |
| Nuevo control o acción | rama en `actualizar` según `entrada.<accion>` | — | tecla → `entrada` |
| Dirección, animación | campo `jugador.mirando` | usarlo al dibujar | — |
| Temporizador | `mundo.tiempo += dt` (no el reloj del reto) | `util.reloj` (¡ver trampas!) | — |
| Modos / estados | campo `mundo.estado` + tabla de transiciones | según estado | — |
| Sonido, red, multijugador | normalmente **FUERA** | | |

## Teclas ocupadas en `main.lua`

| Tecla | Efecto | Riesgo |
|---|---|---|
| `← → A D`, `espacio ↑ W` | mover / saltar | — |
| `R` | reinicia el mundo y limpia el error | — |
| `C`, `1`–`9` | **copia** requisitos al portapapeles | Chocan con cualquier control numérico (p. ej. elegir respuesta) |
| `E` | entrega ya y abre la pantalla de decisión | **Sin cancelar**: solo sale enviando un motivo |
| `TAB` | oculta el panel de requisitos | — |
| `F5` | recarga `src/*` no-INFRA | Ver abajo |
| `Esc` | cierra el juego | — |

Si un requisito pide teclas, elige letras libres (`Q`, `F`, `Z`, `X`, `Shift`…) y
anótalo en `SUPUESTOS.md`.

## F5 y recarga

- Suelta y recarga los módulos `src.*` que no estén en `INFRA` (`main.lua:44`).
- **No recarga `main.lua`**: cambiar `main.lua` exige reiniciar con `love .`, que reanuda la partida desde `.tm-run`.
- `recargar()` crea un `mundo` nuevo y solo conserva `jugador.x` y `jugador.y`
  (`main.lua:65`). Todo estado que añadas (vidas, puntos, nivel) **se pierde en F5**.
  O copias ese estado en `recargar()` o evitas F5 cuando haya estado que cuidar.
- Un módulo nuevo en `src/` entra en la recarga automáticamente; uno que deba sobrevivir
  a F5 tendría que ir en `INFRA`, pero eso es tocar infraestructura: no lo hagas.

## Pantalla

El panel de requisitos ocupa los 360 px de la derecha (`pintar.requisitos`).
El escenario útil es ~600 px de ancho; `TAB` lo oculta. `love.resize` solo actualiza
`mundo.ancho/alto`: el suelo de los niveles no se reajusta.

## Trampas conocidas (leer antes de usar)

| Dónde | Qué pasa | Evidencia de por qué los tests no lo ven |
|---|---|---|
| `src/util.lua` `reloj`, `contar`, `porcentaje` | **Corregidos antes del reto** (65 s → `"1:05"`, `contar` ya incluye el último, `porcentaje` redondea) con tests nuevos en `tests/util_spec.lua`. Ver `SUPUESTOS.md` | Los originales solo probaban 90 s, un `false` al final y 5/10 |
| `src/util.lua` `util.limitar` | Si `min > max` devuelve `min` sin avisar | Sin caso |
| `src/mundo.lua` | No hay velocidad terminal; con `dt` capado a 1/30 un salto desde muy alto podría atravesar una plataforma de 18 px | Sin caso |
| `src/mundo.lua` `actualizar` | Caer por debajo de `alto + 200` quita una vida y recoloca al inicio (no hay checkpoint) | Test "caer por un hueco cuesta una vida" |
| `src/requisitos.lua:91` | El correo va sin URL-encode: un `+` en el correo llega como espacio | Sin red en tests |
| `tests/correr.lua:28` | Specs en lista fija | Un `_spec.lua` nuevo no corre si no lo añades |
| `tests/sintaxis_spec.lua` | Compila **todo** `.lua` del repo: un fichero suelto roto pone la suite en rojo | — |

Decisión por cada trampa que toques: arreglarla, acotarla con un test, o dejarla
escrita en `SUPUESTOS.md`. Las tres valen; construir encima sin mirar, no.

## Estado de arranque (para saber qué hay que construir)

Un jugador (`28x36`) que corre y salta en un suelo y dos plataformas (escalones de 90 px;
el salto sube ≈107). No hay vidas, enemigos, monedas, meta, estados ni sonido.
