# TailorMind — 2D Precision Platformer

> **Documento de trabajo.** Consolidación asistida por IA de las decisiones que he comunicado durante el discovery. No es el texto de postulación redactado personalmente por el candidato. TailorMind pide que esa respuesta conserve las palabras del candidato. Las propuestas técnicas no confirmadas se distinguen al final; los diagramas son material de apoyo.

## 1. Product Vision — ¿Qué quiero construir?

**Decisiones de producto tomadas durante el discovery:**

- Un juego de plataformas 2D que combine habilidad, adaptación al entorno y aprendizaje, con referencias a Lumosity, Donkey Kong y Kahoot.
- La trivia de cultura general no es una actividad independiente: las respuestas modifican la dificultad de los obstáculos. El conocimiento ayuda a avanzar, pero la habilidad permite compensar una respuesta incorrecta.
- La experiencia empieza en un mapa con un único nivel desbloqueado. Al ingresar, se muestran instrucciones breves sobre cómo jugar.
- Una partida debe durar entre uno y dos minutos. La primera interacción con las trivias y sus consecuencias debe ocurrir dentro de los primeros 30 segundos para poner a prueba la hipótesis de reintento.
- El objetivo a largo plazo es incorporar temas como historia, turismo, Cusco e inglés, además de nuevos mundos y condiciones ambientales.

**Hipótesis de producto (por validar):** combinar las plataformas con preguntas que cambian el desafío puede motivar al jugador a reintentar y aprender durante el proceso. El primer corte no demuestra por sí mismo retención ni mejora cognitiva.

## 2. Functional Scope — ¿Qué debe hacer el primer corte?

**Registro de las decisiones finales del candidato (respuestas textuales):**

| Decisión | Respuesta |
| --- | --- |
| Inicio | En un mapa con un único nivel desbloqueado |
| Activación de la primera trivia | Al encontrar un obstáculo específico |
| Comportamiento durante la trivia | El movimiento del juego se pausa |
| Efecto de las respuestas | Velocidad y cantidad de obstáculos |
| Cambio de contexto inicial | Aplicar viento al personaje |
| Pérdida de vidas | Colisión o caída; la trivia solo modifica la dificultad |
| Al perder todas las vidas | Reinicio desde un checkpoint |
| Final del nivel | Alcanzando la meta y revisando preguntas falladas |
| Duración | 1–2 minutos |
| Primer sacrificio | Revisión de preguntas falladas |
| Restauración del checkpoint | Recuperar tres vidas conservando dificultad y respuestas |
| Comportamiento del viento | Viento que cambia de dirección |
| Dificultad | Tres configuraciones predefinidas: fácil, normal y difícil |
| Tiempo de la trivia | Temporizador; no responder equivale a una respuesta incorrecta |
| Segundo sacrificio | Cantidad de preguntas |

El juego tiene tres vidas. Las respuestas correctas facilitan el recorrido y las incorrectas lo hacen más difícil sin quitar vidas. El viento cambia de dirección y afecta al personaje. La meta debe ser alcanzable incluso cuando el jugador responde incorrectamente.

**Controles por concretar:** en la visión original se propusieron arriba, abajo, izquierda, derecha, salto y barrido. Falta decidir cuáles entran realmente en el MVP, sus teclas y cómo se selecciona una respuesta de trivia. No dar por implementado el barrido ni el movimiento vertical libre.

**Clip de 15 segundos — criterio sugerido para confirmar:** que se vea un salto, una trivia breve, su resultado y una consecuencia visible sobre los obstáculos o la adaptación al viento, sin narración externa.

## 3. Architecture & Technical Constraints

### Principios ya planteados

- Lua y LÖVE, con escritorio y navegador como plataformas objetivo.
- Reutilizar el proyecto inicial y sus dependencias; no reescribir el motor por anticipado.
- Mantener separadas las reglas del gameplay, el input y el renderizado. Favorecer modularidad, composición, KISS y YAGNI.
- Aplicar patrones cuando resuelvan una necesidad concreta. Game Loop y gestión explícita del estado tienen una justificación inmediata.
- No instalar dependencias de terceros sin autorización. Consultar antes de utilizar un MCP o acceder a archivos externos al proyecto.

