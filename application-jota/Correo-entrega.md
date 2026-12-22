Para: billy@tailormind.io
Asunto: Entrega del reto técnico — Jose Aguirre — https://github.com/josen11/tm-reto-jota

Hola Billy,

Entrego el reto. El repo es público: https://github.com/josen11/tm-reto-jota (rama `feat/application-jota`, que es la rama por defecto). Arranca con `love .` y las pruebas con `love . --test` (43 en verde). Lo probé en un clon limpio del repo.

## Qué hice con los requisitos que me tocaron
| Req. | Qué entregué |
|---|---|
| R-01 | Personaje que corre y salta, con suelo, plataformas y colisiones; sin salirse del mundo |
| R-13 | Los niveles salen de ficheros de datos (`src/niveles/nivelN.lua`, listados en `src/niveles.lua`); hay 3 niveles distintos |
| R-15 | `src/motor.lua` pasó a `src/mundo.lua`, sin referencias rotas y con las pruebas en verde |
| R-18 | El nivel se lee de un vistazo: personaje magenta con doble borde, plataformas con contorno, aro "TÚ" al empezar |
| R-93 | Teclas 1-3 saltan de nivel (el resto de 1-9 sigue copiando requisitos; lo pregunté antes de decidir) |
| R-25 | Las monedas recogidas no se pierden al morir y el marcador no baja |
| R-70 | Fuera: multijugador local; toca `main`, `mundo` y `pintar` a la vez. Queda en el roadmap |
| R-82 | **No cumplido.** Contradice a R-13 (tres niveles); entrego tres niveles y lo explico en `SUPUESTOS.md` |

## Lo que añadí más allá de los requisitos
Lo hice porque, para mí, un plataformas corto tiene que dar ganas de reintentar. Estas cosas lo hicieron más llamativo, más difícil y más agradable de seguir jugando:

- **Tres niveles con identidad propia**, cada uno con una idea nueva: 1 La pradera (bloques y huecos), 2 Pinchos del atardecer (pinchos que suben y bajan) y 3 Tormenta de noche (columnas que caen, huecos y viento).
- **Fondo ilustrado por código**: cielo en degradado, sol o luna, estrellas, nubes y colinas con parallax. Cada nivel tiene su paleta (día, atardecer y noche).
- **Viento estilo Gunbound** en el nivel 3: cambia de fuerza y de sentido cada 3 s, con medidor, cuenta atrás y rayas que cruzan la pantalla. Es lo que más sube la dificultad.
- **Sonido generado por código** (sin ficheros ni dependencias): una melodía distinta por nivel, efectos de salto, barrido, moneda, rayo y vida, y una fanfarria al llegar a la meta. La tecla M silencia.
- **3 vidas con corazones**, y la meta es una estrella dorada que lleva sola al siguiente nivel.
- **Monedas (3 por nivel) y un rayo**: el rayo da velocidad, tamaño y 8 s sin daño de pinchos.
- **Barrido**: un impulso que se lanza con doble toque hacia delante (o X / Shift), explicado en pantalla. Hay un nivel 4 prototipado (`src/niveles/nivel4.lua`) que lo exige, fuera de la lista del juego.
- **HUD claro**: vidas, monedas, barrido, rayo, viento y ayuda de teclas, con un cartel central al ganar o quedarse sin vidas.

## Qué contiene cada fichero
- `main.lua`, `conf.lua`: arranque, teclado y bucle (del armazón, con cambios mínimos para teclas y sonido).
- `src/mundo.lua`: reglas y física en Lua puro. `src/pintar.lua`: dibujo y HUD. `src/sonido.lua`: audio. `src/niveles/`: datos de los niveles.
- `tests/`: 43 pruebas, con un piloto automático (`tests/piloto.lua`) que comprueba que cada nivel se puede completar.
- `SUPUESTOS.md`: cada supuesto, lo que dejé fuera y por qué, y lo que me dio la IA y no verifiqué.
- `chat.md`: la conversación completa con el agente (exportada del log de la sesión). Tacharé la clave del reto y los correos con `[CLAVE-OCULTA]` y `[CORREO-OCULTO]`, porque el repo es público.
- `PLAN-SELLADO.md` y `REQUISITOS-RECIBIDOS.md`: tal como los escribió el juego.
- Extras míos, no parte del juego: `.agents/skills/tm-challenge/` (el skill con el que me preparé, antes de abrir la partida) y `application-jota/` (mi especificación de postulación, los hallazgos, el diseño de niveles y narrativa, y el roadmap).

## Lo que no verifiqué
El sonido, los tiempos de los pinchos, el rayo y el barrido los probé con pruebas automáticas y capturas renderizadas, no jugando. Está dicho en `SUPUESTOS.md`.

## Fuera de lo entregado
R-70 (multijugador), niveles 4-9, un nivel 10 con jefe y una historia final. Están en `application-jota/ROADMAP.md`.

## Feedback sobre el reto (como pedía el README)
- El README dice "diez pruebas" y "cinco decisiones"; el repo trae 16 pruebas y el plan tiene 6 filas.
- El `.gitignore` ocultaba los ficheros que hay que entregar (`PLAN-SELLADO.md`, `chat.md`…); los quité del ignore.
- No queda claro por qué canal se entrega ni si el límite del 21 de diciembre es para abrir o para entregar la partida.
- R-13 y R-82 se contradicen.
- Corregí tres fallos de `util.lua` antes de abrir la partida, con pruebas.

Gracias por el reto.
Jose Aguirre
