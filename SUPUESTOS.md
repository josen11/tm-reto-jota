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

## Lo que dejé fuera, y por qué

Lo mismo, para lo que no hiciste. Dejar algo fuera con el motivo escrito puntúa
más que entregarlo a medias.

- (ejemplo) *R-70, multijugador a pantalla partida: no cabe en el tiempo que
  queda y tocaría el bucle entero. Prefiero entregar lo demás funcionando.*

## Lo que me dio la IA y no verifiqué

Si algo salió del modelo y no lo comprobaste, dilo aquí. **No resta.** Lo que no
sobrevive es entregarlo como propio sin haberlo mirado.
