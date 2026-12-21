# Hallazgos del reto técnico — lo ambiguo y lo que hay que considerar

> Análisis previo a la partida, hecho **sin abrir el reto** (sin `love . --run`, sin llamar al servidor).
> Fuentes leídas: `README.md`, `POSTULAR.md`, `SUPUESTOS.md`, `main.lua`, `src/*`, `tests/*`, `.gitignore`, `demo/*`
> y los skills `tm-apply` / `tm-reto`. Estado del correo: clave recibida, partida sin abrir, cierre el
> **lunes 21 de diciembre, 23:59 (hora de Lima)**. El skill resultante está en `.agents/skills/tm-challenge/`.

Esto sirve a dos fines: (1) decidir cómo actuar durante el reto y (2) poder decir, en la entrega y con
la cortesía que el propio README pide ("si algo te parece mal medido o mal explicado, dilo"), dónde
la redacción deja huecos. Cada hallazgo lleva una **acción** para mí y, cuando procede, una **redacción
más precisa** que se podría proponer a TailorMind.

Severidad: **Alta** = puede costar el reto o la entrega · **Media** = causa dudas o tiempo perdido · **Baja** = pulido.

---

## A. Redacción ambigua o contradictoria del enunciado

| # | Sev. | Qué dice | Dónde está el hueco | Acción mía | Redacción más clara |
|---|---|---|---|---|---|
| A1 | Alta | `.gitignore` excluía `PLAN-SELLADO.md`, `REQUISITOS-RECIBIDOS.md`, `chat.md` y `SUPUESTOS.md`; el README manda **entregarlos** en un repo público | Un repo entregado tal cual no los contenía. El comentario original decía que se colaron "30 requisitos del banco a un repo público" | **Resuelto:** los quité del `.gitignore` y los versiono porque son parte de la entrega. Dejé `.tm-run` ignorado (lleva la clave). Pendiente: confirmar con `billy@tailormind.io` que publicar `REQUISITOS-RECIBIDOS.md` está bien | "Estos ficheros están ignorados para que no se publiquen por accidente; para entregarlos usa `git add -f`" o entrega privada de esos ficheros |
| A2 | Alta | "Medimos qué decides… qué preguntas" | **No hay canal para preguntar**: el servidor solo devuelve requisitos y recibe plan/decisión. No se dice si preguntar es al agente, a un humano o por escrito | Interpretación: preguntar = dejarlo visible en el chat con el agente y en `SUPUESTOS.md`. Documentar esa interpretación como supuesto | "Las preguntas se hacen a tu agente y se registran en `chat.md`; no hay evaluador en tiempo real" (o indicar un canal) |
| A3 | Alta | "Un repo tuyo, público" | No dice **cómo se entrega la URL**: ni el README, ni la pantalla final ("sube el repo"), ni `decidir` la piden. `tm-apply` tiene un campo `repo`, pero solo para postular | Acción: **decidido** — entrego un zip (rama `feat/jota-apply`, con `.git`, sin `.tm-run`), sin PR ni push al repo del reto; confirmar por correo que lo aceptan | "Responde al correo con la URL" o campo `repo` en la pantalla final |
| A4 | Alta | Correo: "Son 30 minutos, cuando te venga bien **antes de esa hora**" (21/12 23:59 Lima) | ¿La hora límite es para **abrir** la partida o para **terminar y entregar**? ¿Y los 10 min de prórroga? ¿Cuenta el último commit? | Tomar el supuesto más seguro: **terminar y entregar** antes de las 23:59 (abrir antes de las ≈23:10) | "Debes empezar antes de HH:MM" o "la entrega debe estar publicada antes de HH:MM" |
| A5 | Media | Cuatro cosas distintas son "lo que más pesa" | README: el orden de corrección (1. qué dejaste fuera); luego "una última, **la que más pesa**: software por minuto"; "`chat.md` … es **lo que más miramos**"; POSTULAR: la especificación "es lo que leemos". No hay jerarquía única | Optimizar lo común a todas: pocas cosas terminadas, supuestos visibles, transcripción completa | Una sola lista numerada con pesos, o "no hay una única variable; se leen todas" |
| A6 | Media | "Diez pruebas en verde" | El repo trae **16** (motor 7, util 4, json 4, sintaxis 1) | Esperar 16; si salen 10 algo cambió | Poner el número real o decir "una suite en verde" |
| A7 | Media | "Cinco decisiones y una línea" | `src/plan.lua` tiene **6** filas (la 6.ª: "cuando llega un requisito, lo primero que hago") más la línea libre | Tener preparadas las 6 respuestas (borrador en `references/triage.md`) | "Seis decisiones y una línea" |
| A8 | Media | "Un requisito, un commit" | ¿Qué hacer con un requisito que se **descarta**, que **contradice** a otro o que se **retoca** después? ¿Y un commit de arreglo o de tests? | Un commit por requisito entrado; descartados → commit de nota en `SUPUESTOS.md` con su id; retoques con `R-xx:` del requisito original | Regla explícita para descartes, fixes y commits de soporte |
| A9 | Media | `chat.md`: "sesión completa … cruda, sin editar" | (a) ¿La conversación de **preparación** (antes de sellar) forma parte? (b) El repo es público y la transcripción contendrá correo, clave y rutas locales: "sin editar" choca con no filtrar secretos. (c) La ayuda dice `/export` de Claude Code; con otros agentes solo "copiar y pegar" (y los agentes que compactan contexto no guardan la conversación literal en el chat) | Abrir una sesión nueva al sellar el plan; tachar solo secretos con marcador visible y declararlo; exportar del log de sesión | "Incluye desde que sellas el plan. Puedes tachar secretos con `[OCULTO]`" |
| A10 | Media | "El reloj arranca cuando sellas" / "Los requisitos caen en 0,4,…,28" | Los minutos los lleva el servidor y llegan enteros; con la red lenta el panel puede ir hasta 20 s por detrás (sondeo cada 20 s). No se dice si el último (minuto 28) llega "a tiempo" para el sondeo | Considerar que el requisito del 28 puede verse en 28:00–28:20; planear el cierre sin depender de él | Indicar la tolerancia del sondeo |
| A11 | Media | "Tres cosas terminadas, probadas y jugables" | No define **terminada** (¿test automático? ¿prueba manual? ¿commit?) | Mi definición: pasa `--test` si es lógica, la probé a mano, está commiteada y anotada | Definición de "hecho" de una línea |
| A12 | Media | "Dejar algo fuera por escrito **puntúa más** que entregarlo a medias" + "tres cosas terminadas valen más que siete a medias" | Se puede leer como incentivo a **no intentar** lo difícil. No dice dónde está el equilibrio | Intentar siempre; recortar solo cuando el tiempo o el riesgo lo justifiquen y con motivo | "No dejes fuera por pereza: justifica con tiempo o riesgo" |
| A13 | Baja | Pedir una especificación "con la que arrancarías a tu agente" y luego "arquitectura de astronauta" no | Mi especificación de postulación enumera patrones (FSM, Memento, Strategy, Adapter, Null Object…) y el README dice que el código se mira **al final** y sin astronautas | En el reto aplicar el mínimo de patrones (ver `references/triage.md#patrones-permitidos`) | — |
| A14 | Baja | Premisa: "…que se juegue en escritorio y en el navegador" | El armazón usa `love.thread`, `ffi`, `io.popen`, `curl`: **no corre en love.js**. No se pide exportación web en el reto, pero la premisa sí | No intentar web en los 30 min; si lo pidiera un requisito, `FUERA` con motivo | Aclarar que el reto es solo escritorio |
| A15 | Baja | `--run TU@CORREO` | En PowerShell `love` no está en el PATH y `love.exe` no imprime consola; el README solo muestra `love .` | Usar `lovec.exe` para `--test` y la ruta completa para `--run` | Añadir una nota para Windows |
| A16 | Baja | `tm-reto` usa `head -1 .tm-run` | No existe en PowerShell | Usar `Get-Content .tm-run -TotalCount 1` | Variante PowerShell en `POSTULAR.md` |

