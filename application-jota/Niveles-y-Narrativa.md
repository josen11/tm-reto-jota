# Niveles y narrativa — estado actual y cómo potenciarlo

> Documento de diseño del candidato (con apoyo de IA). Distingue **lo que ya existe** en el juego de **lo que es propuesta**. Nada de la sección "Propuestas" está implementado.

## 1. Qué hay hoy

Un plataformas 2D en Lua/LÖVE para escritorio. Un personaje magenta recorre niveles laterales con cámara, salta, **barre** (X o Shift) y recoge monedas y rayos. Tiene 3 vidas por nivel. Cada nivel lee sus datos de `src/niveles/nivelN.lua`.

| Nivel | Nombre | Ambiente | Mecánica nueva | Reto principal |
|---|---|---|---|---|
| 1 | La pradera | Día, cielo azul | Salto y bloques | Aprender: bloques de hasta 80 px y 2 huecos de 140 px |
| 2 | Pinchos del atardecer | Atardecer naranja | Pinchos que suben del suelo y se esconden | Leer el ritmo de los pinchos |
| 3 | Tormenta de noche | Noche con estrellas | Columnas que bajan + viento cada 3 s | Adaptar el salto a la fuerza y al sentido del viento |
| 4 | El abismo | Cueva de cristal | **Barrido** | Huecos de 250 px: saltar y barrer en el aire |

Capas transversales: 3 monedas por nivel (no se pierden al morir), un rayo por nivel (más rápido y grande 8 s), música de fondo distinta por nivel, efectos y fanfarria en la meta, todo generado por código.

**Curva de dificultad.** Cada nivel añade una sola idea y la combina con las anteriores: 1 salto → 2 ritmo → 3 entorno (viento) → 4 movimiento nuevo. Es el patrón de los buenos platformers cortos: *introducir, combinar, subvertir*.

## 2. Qué dice cada requisito del reto (para no mezclar)

| Req. | Pide | Estado |
|---|---|---|
| R-01 | Corre, salta, no atraviesa | Hecho |
| R-13 | Niveles desde fichero de datos, al menos 3 | Hecho (4) |
| R-15 | Renombrar motor a mundo | Hecho |
| R-18 | Leer el nivel de un vistazo | Hecho (color del personaje, contornos, aro "TÚ") |
| R-93 | Teclas de nivel | Hecho (1-4; el resto de 1-9 copia requisitos) |
| R-25 | Monedas no se recuperan al morir | Hecho |
| R-82 | **Un solo nivel, al final** | Contradice a R-13. Rama `demo-level-1` |

## 3. Propuestas (no implementadas)

### 3.1 Niveles 5 a 9
Ideas que reutilizan lo que ya existe, una por nivel:

| Nivel | Tema | Idea | Por qué encaja |
|---|---|---|---|
| 5 | Hielo | Suelo resbaladizo (aceleración con inercia) | Cambia la sensación del salto sin código nuevo de enemigos |
| 6 | Fábrica | Plataformas móviles (mismo `mueve` que los pinchos) | Reutiliza el movimiento por datos |
| 7 | Cielo | Gravedad baja y vientos más fuertes | Combina el 3 con un parámetro de física |
| 8 | Cueva oscura | Foco de luz alrededor del personaje | Tensión visual barata (máscara) |
| 9 | La cumbre | Resumen: barrido + viento + pinchos + plataformas móviles | Examen final, sin mecánica nueva |

Cada nivel da 3 monedas: 27 en total.

### 3.2 Nivel 10 oculto
Se desbloquea con **las 27 monedas y cero muertes** (ya existen `hist` y `muertes` en el mundo: falta leerlas). Es un duelo contra un jefe:
- El jefe es un bloque grande con 3 patrones por datos (embestida, columnas, viento), no una IA.
- Se gana sobreviviendo un tiempo o golpeando con barrido tres veces.
- Riesgo: es el mayor trabajo de la lista; debería ir después de 5–9.

### 3.3 Narrativa (esbozo)
El personaje es un habitante de un pueblo que se fue a las pruebas para conseguir algo que lo salve. Cada mundo es una prueba y cada moneda, un recuerdo. Al ganar al jefe aparece una **escena en pixel art retro** (cuatro viñetas con texto tipo máquina de escribir y música de 8 bits): encuentra a su familia y vuelve al pueblo salvado, porque las pruebas eran para conseguirlo.

Estructura en tres actos para escribirla:
1. **Partida**: el pueblo está en peligro y él sale a las pruebas (pantalla de título + 1 viñeta).
2. **Pruebas**: una línea de texto por nivel al comenzar ("La pradera: aquí aprendí a saltar").
3. **Reencuentro**: la escena final, más larga si se cumplió el nivel 10.

Idea de continuidad con el diseño: la gente lo ve de un vistazo (R-18), así que la narrativa debe leerse **sin pausar el juego**: títulos de nivel, no diálogos largos.

## 4. Cómo implementarlo sin romper lo que hay
- **Niveles 5–9**: un fichero por nivel + una línea en `src/niveles.lua`. Plataformas móviles = ampliar `mueve` a las plataformas (una función).
- **Escenas**: un módulo `src/escenas.lua` con una tabla de viñetas (datos) y una pequeña máquina de estados `jugando / escena / fin`. Primera vez que el juego tiene más de un modo de pantalla, así que conviene decidirlo explícitamente.
- **Sonido**: ya hay `src/sonido.lua`; añadir pistas es añadir filas a la tabla `PISTAS`.
- **Pruebas**: cada nivel nuevo se valida con el piloto automático (`tests/piloto.lua`); el jefe, con una prueba de que sus patrones son deterministas.

## 5. Marketing y animación: hacia dónde seguir

Premisa del producto: partidas de 1–2 minutos para gente de 16–22 años, difusión por clips cortos, un nivel que se vea bien en 15 segundos.

**Clips de 15 segundos (lo que ya se puede grabar hoy)**
1. Nivel 4: salto → barrido en el aire con estela → aterrizaje en la moneda. Es el gesto más reconocible.
2. Nivel 3: el medidor de viento cambia y el personaje se desvía; ritmo claro y fácil de entender sin audio.
3. Fanfarria y estrella dorada al llegar a la meta.

**Animación que más suma por poco trabajo**
- Squash & stretch al saltar y aterrizar (escalar el rectángulo 10 %).
- Partículas al recoger monedas y al usar el barrido (cuadraditos que se apagan).
- Pantalla de título con el personaje caminando, y transición de nivel con un cortinilla de color.
- Sacudida breve de pantalla al perder una vida.

**Mensajes y retención**
- "Reintentar" debe costar un toque y menos de un segundo (ya lo hace R).
- Marcador de monedas y "0 muertes" como reto compartible ("lo pasé sin morir").
- Modo reto diario con un viento fijo para todos, para comparar clips.
- Etiquetas para vídeo: `#sinMorir`, `#barridoPerfecto`.

**Qué NO hacer todavía**: multijugador, backend, tienda. Rompen la promesa de "gratis en la web y en 30 segundos".

## 6. Riesgos y pendientes honestos
- **Navegador**: la premisa pide web, pero el armazón usa hilos y `curl`; la exportación (love.js) no está comprobada. No afirmar compatibilidad web.
- **Sonido**: generado por código y sin escuchar; puede sonar áspero.
- **Dificultad**: los pinchos y el rayo no se han jugado a mano; el piloto automático los prueba con los pinchos apagados.
- **Tamaño del rayo**: el personaje más grande podría rozar techos o bloques.
- **R-13 vs R-82**: los dos son del reto y se contradicen; la decisión quedó en `SUPUESTOS.md`.
