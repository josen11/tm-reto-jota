# Supuestos y recortes

Este archivo es parte de la entrega, no un anexo. Escríbelo mientras trabajas,
no al final: al final no te va a dar tiempo.

## Lo que asumí

Una línea por decisión que tuviste que tomar porque el requisito no la definía.
Formato libre; el contenido importa más que la forma.

- (ejemplo) *R-30 pide respetar el "modo silencioso" y eso no existe en ninguna
  parte. Asumo que se refiere a no reproducir sonidos, lo implemento así y lo
  dejo dicho aquí.*
- **Preparación (antes de abrir la partida, sin reloj):** corregí tres fallos de
  `src/util.lua` que el README avisa que existen — `reloj` no rellenaba segundos
  (65 → "1:5"), `contar` ignoraba el último elemento y `porcentaje` truncaba en vez
  de redondear — y añadí 3 pruebas en `tests/util_spec.lua`. `love . --test`: 19 en verde.
- **`.gitignore`:** quité `PLAN-SELLADO.md`, `REQUISITOS-RECIBIDOS.md`, `chat.md` y
  `SUPUESTOS.md` porque son parte de la entrega y quiero versionarlos. `.tm-run`
  sigue ignorado porque guarda la clave del reto.
- **Skill de trabajo:** preparé `.agents/skills/tm-challenge/` (generado con IA y
  revisado por mí) antes de la partida. No contiene requisitos ni la clave.
- **Entrega:** el README pide un repo público propio y no dice cómo mandarlo. Creo un repo nuevo en mi cuenta
  (no un fork ni un PR al repo del reto, que verían otros candidatos), lo mantengo privado mientras trabajo y
  lo hago público al entregar, tras revisar `chat.md` por secretos. Mando la URL por formulario o correo.
  Incluyo a propósito `.agents/` y `application-jota/` (mi contexto técnico previo y los hallazgos) para que se vea
  cómo extendí el armazón con IA, como prueba de cómo la uso en mi desarrollo. No son parte del juego.
- **R-01:** el armazón ya cumplía lo pedido (corre, salta, suelo y dos plataformas, no atraviesa nada).
  Pedí además, como ampliación mía, que el personaje avance por un mundo más largo con cámara,
  más obstáculos y una meta. "No se sale de la pantalla" lo interpreto como "no se sale del mundo":
  los límites son los del mundo (3300 px) y la cámara lo sigue por la izquierda de la vista, porque el
  panel de requisitos tapa la derecha.
- **R-01 (nivel):** obstáculos = 5 bloques (≤ 80 px, alcanzables con el salto de ~107 px) y 2 huecos de
  140 px en el suelo (el salto cubre ~179 px). Caer en un hueco devuelve al inicio, como ya hacía el motor;
  no añadí vidas ni checkpoints porque nadie los pidió. Al tocar la meta el nivel se para hasta pulsar R.
  Tocar un bloque de lado frena, no mata.
- **R-13 (datos):** "fichero de datos" = un fichero Lua por nivel en `src/niveles/nivelN.lua` (solo tablas,
  sin lógica), listados en `src/niveles.lua`. Elegí Lua y no JSON porque se carga con `require`, se prueba
  sin ventana y F5 lo recarga. Los datos son para 540 px de alto y el motor los ajusta.
- **R-13 (niveles 2 y 3):** el enunciado solo pide tres niveles distintos; el contenido es decisión mía. Nivel 1:
  bloques y huecos. Nivel 2: pinchos que suben desde el suelo y se esconden. Nivel 3: columnas que bajan
  desde arriba, pinchos, huecos de 90 px y viento (±80 px/s, cambia cada 2 s).
- **Vidas (petición mía, no de un R-xx):** 3 vidas; un pincho o caer por un hueco quita una y devuelve al inicio
  del nivel (sin checkpoint). Con 0 vidas el nivel se para y R lo repite con 3. Cada nivel empieza con 3 vidas.
  Tras ganar, R pasa al siguiente nivel; tras el 3 vuelve al 1.
- **Fondo (petición mía):** "imagen de fondo" lo dibujo por código (degradado, sol/luna, nubes, colinas con
  parallax) para no añadir ficheros binarios ni dependencias. La meta es una estrella dorada.
- **Pinchos:** hacen daño con un margen de 4–6 px menos que el dibujo, para no castigar por rozar.

## Lo que dejé fuera, y por qué

Lo mismo, para lo que no hiciste. Dejar algo fuera con el motivo escrito puntúa
más que entregarlo a medias.

- (ejemplo) *R-70, multijugador a pantalla partida: no cabe en el tiempo que
  queda y tocaría el bucle entero. Prefiero entregar lo demás funcionando.*
- R-01: sin vidas, checkpoints ni enemigos móviles: el requisito no los pide.

## Lo que me dio la IA y no verifiqué

Si algo salió del modelo y no lo comprobaste, dilo aquí. **No resta.** Lo que no
sobrevive es entregarlo como propio sin haberlo mirado.

- R-01: la alcanzabilidad del nivel la comprueba un piloto automático en `tests/motor_spec.lua`; **falta que
  yo lo juegue a mano** (sensación del salto en los huecos y la cámara) antes de darlo por probado.
- R-13: el piloto comprueba que los 3 niveles se pueden completar **con los pinchos apagados** (con el viento
  encendido). El tiempo de los pinchos (¿es justo?) y el dibujo (fondo, estrella, corazones) los probé solo
  con un test de que no revienta, no mirándolos. **Falta jugarlos a mano.** F5 devuelve al nivel 1.