---

## B. Hallazgos técnicos del armazón

El README avisa: "esto no es código de confianza". Son trampas **plantadas o accidentales** que un requisito típico
(marcador, vidas, tiempo) va a pisar. Detalle y líneas en `.agents/skills/tm-challenge/references/repo-map.md`.

| # | Sev. | Hallazgo | Impacto probable | Decisión sugerida |
|---|---|---|---|---|
| B1 | Alta | **Corregido** (`src/util.lua`). `contar` recorría `1..#lista-1` e ignoraba el último elemento; el test pasaba porque el último era `false` | Un marcador de monedas (`R-10: monedas y marcador`) contaría de menos | Hecho + test que incluye el último elemento, lista vacía y lista de uno |
| B2 | Alta | **Corregido**. `reloj` no rellenaba segundos: 65 → `"1:5"` | Cualquier cronómetro en pantalla se veía mal | Hecho con `("%d:%02d"):format(m, s)` + test |
| B3 | Media | **Corregido**. `porcentaje` decía "redondeado" pero usaba `floor` (2/3 → 66) | Porcentajes que no coinciden con lo esperado | Ahora redondea (2/3 → 67) + test |
| B4 | Alta | `recargar()` (F5) reconstruye `mundo` y solo conserva `x`,`y` (`main.lua:65`) | Vidas, puntos y estado se pierden al pulsar F5 | Evitar F5 con estado vivo, o copiarlo en `recargar()` |
| B5 | Alta | `1`–`9` copian requisitos y `E` abre la entrega **sin cancelar** (`main.lua:198-203`) | Controles numéricos chocan; una `E` accidental compromete la entrega | Teclas libres (Q, F, Z, X, Shift) y anotarlo |
| B6 | Media | `tests/correr.lua:28`: lista fija de specs | Un `_spec.lua` nuevo no corre sin registrarlo | Añadir a un spec existente o registrar |
| B7 | Media | `tests/sintaxis_spec.lua` compila todo `.lua` del repo | Un fichero de prueba suelto en rojo rompe la suite | No dejar `.lua` temporales |
| B8 | Media | `src/requisitos.lua:91`: el correo no se URL-encodea (`+` → espacio) | Si el correo lleva `+`, `empezar` podría fallar o abrir otra partida | Usar un correo sin `+` o avisar |
| B9 | Media | `main.lua` no se recarga con F5 | Cambios de teclado/entrada exigen reiniciar `love .` | Reiniciar: `.tm-run` reanuda la partida, no abre otra |
| B10 | Baja | Si ya existe `.tm-run`, `--run` **reanuda** y se salta el plan | Un `.tm-run` viejo evitaría el plan sellado | Comprobar que no existe antes de empezar (hoy no existe) |
| B11 | Baja | El panel ocupa 360 px de 960; `love.resize` no reajusta el suelo | HUD y nivel se solapan con el panel; suelo corto al ensanchar | Diseñar para ≈600 px o usar TAB |
| B12 | Baja | Sin velocidad terminal; caer desde muy alto podría atravesar plataformas de 18 px | Solo con niveles altos | Limitar `vy` si el nivel crece |
| B13 | Baja | Sonido, red o multijugador: sin base en el repo | Candidatos a `FUERA` | `FUERA` con motivo |

