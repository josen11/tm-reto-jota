---
name: tm-challenge
description: Prepara y ejecuta el reto técnico de TailorMind (platformer en Lua/LÖVE, 30 minutos, requisitos que llegan por goteo y no caben todos). Úsalo para analizar el repo antes de la partida, redactar el plan sellado, triar cada requisito R-xx (entra / entra con supuesto / preguntar / fuera), implementar respetando mundo/pintar/main, llevar SUPUESTOS.md y un commit por requisito, decidir en el minuto 30 y armar la entrega (chat.md, PLAN-SELLADO.md, REQUISITOS-RECIBIDOS.md). Disparadores - "reto TailorMind", "tm-challenge", "llegó un requisito", "R-10", "minuto 30", "entrego ya", "prepárame para el reto". No sirve para postular (usa tm-apply) ni para consultar el servidor (usa tm-reto).
---

# tm-challenge

Playbook del reto técnico de TailorMind. Lo que se evalúa **no es cuánto haces**,
sino qué decides: qué entra, qué se queda fuera, qué se pregunta y qué se escribe
cuando el enunciado no lo dice. Meta: **la mayor cantidad de software que funcione,
en el menor tiempo, diciendo en voz alta lo que se sacrificó.**

Las rutas van relativas a la raíz del repo del reto. Antes de fiarte de un dato de
este skill (tiempos, teclas, módulos), compruébalo en el checkout: el reto cambia
entre tandas.

## Reglas duras

1. **No arranques el reto por tu cuenta.** Nunca lances `love . --run`, ni llames
   a `accion=empezar`, ni selles el plan: el reloj corre en el servidor y solo la
   persona decide cuándo empieza. `--test` y leer código no gastan reloj.
2. **No toques la infraestructura del reto**: `src/requisitos.lua`, `src/decision.lua`,
   `src/plan.lua`, `src/hilo_red.lua`, `src/json.lua`, ni el bloque de reloj/red de
   `main.lua`. Ahí vive la evidencia del trabajo.
3. **Durante el reto, nunca hagas `git commit`, `git push`, `rebase` ni `reset`**: el agente deja los cambios sin commitear y la persona
   los revisa y commitea. Tu entregable por requisito es el mensaje de commit listo para copiar.
4. **No edites a mano** `PLAN-SELLADO.md` ni `REQUISITOS-RECIBIDOS.md` (los escribe el
   juego) ni reescribas `chat.md`.
5. **No pidas requisitos por adelantado** ni intentes reabrir la partida para
   re-sortear: no existe, y preguntarlo no suma.
6. **Nada de código ajeno sin leer.** El armazón es "código de confianza cero": un
   test en verde solo prueba esa entrada. Antes de apoyarte en `src/util.lua` o en
   el motor, lee la función (ver la tabla de trampas en [repo-map](references/repo-map.md)).
7. **No rellenes un hueco en silencio.** O se pregunta, o se asume y se escribe en
   `SUPUESTOS.md` en el mismo momento.
8. **No instales dependencias, no uses MCP ni leas fuera del repo** sin permiso.

## Fases

### 0 · Preparación (sin reloj)

