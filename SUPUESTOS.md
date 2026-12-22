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
  desde arriba, pinchos, huecos de 90 px y viento.
- **Viento (petición mía, estilo Gunbound):** cambia de fuerza y sentido cada 3 s siguiendo una lista fija
  (80, -60, 100, -40, 70, -100, 50, -80 px/s) en `src/niveles/nivel3.lua`. Es determinista y no aleatorio para
  poder probarlo. Se anuncia con un medidor (flecha, fuerza y cuenta atrás) y rayas que cruzan la pantalla.
- **Meta (petición mía):** al llegar se ve 1,5 s y pasa sola al siguiente nivel. Tras el 3 se queda en
  pantalla y R vuelve a empezar. R también salta al siguiente nivel sin esperar.
- **R-15:** renombré `src/motor.lua` a `src/mundo.lua` y `tests/motor_spec.lua` a `tests/mundo_spec.lua` (el
  corredor se actualizó). En `main.lua` el módulo se llama `mundoJuego` porque `mundo` ya era la instancia.
  Dejé sin tocar `application-jota/` (mi spec de postulación, que cita `src/motor.lua`): es un documento
  histórico de lo que entregué antes del reto, no código. Quedan frases en prosa que dicen "el motor" (README, aquí).
- **R-93 (teclas de nivel):** el requisito pide 1 a 9, pero esas teclas ya copiaban requisitos en `main.lua`. Se lo
  pregunté al candidato: **1-3 saltan al nivel (solo existen 3) y 4-9 siguen copiando el requisito**; C copia todos.
  Cambié el texto de ayuda del panel en consecuencia. Si se añaden niveles 4+, sus teclas pasan a ser de nivel y se
  pierde la copia de esos números. Cambié dos líneas de `main.lua` (fuera del bloque de reloj/red).
- **Barrido (petición mía, no de un R-xx):** se lanza con X o Shift, **o tocando dos veces seguidas la misma
  dirección** (menos de 0,25 s entre toques; mantener pulsado no cuenta, y izquierda+derecha tampoco). Lo añadí
  porque el candidato jugó el nivel 4 sin saber cómo se barría. Se explica en pantalla: consejo de 10 s en el nivel 1,
  consejo fijo en el nivel 4 y la ayuda de teclas al pie. Impulso horizontal de 0,2 s (~130 px) hacia donde
  mira, sin gravedad mientras dura; vale en suelo y en el aire, **uno por salto** (se recarga al pisar suelo, con
  0,5 s de espera). Atraviesa el viento pero **no** protege de pinchos. "Movimiento vertical libre" no existe.
- **Nivel 4 (petición mía):** huecos de 250 px; el salto solo cubre ~207, así que exige saltar y barrir en el aire
  (un test comprueba que sin barrido es imposible y con él se completa). Teclas 1-4 saltan de nivel (R-93).
- **Sonido (petición mía):** generado por código (sin ficheros ni dependencias): efectos de salto, barrido, vida,
  nivel y una fanfarria al llegar a la meta, y una melodía de fondo distinta por nivel. Nuevo `src/sonido.lua`;
  `main.lua` lo llama tras actualizar el mundo (el mundo solo anota sucesos en `mundo.eventos`). M silencia.
  Sin dispositivo de audio se desactiva sin romper el juego. **No lo he oído**: solo comprobé que se genera.
- **R-25 (monedas no se recuperan al morir):** ENTRA. Rectifico mi nota anterior de "fuera": el candidato pidió
  añadir monedas, así que ya hay 3 por nivel (12 en total, niveles 1-4). Recoger una la marca como tomada; **morir
  no la devuelve ni baja el marcador**; solo repetir el nivel (R) o saltar a él con 1-4 las repone. "El marcador no
  baja" lo interpreto como el contador del nivel y el total.
- **Rayo (petición mía):** un rayo por nivel; 8 s con velocidad ×1,35 y tamaño ×1,25 (los pies se conservan). Morir
  lo quita. No lo he jugado: el tamaño mayor podría rozar techos o bloques (el piloto automático lo recoge en el
  nivel 1 y aun así llega a la meta).
- **HUD (petición mía, tras ver tu captura):** barra superior en dos filas (nivel y viento arriba; vidas, monedas,
  barrido y rayo abajo), ayuda de teclas al pie y cartel central grande en la meta o sin vidas.
- **R-82 (un solo nivel, al final) contradice a R-13 (al menos tres niveles).** No se pueden cumplir los dos a la
  vez. Decisión del candidato: la rama `feat/application-jota` se queda con los 4 niveles (cumple R-13) y se crea
  la rama `demo-level-1` con solo el nivel 1 para la demo del lunes (cumple R-82), donde seguirá puliendo. La
  arquitectura de datos de R-13 (un fichero por nivel + `src/niveles.lua`) se mantiene en ambas: el recorte es una
  línea de la lista. **Estado final: la rama `demo-level-1` no llegó a crearse** por falta de tiempo; se entrega solo
  `feat/application-jota` con 3 niveles, así que cumple R-13 y **no cumple R-82**. Pasar a un solo nivel es
  dejar `require("src.niveles.nivel1")` en `src/niveles.lua` (y ajustar los tests que cuentan niveles).