---

## C. Lo que hay que considerar para el reto

1. **Mi especificación (`Specification.md`) no es el reto.** Describe un juego de trivia con viento y checkpoint; los requisitos reales llegan por sorteo
   y probablemente sean pequeños y de este armazón (marcador, dirección del personaje, "modo tranquilo"…). Riesgo: construir mi propio producto en vez de
   responder al enunciado. Úsala solo para preferencias (separación de capas, autonomía, orden de sacrificio).
2. **Los requisitos "no caben" por diseño.** Con 8 requisitos en 30 min (≈3,75 min cada uno) el éxito es triar, no completar.
3. **Un banco de requisitos mayor.** Los ids de ejemplo (R-02, R-10, R-30, R-70) y el aviso del `.gitignore` (30 del banco) indican que no son consecutivos:
   el id del commit es el del requisito, no un contador.
4. **Plantillas de trampa conocidas** (según demo y docs): término inexistente ("modo tranquilo", "modo silencioso" → preguntar o asumir y escribir),
   requisito inviable (multijugador → `FUERA`), contradicciones entre requisitos, y funciones de `util` con bugs.
5. **Transparencia.** Dejar escrito en `SUPUESTOS.md` que se preparó un skill (`.agents/skills/tm-challenge`) antes de la partida, y no afirmar
   que algo es "mío" si lo generó el agente sin revisarlo.
