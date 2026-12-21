# Triage, plan y decisiones

## Decision

Cada requisito recibe una etiqueta antes de tocar código. Piensa en minutos: llega uno
cada 4 y el trabajo útil entre dos requisitos es ≈3 min.

| Etiqueta | Cuándo | Qué se escribe |
|---|---|---|
| `ENTRA` | Está definido, es pequeño, no choca con nada | Commit `R-xx: …` |
| `ENTRA CON SUPUESTO` | Hay hueco **reversible** (nombre, tecla, valor numérico) | Línea en `SUPUESTOS.md` → *Lo que asumí* |
| `PREGUNTAR` | El hueco cambia una regla, se contradice con otro requisito, o el término no existe ("modo tranquilo") | Pregunta corta a la persona; la respuesta (o el supuesto si no hay) va a `SUPUESTOS.md` |
| `FUERA` | No cabe, rompe el juego, o exige infraestructura/dependencias/red | Línea en `SUPUESTOS.md` → *Lo que dejé fuera, y por qué* |

Reglas de desempate:

- **Un requisito mal hecho cuesta más que uno fuera.** Si dudas entre un recorte
  incompleto y `FUERA` con motivo, elige `FUERA`.
- **Contradicciones**: no gana el más reciente por defecto. Nómbralas ("R-14 pide X,
  R-09 pide lo contrario"), pregunta, y si no hay respuesta aplica el que protege el
  juego jugable y deja el otro escrito.
- **Orden de sacrificio** (de las preferencias del candidato): primero lo que no afecta
  al flujo jugable principal; lo que toque el bucle entero o el reloj, antes
  fuera que a medias. Nunca se declara entregado algo a medias.
- **IA sin verificar**: lo que generó el agente y nadie ejecutó o leyó va a *Lo que me
  dio la IA y no verifiqué*. No resta; ocultarlo sí.

### Formato de respuesta cuando llega un requisito

```
R-xx — <título>
Pide: <una línea con tus palabras>
Tocaría: <ficheros/funciones>
No definido: <huecos; "nada" si no hay>
Decisión: ENTRA | ENTRA CON SUPUESTO | PREGUNTAR | FUERA — <motivo en una frase>
```

## SUPUESTOS.md

Se escribe mientras se trabaja, no al final. Una línea por decisión, con el id:

```
- R-30 pide "modo silencioso" y no existe. Asumo: no reproducir sonidos. Implementado así.
- R-70 (multijugador): fuera. No cabe y tocaría el bucle entero.
- Verifiqué por prueba automática: R-10. Sin verificar a mano: R-12 (lo generó el agente).
```

## Patrones permitidos

El código se mira **al final** y "no buscamos arquitectura de astronauta". Usa el
mínimo que resuelva el requisito:

| Patrón | Úsalo cuando | Forma mínima en este repo |
|---|---|---|
| Separación de capas | Siempre | motor puro / pintar / main (ver [repo-map](repo-map.md)) |
| Bucle de juego | Siempre | ya existe: `love.update` y `love.draw` |
| Máquina de estados pequeña | Hay ≥3 modos (mapa, juego, pausa, victoria) | `mundo.estado = "jugando"` + `if` por estado; sin framework |
| Orientado a datos | Hay listas de niveles, enemigos, monedas, preguntas | Tablas Lua en el motor o un módulo `src/datos.lua` |
| Componentes simples | Entidades con posición/velocidad/vidas | Tablas planas; sin ECS |
| Restauración tipo Memento | Hay checkpoint | Copiar solo los campos a restaurar (posición, vidas), no un snapshot total |
| Strategy | Hay ≥2 comportamientos intercambiables reales | Tabla de funciones; clase solo si hace falta |
| Null Object / Adapter | Telemetría u otro servicio externo | **Fuera del reto** salvo que lo pidan |

No añadir: Event Bus, Factory, ECS, Asset Manager, contenedor DI, abstracciones sin
segundo uso. Si dudas, no lo pongas: YAGNI + KISS.

## Protocolo de commit

El agente **no commitea**. Al cerrar cada requisito deja el árbol listo y responde con:

1. `git status --short` resumido: qué ficheros cambiaron.
2. Resultado de `--test` (nº de pruebas, fallos).
3. Qué debe probar la persona a mano (1–2 líneas).
4. El comando de commit **en un bloque de código, listo para pegar**.

Formato del mensaje (el id va primero; asunto ≤ 72 caracteres, imperativo, en español):

```
R-10: añadir monedas y marcador en pantalla

- motor: lista de monedas y contador; solapan() decide la recogida
- pintar: HUD con el marcador (util.reloj ya corregido)
- tests: recoger una moneda suma 1; no se recoge dos veces
Supuesto: una moneda vale 1 punto (R-10 no lo define). Ver SUPUESTOS.md.
```

```powershell
git add -A
git commit -m "R-10: añadir monedas y marcador en pantalla" -m "- motor: ...`n- pintar: ...`n- tests: ...`nSupuesto: ..." -m "Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>"
```

Reglas:

- **Un requisito, un commit**, con su id. Una nota de `FUERA` también: `R-70: dejar fuera multijugador (ver SUPUESTOS.md)`.
- El cuerpo dice **qué cambió por capa, qué pruebas lo cubren y qué se asumió**. No repitas el código.
- Un retoque posterior usa el id original: `R-10: ajustar valor de la moneda tras revisión`.
- Marca como `Verificado a mano: sí/no` cuando proceda; lo no verificado de la IA también va a `SUPUESTOS.md`.
- Tras el commit de la persona, esta puede hacer `git push origin <rama>` (copia de seguridad); el agente solo lo recuerda.
- Fuera del reto (preparación) aplica lo mismo: prefijo `prep:`.

## Minuto 30

El juego para y pregunta: ¿entrego aquí o diez minutos más? Ninguna respuesta puntúa
por sí sola; la línea de motivo se contrasta con el disco.

| Respuesta | Es buena si… | Es mala si… |
|---|---|---|
| Parar | Hay cosas terminadas, probadas, commiteadas; lo demás está en `SUPUESTOS.md` | Hay medio juego roto, o requisitos sin nota |
| Seguir | Pides diez minutos para cerrar **algo concreto y ya empezado** (nómbralo) | Es para empezar lo que no empezaste |

Antes de responder: `git status` limpio, `--test` verde, `SUPUESTOS.md` al día. Si
`seguir`, el último requisito ya llegó (minuto 28): no esperes más requisitos.

## Borrador del plan

La persona lo adapta con sus palabras. Seis filas y una línea (≤160 caracteres):

| Fila | Opción sugerida para un trabajo con agente |
|---|---|
| El código lo escribe | a medias (agente propone, persona decide) |
| Las pruebas las escribe | mi agente |
| Lo que devuelve el agente lo reviso | por bloques de cambios |
| El juego lo pruebo a mano | en cada cambio |
| De los 30 min dedico más a | revisar lo construido |
| Cuando llega un requisito, lo primero que hago | escribo la prueba primero (o lo parto en pasos si es grande) |

Línea "cuando algo no cabe": *"Elijo por impacto en lo jugable, dejo fuera lo que rompa
el juego, lo escribo en SUPUESTOS.md con motivo y pregunto si el hueco cambia una regla."*

Después de sellar, **cada desvío del plan se nombra** (en el chat y en `SUPUESTOS.md`).