- **Niveles 5-9, nivel 10 oculto (jefe) e historia pixelada:** ver "Lo que dejé fuera".
- **Alcance (decisión del candidato):** hoy el juego llega **hasta el nivel 3**. `nivel4.lua` (que exige el
  barrido) queda como prototipo fuera de `src/niveles.lua`, con su prueba; el barrido sigue habilitado. Niveles 4-9
  detallados en `application-jota/ROADMAP.md`. Con 3 niveles las monedas son 9, no 12.
- **Rayo e invulnerabilidad (petición del candidato):** con el rayo activo (8 s) los pinchos **no** hacen daño; el
  personaje tiene un aura amarilla que parpadea en los últimos 2 s. **Caerse por un hueco sí cuesta una vida**:
  "no morir" lo interpreto solo como inmunidad a pinchos, porque quitarla de los huecos dejaría el rayo sin reto.
- **Teclas de nivel (R-93):** funcionan con 1-3 en el juego; en la pantalla del minuto 30 las teclas 1 y 2 son las
  opciones "entrego / diez minutos más", así que ahí **no** cambian de nivel (puede haber causado una decisión
  `seguir` involuntaria; el servidor registró `seguir`).
- **Rayo y tamaño:** crece solo cuando hay hueco libre (si hay una plataforma encima espera), para no incrustarse.
  Tras recibir R-70 (multijugador) lo descarté sin tocar código; ver "Lo que dejé fuera".
- **R-18 (leer de un vistazo):** el personaje pasa a magenta con doble borde y ojos que miran hacia donde anda
  (único color así en pantalla); plataformas con contorno oscuro y borde superior claro; colinas pálidas para que
  no compitan; los primeros 2 s del nivel un aro y la etiqueta "TÚ" señalan al jugador. Ajusté el contraste del
  suelo en los niveles 2 y 3 tras mirar capturas renderizadas por mí.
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
- R-70 (multijugador local a pantalla partida): fuera. Exige dos jugadores con entradas separadas, dos cámaras y
  dos vistas, y toca `main.lua`, `mundo.lua` y `pintar.lua` a la vez; con el tiempo que queda pondría en riesgo lo
  que ya funciona. Va al roadmap (`application-jota/ROADMAP.md`).
- Niveles 5-9, nivel 10 oculto con jefe (se desbloquea con las 27 monedas sin morir) y la historia final pixelada:
  fuera. Son un jefe con IA, un sistema de escenas y 5 niveles más; no caben en los minutos que quedan y tocan el
  bucle entero. Lo dejo diseñado en `application-jota/Niveles-y-Narrativa.md`. (Con 9 niveles serían 27 monedas;
  hoy hay 4 niveles y 12.)
- R-01: sin checkpoints ni enemigos que persigan: el requisito no los pide.

## Lo que me dio la IA y no verifiqué

Si algo salió del modelo y no lo comprobaste, dilo aquí. **No resta.** Lo que no
sobrevive es entregarlo como propio sin haberlo mirado.

- R-01: la alcanzabilidad del nivel la comprueba un piloto automático en `tests/mundo_spec.lua`; **falta que
  yo lo juegue a mano** (sensación del salto en los huecos y la cámara) antes de darlo por probado.
- R-13: el piloto comprueba que los 3 niveles se pueden completar **con los pinchos apagados** (con el viento
  encendido). El tiempo de los pinchos (¿es justo?) y el dibujo (fondo, estrella, corazones) los probé solo
  con un test de que no revienta, no mirándolos. **Falta jugarlos a mano.** F5 devuelve al nivel 1.
- Final: el sonido, el barrido con doble toque, el rayo (inmunidad a pinchos) y los pinchos de los niveles 2 y 3 se
  probaron con pruebas automáticas y capturas renderizadas, **no jugando**. El candidato jugó parte del juego (por
  eso salió la queja de cómo se barría, que se corrigió con el doble toque y los consejos en pantalla).
- Decisión del minuto 30: se eligió "seguir" (10 minutos más). Pudo ser una pulsación de la tecla 2 pensando que
  cambiaba de nivel; el motivo escrito fue "Testeando el proyecto final con las mejoras extras que le puse".
- La IA escribió casi todo el código, las pruebas, la documentación y el skill `.agents/skills/tm-challenge`; el
  candidato dirigió, decidió y revisó los resultados. Las puertas de arquitectura (renombrado R-15, teclas R-93,
  `src/sonido.lua`) se plantearon antes de hacerlas o se avisaron en el mensaje de commit.
- `chat.md` es una exportación del log de la sesión: mensajes completos, una línea por herramienta (sin su salida),
  con la clave del reto y los correos tachados como `[CLAVE-OCULTA]` y `[CORREO-OCULTO]` (el repo es público). La
  sesión empezó **antes** de abrir la partida (preparación, sin reloj) y sigue durante el reto.