- Lee [repo-map](references/repo-map.md) y haz el [preflight](references/delivery.md#preflight-windows).
- Corre las pruebas: `& 'C:\Program Files\LOVE\lovec.exe' . --test` (`lovec.exe` es
  la versión con consola; con `love.exe` no se ve la salida, y `love` no está en el PATH).
- Revisa `.tm-run`: si existe, `love .` **reanuda** una partida ya abierta en vez de abrir otra.
- Practica el bucle de abajo con `demo/requisitos-demo.md`. No cuenta.

#### Go / no-go final (antes de que la persona abra la partida)

Responde con esta tabla y espera el "go" de la persona. Es lo último que hace el agente antes del reto.

| Comprobación | Cómo | Esperado |
|---|---|---|
| Margen de tiempo | Hora actual (Lima, UTC-5) frente al cierre del correo (**lun 21-dic 23:59**) | Abrir con ≥ **50 min** de margen: sellar plan (sin reloj) + 30 + 10 de prórroga + entrega. Con menos, avisar y decidir si se arranca |
| Suite | `lovec.exe . --test` | 0 fallos |
| Árbol de trabajo | `git status --short` | Limpio, salvo cambios ajenos que la persona reconozca |
| `.tm-run` | `Test-Path .tm-run` | `False` (partida nueva y plan sellado). Si es `True`, se reanuda otra: preguntar |
| Remoto | `git remote -v` | Solo `origin` = repo propio (`josen11/tm-reto-jota`), nunca `Tailor-Mind/…` |
| Red y `curl` | `curl.exe --version` | Responde |
| Clave y correo | Los tiene la persona (correo del reto). **No se escriben en el repo ni en el chat**; correo sin `+` | OK |
| Sesión | Esta misma conversación se exporta a `chat.md` al terminar; si es una sesión nueva, así se indica | OK |

Comando que ejecuta **la persona** (el agente no lo lanza). Se abre primero el plan, sin reloj; el reloj arranca al sellar:

```powershell
& 'C:\Program Files\LOVE\love.exe' . --run TU@CORREO --clave TU_CLAVE
```

Si algo falla con el servidor o la clave: `billy@tailormind.io` la reenvía. Si el panel se cae durante la prueba,
el reloj sigue en el servidor: usa la sección "Servidor sin bash" de [delivery](references/delivery.md#servidor-sin-bash)
(`estado` y `decidir`, con el `run` de la primera línea de `.tm-run`).

### 1 · Plan (no gasta tiempo; el reloj arranca al sellar)

La pantalla del plan pide 6 filas y una línea libre (≤160 caracteres). Es **de la
persona**, no tuya: ofrece el [borrador](references/triage.md#borrador-del-plan) y
deja que lo cambie. Lo que se mide después es la distancia entre plan y realidad.

### 2 · Bucle por requisito (≈4 min cada uno; llegan en 0,4,…,28)

Para cada R-xx, en este orden y sin saltarte el paso 2:

1. **Entender** — en una línea: qué pide, qué tocarías, qué **no** está definido.
2. **Decidir** (tabla en [triage](references/triage.md#decision)): `ENTRA` ·
   `ENTRA CON SUPUESTO` · `PREGUNTAR` · `FUERA`. Si contradice a otro requisito o
   cambia una regla ya implementada, **pregunta** antes de elegir un bando.
3. **Prueba primero** cuando la regla es lógica (va en `src/mundo.lua` o en un módulo
   puro nuevo). Añade el caso a un spec existente; si creas un spec nuevo, regístralo
   en `tests/correr.lua` (la lista es fija, no autodescubre).
4. **Implementar** en capas: regla en Lua puro → dibujo en `src/pintar.lua` →
   entrada en `main.lua`. Ninguna llamada `love.*` en el mundo.
5. **Cerrar** — `--test` en verde, la persona lo prueba a mano y se anota en
   `SUPUESTOS.md`. **El agente no hace `git commit`**: deja los cambios en el árbol
   de trabajo y entrega el mensaje listo para copiar ([protocolo](references/triage.md#protocolo-de-commit)).
   La persona revisa el diff y commitea. Si el requisito queda fuera, también se
   escribe (con el motivo) y se entrega el mensaje de commit de esa nota.

Si un cambio rompe el juego, revierte ese commit antes de seguir: tres cosas
terminadas valen más que siete a medias, y más que seis más una que rompió el juego.

### 3 · Minutos 24–30

- El requisito del minuto 28 llega cuando ya no da tiempo: decide rápido si cabe un
  recorte honesto o si va directo a `FUERA` con motivo.
- Congela funcionalidad. Comprueba que `love .` arranca en limpio y `--test` pasa.
- Decisión del minuto 30 (parar / diez minutos más): una línea que **encaje con lo que
  hay en el disco** ([triage](references/triage.md#minuto-30)). `E` entrega antes y no se puede cancelar.

### 4 · Entrega

Sigue [delivery](references/delivery.md): `chat.md` crudo, los ficheros que escribe el
juego (ya no están en `.gitignore`; se commitean), `SUPUESTOS.md` completo, repo público y
`love .` probado en limpio.

## Modo de trabajo agentic (con puertas de revisión)

Los requisitos se leen **del disco**: el juego los escribe en `REQUISITOS-RECIBIDOS.md`
según llegan (minutos 0, 4, 8…). Al empezar cada ciclo, lee ese fichero y evalúa
los ids nuevos con el formato de [triage](references/triage.md#formato-de-respuesta-cuando-llega-un-requisito),
sin esperar a que la persona los pegue. No llames al servidor para eso.

| Sigo solo (autonomía) | Me detengo y pregunto (puerta de arquitectura) |
|---|---|
| `ENTRA` / `ENTRA CON SUPUESTO` reversible dentro de `mundo`/`pintar` | Un módulo o fichero nuevo, o una máquina de estados |
| Pruebas, HUD, constantes, nombres, teclas libres | Cambiar una regla ya entregada, o dos requisitos que se contradicen |
| Anotar el supuesto en `SUPUESTOS.md` y **dejar listo** el mensaje de commit `R-xx:` (sin ejecutarlo) | Tocar `main.lua` más allá de mapear una tecla, o el estado que F5 pierde |
| Marcar `FUERA` con motivo cuando es evidente (red, multijugador, dependencias) | Dependencias, MCP, ficheros fuera del repo, o recortar el flujo principal |

Una puerta se plantea en 3 líneas: opciones, recomendación y coste en minutos. La
persona responde con una palabra y se sigue. Si no responde en ~1 min, se aplica la
recomendación **y se anota como supuesto**.

## Referencias

- [repo-map](references/repo-map.md) — arquitectura, contrato de capas, teclas ocupadas, trampas conocidas.
- [triage](references/triage.md) — decidir, plan borrador, formato de SUPUESTOS, patrones permitidos, minuto 30.
- [delivery](references/delivery.md) — preflight Windows, API del servidor sin bash, entrega y transcripción.
- Contexto del candidato: `application-jota/Specification.md` es la **especificación de postulación**
  (un juego de trivia), no los requisitos del reto. Úsala solo como preferencias de
  diseño y autonomía, nunca como alcance. Hallazgos: `application-jota/Hallazgos-Reto.md`.