### Diseño técnico candidato (para confirmar, no arquitectura aprobada)

- Conservar `main.lua`, `src/motor.lua` y `src/pintar.lua` como puntos de partida.
- Mantener la lógica comprobable en Lua puro; separar preguntas y configuraciones de nivel mediante tablas Lua (data-driven design).
- Usar una máquina de estados pequeña para mapa, juego, trivia y finalización; evitar introducir un framework de estados.
- Agregar módulos solo cuando exista una responsabilidad que lo justifique. No implementar un ECS completo, Event Bus, Factory ni Asset Manager en el primer corte por anticipado.
- No alterar la infraestructura que controla el reto, su reloj, requisitos y registro de entrega.
- La exportación web es una restricción que debe verificarse, no una capacidad demostrada del repositorio.

### Design Patterns & Architectural Principles

La arquitectura objetivo debe favorecer módulos pequeños, composición sobre herencia, SOLID donde aporte valor, KISS, YAGNI, separación de responsabilidades y testabilidad. Los siguientes patrones son propuestas técnicas para implementar las decisiones del candidato, no requisitos de construir frameworks genéricos.

| Patrón / enfoque | Aplicación concreta | Prioridad |
| --- | --- | --- |
| **Game Loop** | Reutilizar `love.update(dt)` y `love.draw()`; separar actualización y renderizado. | MVP |
| **State Pattern / FSM** | Estados explícitos para mapa, gameplay, trivia, checkpoint y victoria. | MVP |
| **Component Pattern** | Composición mediante tablas Lua para posición, velocidad y vidas; sin ECS. | MVP, simplificado |
| **Data-driven Design** | Preguntas, dificultad, viento y disposición de obstáculos configurables. | MVP |
| **Memento-inspired restoration** | Restaurar posición y vidas sin revertir dificultad ni respuestas. No requiere snapshots completos. | MVP, simplificado |
| **Strategy Pattern** | Encapsular comportamientos de viento o dificultad si aparecen algoritmos alternativos; usar tablas si bastan. | Según necesidad |
| **Adapter Pattern** | Aislar transporte de telemetría y diferencias de plataforma. | Evolutivo |
| **Null Object Pattern** | Proveedor de telemetría sin efectos cuando está desactivada. | Si se instrumenta |
| **Observer / Event Bus** | Distribuir eventos a múltiples consumidores si existe una necesidad real; comenzar con llamadas directas. | Evolutivo |
| **Factory Pattern** | Construcción de múltiples tipos de entidades cuando se justifique. | Futuro |
| **ECS** | Gestión de numerosas entidades y sistemas independientes; no incorporar un framework inicialmente. | Futuro |

