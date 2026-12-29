# ROADMAP

Lo que **no entró** en el reto y las propuestas originales, ordenadas por valor y riesgo. El juego se amplió después del reto; el alcance actual se indica abajo y los controles están en [README.md](../README.md). El detalle de la propuesta original está en [Niveles-y-Narrativa.md](./Niveles-y-Narrativa.md); los motivos de cada recorte del reto, en `SUPUESTOS.md`.

## Cómo se decide qué va primero
Un orden fijo, el mismo que se siguió durante el reto:
1. Lo que mejora lo que ya se juega (pulido y pruebas) antes que lo nuevo.
2. Una idea por entrega, con su prueba y su supuesto escrito.
3. Lo que toca el bucle principal o `main.lua` va a una puerta de arquitectura: se decide antes de escribirlo.

## Alcance de hoy
**Diez niveles normales y el nivel 11 secreto**, con 3 monedas por nivel (33 contando el secreto). El nivel 4 está publicado; los nuevos escenarios son dunas, bosque, hielo con viento, cristales y estrellas. Hay doble salto, un jefe original de tres pisotones en el nivel 10 y un portal elevado al secreto. La ruta normal termina en el 10. `love .` juega sin activar el reto.

El resto conserva el plan original como referencia histórica, no como estado actual. Las propuestas de inercia, plataformas móviles, gravedad baja y oscuridad no forman parte de esta ampliación.

## Propuesta original para los niveles 4 a 9
Una idea nueva por nivel, combinada con las anteriores. Todos son un fichero de datos más una línea en `src/niveles.lua`, y se validan con el piloto automático (`tests/piloto.lua`).

| Nivel | Tema | Qué se haría | Mecánica / código nuevo | Prueba |
|---|---|---|---|---|
| 4 | El abismo (cueva de cristal) | Huecos de 250 px que solo se cruzan saltando y barriendo en el aire. **Ya prototipado** | Ninguno: usa el barrido | Imposible sin barrido, posible con él (ya existe) |
| 5 | Hielo | Suelo resbaladizo: el personaje acelera y frena con inercia; pinchos lentos para compensar | `friccion` por nivel en los datos | Frenada en N pasos; el piloto completa |
| 6 | Fábrica | Plataformas móviles sobre huecos (suben, bajan, van de lado) y barrido para alcanzarlas | `mueve` también en plataformas; arrastrar al jugador | El jugador se mueve con la plataforma; el piloto completa |
| 7 | Cielo | Gravedad baja (saltos largos) y vientos fuertes; precisión en el aire | `gravedad` por nivel | Distancia de salto con la nueva gravedad |
| 8 | Cueva oscura | Solo se ve un círculo de luz alrededor del personaje; monedas que brillan | Máscara en `pintar` (sin lógica) | Captura renderizada |
| 9 | La cumbre | Examen final: barrido + viento + pinchos + plataformas móviles + rayo | Ninguno: combina lo anterior | Piloto completa con pinchos apagados |

Con los 9 niveles serían 27 monedas.

## Ahora (pulido, bajo riesgo)
| Tarea | Por qué | Cómo se prueba |
|---|---|---|
| Jugar a mano los 4 niveles y ajustar los pinchos | El piloto automático los prueba con los pinchos apagados | Partida real; anotar los ajustes |
| Escuchar el sonido y ajustar volúmenes | Se generó por código y no se ha oído | Escucha; botón M |
| Squash & stretch, partículas de moneda y de barrido, sacudida al perder vida | Mucho efecto por poco código | Captura renderizada, como con el HUD |
| Pantalla de título | Primera impresión de un clip de 15 s | Captura |

## Siguiente (medio)
| Tarea | Depende de | Notas |
|---|---|---|
| Niveles 5-9 (hielo, plataformas móviles, cielo, oscuridad, cumbre) y publicar el 4 | Ver tabla "Niveles 4 a 9" arriba | `mueve` para plataformas |
| Marcador de monedas y "0 muertes" por partida | `hist` y `muertes` (ya existen) | Base de lo que viene |
| Modo reto diario con viento fijo | Viento por lista (ya existe) | Clips comparables |

## Después (alto riesgo, decidir antes)
| Tarea | Riesgo | Puerta de arquitectura |
|---|---|---|
| Nivel 10 oculto con jefe (27 monedas y 0 muertes) | El trabajo más grande de la lista | Sí: introduce una máquina de estados `jugando / jefe / escena` |
| Escena final en pixel art | Sistema de escenas nuevo | Sí: módulo `src/escenas.lua` |
| **R-70 · multijugador local a pantalla partida** | Dos entradas, dos cámaras y dos vistas; toca `main`, `mundo` y `pintar` | Sí. Camino: `mundo` con una lista de jugadores (hoy hay uno), cámara por jugador, vista partida en `pintar` y mapa de teclas por jugador (J1 flechas, J2 WASD) |
| Exportación web (love.js) | El armazón usa hilos y `curl`; no está comprobada | Sí. No afirmar compatibilidad antes de ejecutarla |

## Fuera de alcance por ahora
Backend, tienda, multijugador en línea y telemetría externa: rompen la promesa de "gratis y en 30 segundos".

## Patrón que se mantiene
`src/niveles/` (datos) → `src/mundo.lua` (reglas en Lua puro, sin `love.*`) → `src/pintar.lua` (dibujo) → `main.lua` (teclado y bucle). El mundo solo anota sucesos (`mundo.eventos`); `src/sonido.lua` los lee. Cada regla nueva lleva su prueba en `tests/` y cada supuesto, su línea en `SUPUESTOS.md`.
