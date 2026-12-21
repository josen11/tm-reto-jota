# TailorMind | Especificación del primer corte

> Borrador de revisión. Resumen asistido por IA de las decisiones del documento de trabajo.

## Qué quiero construir

Construye un plataformas 2D en Lua con LÖVE para escritorio y navegador, con partidas de uno a dos minutos. Está pensado para gente de 16 a 22 años que quiere jugar algo rápido entre clases. Quiero probar si una trivia que cambia el recorrido da ganas de reintentar. El primer encuentro con la trivia y su efecto deben verse en los primeros 30 segundos. Diseña el nivel para que en un clip de 15 segundos se entienda el reto y se vea cómo una respuesta cambia lo que el jugador tiene que esquivar.

## Qué dejo decidido antes de empezar

- Empieza en un mapa con un único nivel desbloqueado. Al entrar, muestra instrucciones breves. El nivel se gana al llegar a la meta.
- Un obstáculo específico activa una pregunta de cultura general. La acción se pausa y el temporizador de la pregunta sigue corriendo. Acertar reduce la dificultad. Fallar o agotar el tiempo la aumenta. Usa tres configuraciones, fácil, normal y difícil, que cambien la velocidad y la cantidad de obstáculos. La meta debe ser alcanzable incluso en difícil.
- El viento cambia de dirección y afecta al personaje. El jugador empieza con tres vidas y pierde una al colisionar o caer. La trivia solo cambia la dificultad. Al agotar las vidas, vuelve a un checkpoint con tres vidas y conserva la dificultad y las respuestas.

## Arquitectura y patrones de diseño

- **Separación de responsabilidades.** Usa `main.lua` para la entrada y el ciclo de vida, `src/motor.lua` para las reglas en Lua puro y `src/pintar.lua` para el renderizado. Agrega módulos cuando tengan una responsabilidad concreta.
- **Game Loop.** Reutiliza `love.update(dt)` para actualizar el juego y `love.draw()` para dibujarlo.
- **State Pattern.** Usa una máquina de estados pequeña para mapa, partida, trivia, checkpoint y victoria.
- **Component Pattern y diseño orientado a datos.** Usa tablas Lua para componer posición, velocidad y vidas, y para configurar preguntas, dificultad, viento y obstáculos.
- **Restauración inspirada en Memento.** Al volver al checkpoint, restaura la posición y las vidas. Conserva la dificultad y las respuestas.
- **Patrones para más adelante.** Considera Strategy si el viento o la dificultad necesitan varios comportamientos, y Adapter y Null Object si se incorpora telemetría. Deja Event Bus, Factory, ECS y Asset Manager fuera del primer corte.

## Alcance y límites del agente

Tienes 30 minutos para un primer corte jugable. Reutiliza el motor y las pruebas del repositorio. Mantén las reglas del juego separadas del input y del renderizado. Puedes decidir detalles de implementación reversibles y dejar el supuesto por escrito. Consúltame si necesitas cambiar una regla, recortar el flujo principal, instalar dependencias, usar un MCP o acceder a archivos externos al proyecto. Antes de programar, plantea los controles mínimos y la duración de la pregunta para cerrar esos dos puntos.

No reescribas el motor ni toques el reloj o el registro del reto. Deja fuera el backend, multijugador, persistencia, niveles adicionales y telemetría externa. Si aprieta el tiempo, quita primero la revisión de preguntas falladas al final y después reduce la cantidad de preguntas. Conserva al menos una que demuestre el efecto en los obstáculos y protege el recorrido hasta la meta.

## Pruebas y telemetría

- **Pruebas unitarias y de integración.** Usa el corredor Lua y ejecuta `love . --test`. Cubre aciertos, fallos, tiempo agotado, límites de dificultad y restauración del checkpoint. Comprueba que la trivia pausa la acción mientras el temporizador sigue activo.
- **Verificación manual.** Prueba en escritorio y navegador la carga, el foco del teclado y el recorrido desde el inicio hasta la meta, incluyendo una caída y el reintento. Si la exportación web se bloquea, indica qué quedó sin verificar. Usa Playwright para automatizar el recorrido web si el entorno ya lo permite.
- **Telemetría del primer corte.** Si sobra tiempo tras validar el juego, registra en memoria inicios, finales, reintentos voluntarios, restauraciones del checkpoint y resultados de la trivia. Mantén la telemetría desactivada por defecto y el juego operativo sin red. Evita recopilar datos personales.
- **Evolución.** Usa esos eventos para medir finalización, duración y reintentos voluntarios. Evalúa OpenTelemetry y OTLP en una fase posterior, con Aspire para métricas, logs y trazas o Jaeger si solo hacen falta trazas. Mantén el envío fuera del ciclo del juego.