No crear abstracciones vacías, Event Bus genérico, contenedor DI ni Asset Manager antes de que exista un caso de uso. Conservar las pruebas y el contrato del motor existente. Referencia: [Game Programming Patterns](https://gameprogrammingpatterns.com/).

## 4. Non-Goals, Agent Autonomy & Delivery — ¿Qué no hacer y cuándo parar?

### Fuera del primer corte (propuesta de acotación)

Multijugador, oponentes controlados por IA, persistencia entre sesiones, múltiples mundos jugables, jefes con sistema de combate, mundos ocultos, finales alternativos, personalización e insignias, backend, generación remota de preguntas y plataformas remotas de telemetría y obligatoriedad de un dashboard local. El mapa puede sugerir la futura expansión sin implementar esos mundos.

### Autonomía y permisos

La intención expresada por el candidato es que el agente avance de manera autónoma en flujos conocidos y decisiones de implementación estándar, y consulte cuando encuentre ambigüedades relevantes. No puede instalar dependencias de terceros, utilizar un MCP ni leer o modificar archivos externos sin la autorización correspondiente.

**Política de escalamiento sugerida:** delegar decisiones pequeñas y reversibles documentando los supuestos; consultar antes de cambiar reglas de producto, arquitectura, dependencias, permisos o alcance. Si el tiempo no alcanza, explicar las alternativas, impacto y recomendación, sin comprometer una versión funcional.

### Orden de entrega y sacrificios

1. Proteger el flujo jugable completo: inicio, plataformas, trivia, dificultad, viento, vidas, checkpoint y meta.
2. Primer sacrificio decidido: revisión de preguntas falladas al finalizar.
3. Segundo sacrificio decidido: cantidad de preguntas, conservando suficientes para mostrar la mecánica.
4. Si aún no alcanza el tiempo, elevar el conflicto de alcance; no considerar entregada una funcionalidad a medias.

El presupuesto es de 30 minutos para el primer corte. La viabilidad de completar todo el alcance, especialmente la exportación web, no está verificada. La decisión de parar debe basarse en lo que está funcionando y en lo que efectivamente se ha comprobado.

## 5. Acceptance Criteria & Testing

Estos escenarios de revisión se derivan de las decisiones del candidato. Los detalles no confirmados se encuentran en la sección 7.

| ID | Escenario | Resultado esperado |
| --- | --- | --- |
| AC-01 | Abrir el mapa | Existe un único nivel disponible y se puede iniciar. |
| AC-02 | Jugar el nivel | Movimiento, salto y obstáculos funcionan; el personaje comienza con tres vidas. |
| AC-03 | Encontrar el activador | Se muestra la trivia y se pausa la física, pero el temporizador sigue activo. |
| AC-04 | Responder correctamente | La dificultad disminuye dentro de sus límites, salvo que ya sea fácil. |
| AC-05 | Responder mal o agotar el tiempo | La dificultad aumenta dentro de sus límites, salvo que ya sea difícil. No se pierde una vida. |
| AC-06 | Cambiar el viento | Se aplica el efecto de la nueva dirección al personaje. |
| AC-07 | Colisionar o caer | Se pierde una vida por incidente. |
| AC-08 | Agotar las vidas | El checkpoint restaura tres vidas y conserva dificultad y respuestas. |
| AC-09 | Alcanzar la meta | Se muestra un resultado de finalización; la configuración difícil también es superable. |
| AC-10 | Completar una partida sin reintentos | Duración objetivo de uno a dos minutos. |
| AC-11 | Ejecutar el juego en escritorio | Se comprueba manualmente el flujo principal, incluyendo victoria y reinicio. |
| AC-12 | Ejecutar el juego en navegador | Se comprueban carga, controles, trivia, victoria y reinicio. |
| AC-13 | Ejecutar las pruebas existentes y nuevas | No hay regresiones conocidas; se prueban las reglas críticas. |
| AC-14 | Revisar preguntas falladas | Se presentan al finalizar, si esta funcionalidad no se ha descartado por tiempo. |

### Testing Strategy — Lua, Desktop y Playwright

El candidato propone explícitamente **Playwright para E2E web**. Es técnicamente viable porque Playwright automatiza el navegador que ejecuta el juego exportado, independientemente del lenguaje del motor. No automatiza directamente la ventana nativa de LÖVE ni ejecuta Lua como lenguaje de test. La compatibilidad concreta de este repositorio no está comprobada.

| Capa | Herramienta | Casos | Prioridad |
| --- | --- | --- | --- |
| Unit | Corredor Lua existente | Dificultad acotada, timeout, vidas, viento, checkpoint y estado de trivia. | Obligatoria |
| Integration | Corredor Lua existente | Secuencias de estado completas, pausa de física con temporizador activo y restauración. | Obligatoria |
| Desktop smoke | LÖVE, manual | Inicio, controles, colisión, derrota, reintento y victoria. | Obligatoria |
| Web smoke | Navegador, manual | Carga del canvas, foco, teclado y flujo completo. | Objetivo obligatorio; reportar bloqueo si no se puede exportar |
| Web E2E | Playwright Test / TypeScript | Simular teclas y verificar partida completa, dificultad, vidas y checkpoint. | Condicional al entorno y autorización |
| Visual regression | Playwright screenshots | Mapa, trivia, HUD y pantalla final; capturar estados estables. | Opcional |

**Exportación web candidata:** `love.js` (port basado en Emscripten, compatible con LÖVE 11.5 según su documentación). Requiere validar la versión del motor, APIs utilizadas y empaquetado del juego. Probar primero la variante de compatibilidad `-c` y servir por HTTP local; el modo con threads puede requerir COOP/COEP. No exponer archivos del reto, claves, `.tm-run` ni registros privados en el artefacto web. No modificar la infraestructura del reto para hacer funcionar la exportación.

Ejemplo de comandos **solo tras autorizar y preparar las dependencias**; las rutas son ilustrativas y el artefacto de entrada debe contener únicamente el juego publicable con sus recursos:

```bash
npx love.js ./game.love ./dist-web -c
python -m http.server 8000 --bind 127.0.0.1 --directory dist-web
# En un entorno de pruebas Playwright previamente configurado:
npx playwright test
```

Para Playwright, utilizar `page.keyboard.press()`, `down()` y `up()` para input real y capturar screenshots/traces ante fallos. Un canvas no expone las vidas o estados internos como elementos DOM: no afirmar éxito solo porque sea visible. Si resulta necesario y se autoriza, crear un puente de lectura para pruebas (por ejemplo `window.__GAME_TEST_STATE__`) que exponga fase, vidas, dificultad, posición y resultados mediante una integración Lua/JavaScript cuya viabilidad se debe comprobar. El puente no existe todavía y `page.evaluate()` ejecuta JavaScript, no Lua. No incluirlo en producción ni usarlo para saltarse mecánicas. Como alternativa inicial, probar las reglas en Lua y verificar visualmente la versión web. Usar contenido, semilla y secuencia de viento deterministas en pruebas; evitar esperas arbitrarias y snapshots de animación inestable.

**Casos E2E candidatos:** carga sin errores relevantes; completar nivel usando controles; responder bien y mal (incluido timeout); agotar tres vidas y verificar restauración; llegar a meta en configuración difícil. Guardar evidencia solo de las pruebas ejecutadas. No usar la instalación de Node, Playwright o navegadores como requisito para arrancar el juego nativo. Si no están disponibles, priorizar pruebas Lua y smoke manual, y reportar E2E automatizado como `NOT RUN`.

Comandos de comprobación que proporciona el repositorio:

```bash
love .
love . --test
```

Registrar el resultado real de cada verificación como `PASS`, `FAIL` o `NOT RUN`. No afirmar compatibilidad con el navegador si no se ha ejecutado allí.

## 6. Product Observability — OpenTelemetry & Local Development

**Intención del candidato:** medir qué partes del juego son fáciles, difíciles o frustrantes para orientar su evolución. Considerar OpenTelemetry y un visor local como Aspire o Jaeger. La instrumentación es independiente del gameplay y no debe comprometer el primer corte.

### 6.1. Arquitectura y viabilidad

Lua no figura en la lista de SDK oficiales de OpenTelemetry. No asumir la existencia de un SDK portable entre LÖVE nativo y web. Evaluar un SDK comunitario compatible o un adaptador OTLP solo con autorización; no implementar un SDK completo en 30 minutos. El protocolo OTLP/HTTP admite payloads Protobuf y JSON con esquema OTLP, no JSON arbitrario de eventos. Verificar transporte, serialización, timestamps, identificadores y compatibilidad del receptor.

- **MVP:** si queda tiempo después de gameplay y pruebas, interfaz mínima de telemetría, proveedor no-op y eventos estructurados locales en memoria. Un registro local no equivale a exportación OpenTelemetry verificada.
- **Evolución:** Adapter para exportar señales OTLP mediante un transporte comprobado. En escritorio evaluar cliente HTTP compatible; en web evaluar puente JavaScript/Fetch u otro transporte soportado, con CORS y HTTPS adecuados. No introducir llamadas HTTP síncronas en el game loop.
- **Backend local preferido (propuesta):** Aspire Dashboard standalone recibe métricas, logs y trazas por OTLP sin AppHost ni proyecto .NET. Jaeger es alternativa para trazas, no un backend de logs y métricas de aplicación. No desplegar ambos sin necesidad; usar Collector solo si se necesita transformar o enrutar señales.
- **Resiliencia:** telemetría desactivada por defecto; buffer acotado, envío por lotes fuera del ciclo de renderizado, límites de espera y descarte controlado si falla el receptor. El juego debe funcionar offline y sin dashboard. No exportar PII, respuestas textuales de usuarios, credenciales ni información del reto. Limitar cardinalidad (nivel, dificultad, resultado, ID de pregunta controlado); correlacionar sesiones en trazas/logs, no en etiquetas de métricas.

### 6.2. Instrumentation contract (propuesta)

Nombres de señales propios del producto, no convenciones semánticas oficiales. `service.name=tailormind-platformer`, versión y plataforma como atributos de recurso según compatibilidad.

| Señal | Nombre | Propósito |
| --- | --- | --- |
| Span | `game.session` | Duración y resultado del intento; finalizar al completar, abandonar o iniciar otro intento. |
| Span | `game.trivia` | Tiempo de respuesta y resultado: correcta, incorrecta o timeout. |
| Span | `game.checkpoint.restore` | Restauración y resultado. |
| Counter | `game.sessions.started` | Partidas iniciadas. |
| Counter | `game.sessions.completed` | Partidas completadas. |
| Counter | `game.player.deaths` | Pérdidas de vida por peligro. |
| Counter | `game.trivia.answers` | Respuestas por resultado y tema. |
| Counter | `game.retries` | Restauraciones de checkpoint, diferenciadas del inicio de una partida nueva. |
| Histogram (s) | `game.session.duration` | Distribución de duración. |
| Histogram (s) | `game.trivia.duration` | Distribución de tiempos de respuesta. |
| Histogram (s) | `game.frame.duration` | Rendimiento, medido con muestreo; no exportar por frame. |
| Log/event | `game.difficulty.changed` | Configuración anterior y nueva. |
| Log/event | `game.wind.changed` | Cambio de dirección del viento. |
| Log/event | `game.error` | Errores técnicos, sin datos sensibles. |

Métricas de producto: tasa de finalización (partidas completadas / iniciadas, por cohorte de partidas cerradas), tasa de reintento voluntario (jugadores o sesiones que eligen otro intento tras fallar / elegibles; no confundir con respawn automático), precisión de preguntas y distribución de fallos por obstáculo. Comparar respuestas repetidas para explorar aprendizaje; no inferir mejora cognitiva general ni retención real sin datos de usuarios y un diseño de evaluación. El primer corte no necesita recoger datos personales ni incorporar servicios externos.

### 6.3. Local dashboard (opcional y autorizado)

Ejemplo de PowerShell basado en la documentación de Aspire. Requiere Docker previamente disponible y autorización para obtener la imagen; conservar autenticación por defecto, limitar puertos a loopback y fijar una versión comprobada en una implementación reproducible.

```powershell
docker run --rm -d --name aspire-dashboard `
  -p 127.0.0.1:18888:18888 `
  -p 127.0.0.1:4317:18889 `
  -p 127.0.0.1:4318:18890 `
  mcr.microsoft.com/aspire/dashboard:latest
```

UI: `http://localhost:18888` (consultar URL/token de acceso en logs). OTLP/gRPC: `http://localhost:4317`; OTLP/HTTP: `http://localhost:4318`, con rutas `/v1/traces`, `/v1/metrics` y `/v1/logs`. Usar configuración de autenticación del receptor según corresponda. En navegador verificar CORS, contenido mixto y no publicar secretos del receptor. No exponer el dashboard públicamente. La instalación del dashboard no instrumenta el juego.

### 6.4. Acceptance criteria adicionales (solo si se implementa la integración)

| ID | Resultado esperado |
| --- | --- |
| OBS-01 | Juego funcional con telemetría desactivada o receptor inaccesible. |
| OBS-02 | Una partida produce eventos coherentes; no hay duplicación de respuestas ni muertes por frame. |
| OBS-03 | Señales OTLP realmente recibidas y visibles en el dashboard elegido; Jaeger solo trazas. |
| OBS-04 | No se bloquea el game loop por red ni crece indefinidamente el buffer. |
| OBS-05 | No se envían datos sensibles ni se requiere conectividad para jugar. |

Reportar `NOT RUN` si no se implementa o verifica la exportación. La observabilidad avanzada no es condición de entrega del MVP.

## 7. Decisiones pendientes y supuestos que requieren revisión

| Tema | Pendiente / propuesta técnica |
| --- | --- |
| Controles | Definir teclas, controles de selección y si el barrido es necesario. |
| Dificultad | Propuesta: empezar en normal y subir o bajar un nivel por respuesta, con límites. Elegir velocidades, cantidades y disposiciones alcanzables. |
| Trivia | Elegir duración, número mínimo de preguntas y consumo del activador para evitar reactivaciones accidentales. |
| Viento | Elegir fuerza, frecuencia de cambio, zona de aplicación e indicador visual. |
| Checkpoint | Definir posición segura, velocidad restaurada, estado de obstáculos y activadores consumidos, y comportamiento al perder una vida sin agotar las tres. |
| Partida | Aclarar cómo se mide la duración cuando existen reintentos y cómo se abandona o inicia una partida nueva. |
| Web | Validar exportación love.js y puente de lectura para Playwright si se necesita; confirmar dependencias y versiones. |
| Observabilidad | Confirmar transporte OTLP compatible en Lua/LÖVE, SDK comunitario o adaptador, y visor local. No se ha ejecutado la integración. |
| Tiempo | Si el mapa, el viento o la compatibilidad web no caben después de los sacrificios decididos, determinar la prioridad y documentar lo que se entrega. |

## Appendix A — Mermaid diagrams

> Los diagramas representan el diseño conceptual y las propuestas técnicas de esta revisión. No constituyen resultados de implementación ni reglas adicionales aprobadas.

### A.1. Core Gameplay Loop

```mermaid
flowchart TD
    A[Mapa de mundos] --> B[Seleccionar nivel disponible]
    B --> C[Jugar y esquivar obstáculos]
    C --> D[Activar trivia y pausar física]
    D --> E{Resultado}
    E -->|Correcta| F[Reducir dificultad dentro de límites]
    E -->|Incorrecta o timeout| G[Aumentar dificultad dentro de límites]
    F --> H[Reanudar y adaptarse al viento]
    G --> H
    H --> I{Resultado del recorrido}
    I -->|Continuar| C
    I -->|Colisión o caída| J[Descontar una vida]
    J --> K{Vidas agotadas?}
    K -->|No| C
    K -->|Sí| L[Checkpoint: restaurar tres vidas y conservar dificultad y respuestas]
    L --> C
    I -->|Meta| M[Nivel completado]
    M -.-> N[Revisión de preguntas falladas si entra en alcance]
```

### A.2. Arquitectura modular candidata

```mermaid
flowchart TD
    R[LÖVE Runtime] --> M[main.lua: ciclo de vida e input]
    M --> E[src/motor.lua: reglas, física, vidas y estado]
    M --> P[src/pintar.lua: renderizado y HUD]
    E --> T[src/trivia.lua: preguntas y reglas de respuesta]
    E --> D[Datos Lua: nivel, dificultad y viento]
    T --> Q[Datos Lua: banco de preguntas]
    E -. Estado de solo lectura .-> P
    X[Tests en Lua] --> E
    X --> T
    W[Exportación web: pendiente de validar] -.-> R
```

### A.3. Máquina de estados conceptual

```mermaid
stateDiagram-v2
    [*] --> WorldMap
    WorldMap --> Playing: Iniciar nivel
    Playing --> Trivia: Activador encontrado
    Trivia --> Playing: Respuesta o timeout
    Playing --> LifeLost: Colisión o caída
    LifeLost --> Playing: Quedan vidas
    LifeLost --> Checkpoint: Vidas agotadas
    Checkpoint --> Playing: Restaurar tres vidas
    Playing --> Completed: Alcanzar meta
    Completed --> Review: Si revisión implementada
    Completed --> WorldMap: Volver al mapa
    Review --> WorldMap: Finalizar revisión
```

### A.4. Dificultad predefinida

Propuesta pendiente de confirmar: comenzar en normal y cambiar un nivel por respuesta.

```mermaid
stateDiagram-v2
    [*] --> Normal
    Normal --> Easy: Correcta
    Normal --> Hard: Incorrecta o timeout
    Easy --> Easy: Correcta
    Easy --> Normal: Incorrecta o timeout
    Hard --> Normal: Correcta
    Hard --> Hard: Incorrecta o timeout
```

### A.5. Restauración selectiva del checkpoint

```mermaid
flowchart TD
    A[Vidas agotadas] --> B[Restaurar checkpoint]
    B --> C[Restaurar tres vidas]
    B --> D[Conservar dificultad y respuestas]
    B --> E[Restaurar posición segura y velocidad coherente: propuesta]
    C --> F[Reanudar partida]
    D --> F
    E --> F
```

### A.6. Prioridad de entrega

```mermaid
flowchart TD
    A[Core gameplay funcional] --> B[Pruebas críticas]
    B --> C[Validación en escritorio y navegador]
    C --> D{Tiempo y calidad suficientes?}
    D -->|Sí| E[Revisión de preguntas y contenido adicional]
    D -->|No| F[Descartar revisión y reducir preguntas]
    E --> G[Verificar y documentar]
    F --> G
    G --> H[Entregar estado real y limitaciones]
```

### A.7. Telemetry architecture (evolutiva)

```mermaid
flowchart LR
    G[Lua Game Engine] --> E[Game Events]
    E --> T[Telemetry Interface]
    T --> N[No-op Provider]
    T --> B[Bounded Local Buffer]
    T -. Optional .-> O[OTLP Adapter]
    O --> H[Platform HTTP Transport]
    H -->|OTLP HTTP| A[Aspire Standalone Dashboard]
    H -. Traces only alternative .-> J[Jaeger]
```

### A.8. Testing & runtime targets

```mermaid
flowchart TD
    L[Pure Lua Game Rules] --> U[Unit and Integration Tests]
    L --> D[LOVE Desktop Runtime]
    L --> W[love.js Web Export]
    D --> M[Manual Desktop Smoke]
    W --> B[Browser Manual Smoke]
    W -. Authorized tooling .-> P[Playwright E2E]
    P --> K[Keyboard Input and Screenshots]
    P -. Optional verified bridge .-> S[Read-only Test State]
    U --> Q[Quality Gate]
    M --> Q
    B --> Q
    P -. If executed .-> Q
```

## Appendix B — Referencias del proceso y documentación técnica

- [Premisa y condiciones de autoría — POSTULAR.md](https://github.com/Tailor-Mind/tm-dev-challenge/blob/main/POSTULAR.md)
- [Reglas de postulación — tm-apply](https://github.com/Tailor-Mind/tm-dev-challenge/blob/main/.claude/skills/tm-apply/SKILL.md)
- [Repositorio, pruebas y entrega del reto](https://github.com/Tailor-Mind/tm-dev-challenge)

La postulación y el reto cronometrado son etapas distintas. Para el reto, el README indica conservar la transcripción íntegra en `chat.md`, registrar supuestos y descartes en `SUPUESTOS.md`, conservar `PLAN-SELLADO.md` y `REQUISITOS-RECIBIDOS.md` sin editar y hacer un commit por requisito con su identificador. Estas obligaciones no implican que debas implementar ahora el juego.

### Referencias técnicas verificadas documentalmente

- [OpenTelemetry: SDK por lenguaje](https://opentelemetry.io/docs/languages/)
- [OTLP specification](https://opentelemetry.io/docs/specs/otlp/)
- [Aspire standalone dashboard](https://aspire.dev/dashboard/standalone/)
- [Aspire APIs and OTLP transports](https://aspire.dev/dashboard/apis/)
- [Jaeger APIs](https://www.jaegertracing.io/docs/2.dev/architecture/apis/)
- [love.js — LÖVE web port](https://github.com/Davidobot/love.js)
- [Playwright Keyboard](https://playwright.dev/docs/api/class-keyboard)
- [Playwright Screenshots](https://playwright.dev/docs/screenshots)
- [Playwright Evaluating JavaScript](https://playwright.dev/docs/evaluating)

**Estado de verificación:** revisión documental, no pruebas ejecutadas. No se instaló ninguna dependencia, no se ejecutó LÖVE, Playwright, Docker ni se probó un SDK Lua o exportador OTLP. Las nuevas decisiones técnicas (Aspire preferido, puente E2E, nombres de señales y patrones adicionales) son propuestas de trabajo para revisión del candidato.