6. **Ventana horaria.** El cierre es hoy a las 23:59 (Lima). Reservar ≈60 min de colchón: arrancar a más tardar ≈22:30 para poder usar los 10 min de prórroga y entregar con margen.
7. **Entorno.** LÖVE está en `C:\Program Files\LOVE` (`lovec.exe` para ver la consola); `love` no está en el PATH.
   `curl.exe` debe estar disponible (el panel indica la vía).

## D. Preguntas para enviar a `billy@tailormind.io` (una sola vez, corto)

1. ¿Por qué canal enviamos la URL del repo y hasta qué hora (¿abrir o entregar antes de las 23:59 de Lima)?
2. ¿Puedo publicar `REQUISITOS-RECIBIDOS.md` y `PLAN-SELLADO.md` en un repo público, dado que `.gitignore` los excluye?
3. ¿Se incluye en `chat.md` la conversación previa al sellado del plan, y está bien tachar secretos (clave, correo)?

Si no hay respuesta a tiempo: aplicar los supuestos de la columna "Acción" y escribirlos en `SUPUESTOS.md`.

## E. Lista para arrancar

- [x] Skill `tm-challenge` (`.agents/skills/tm-challenge/`)
- [x] Mapa del repo, trampas y teclas ocupadas
- [x] Borrador del plan y bucle de triage
- [x] Bugs de `util.lua` corregidos y `lovec.exe . --test` en verde (19 pruebas)
- [x] `.gitignore` sin los ficheros de entrega
- [ ] Decidir el correo para `--run` (sin `+`) y tener a mano la clave (no se guarda en el repo)
- [ ] Confirmar el canal de entrega con `billy@tailormind.io`
- [ ] Sesión nueva de agente al sellar el plan

## F. ¿Corregir antes del reto o durante? (decisión)

**Corregir ya lo barato y probado; dejar el resto para cuando un requisito lo exija.**

| Cosa | Decisión | Motivo |
|---|---|---|
| Bugs de `util.lua` (B1–B3) | **Hecho antes** | El README permite "tocar el motor" antes y no cuenta tiempo. Son 3 líneas con test; en la partida costarían ≈2 min cada uno y compiten con los requisitos. Queda registrado en `SUPUESTOS.md` |
| F5 pierde vidas y puntos (B4) | **No tocar ahora** | `recargar()` vive en `main.lua`, junto a la infraestructura, y aún no existe ese estado. Cuando un requisito añada vidas/puntos, se decide: copiarlo en `recargar()` o no usar F5. Es una puerta de arquitectura |
| Teclas `1`–`9` / `E` (B5) | **Convención, sin código** | Basta usar otras teclas (`Q`, `F`, `Z`, `X`, Shift) y anotarlo |
| Conteos del README (diez pruebas, cinco decisiones) | **No es nuestro** | Es redacción de TailorMind; va como comentario en la entrega, no se edita |
| `Specification.md` | **Sin cambios** | Es la spec de postulación, no el alcance del reto |

Riesgo consciente: arreglar antes también quita la oportunidad de "demostrar que lo detectas" durante la partida.
Se compensa dejándolo escrito (este archivo, `SUPUESTOS.md` y `chat.md`).
