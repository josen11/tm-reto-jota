# Entorno, servidor y entrega (Windows / PowerShell)

## Preflight (Windows)

Hacer **antes** de abrir la partida. Nada de esto gasta reloj.

```powershell
$love = 'C:\Program Files\LOVE'
(Get-Item "$love\love.exe").VersionInfo.ProductVersion   # debe ser >= 11.4
curl.exe --version | Select-Object -First 1              # curl para el transporte de red
& "$love\lovec.exe" . --test                              # suite en verde (lovec = con consola)
Test-Path .tm-run                                         # True => reanudará una partida ya abierta
git status --short                                        # árbol limpio antes de empezar
```

- `love` **no está en el PATH**: usa la ruta completa o define `$love`.
- Abrir la partida (lo hace la persona, no el agente):
  `& "$love\love.exe" . --run TU@CORREO --clave TU_CLAVE`. La clave llegó por correo;
  **no la escribas en ficheros del repo ni la pegues en `chat.md`** (ver Entrega).
- `.tm-run` y `PLAN-SELLADO.md` aparecen al sellar el plan; son la prueba de que la partida existe.
- Si la ventana abre y el panel dice "sin red", comprueba la vía (`vía https` o `curl`) en la esquina inferior del panel.

## Servidor sin bash

`tm-reto` y `POSTULAR.md` usan `head` y `curl` de bash. En PowerShell:

```powershell
$run = (Get-Content .tm-run -TotalCount 1)
$ep = 'https://script.google.com/macros/s/AKfycbzAnxZy6WchTCI93EArs_-bHfEhOm0XoBSa7HhuLEgi6egs6KLzQ4miCovR7Y2A1GH5Ug/exec'
curl.exe -sSL -G $ep --data-urlencode "accion=estado" --data-urlencode "run=$run"
```

Decisión del minuto 30 desde terminal (solo si el juego no puede mandarla):

```powershell
curl.exe -sSL -G $ep --data-urlencode "accion=decidir" --data-urlencode "run=$run" `
  --data-urlencode "eleccion=parar" --data-urlencode "motivo=<una línea>"
```

`eleccion` es `parar` o `seguir`. **No** llames a `accion=empezar` ni `accion=plan` a mano.
`estado` solo devuelve lo que ya cayó por reloj; consultarlo más veces no adelanta nada.

## Entrega

Un repo **público** tuyo con:

| Fichero | Quién lo escribe | Nota |
|---|---|---|
| Juego (`love .` arranca) | tú + agente | Probar en una carpeta limpia (`git clone` a otra ruta) |
| `chat.md` | tú | Conversación completa y cruda; ver abajo |
| `PLAN-SELLADO.md` | el juego | No editar |
| `REQUISITOS-RECIBIDOS.md` | el juego | No editar |
| `SUPUESTOS.md` | tú | Una línea por supuesto + lo que quedó fuera |
| Pruebas | tú + agente | `--test` en verde |
| Commits | tú | Uno por requisito: `R-xx: …` |

**Desde la preparación, `.gitignore` ya no oculta** `PLAN-SELLADO.md`, `REQUISITOS-RECIBIDOS.md`,
`chat.md` ni `SUPUESTOS.md`: son parte de la entrega y se versionan para llevar su historial
(`.tm-run` sigue ignorado porque guarda la clave). Basta `git add` normal; si aun así `git status`
no los muestra, usa `git add -f`.

```powershell
git add PLAN-SELLADO.md REQUISITOS-RECIBIDOS.md chat.md SUPUESTOS.md
git status --short
```

Los ficheros del juego (`PLAN-SELLADO.md`, `REQUISITOS-RECIBIDOS.md`) no se editan; solo se commitean.
Avisa en `SUPUESTOS.md` de que se quitaron del `.gitignore` (el comentario original decía que se habían colado
requisitos del banco a un repo público: por eso conviene confirmar con `billy@tailormind.io` que está bien publicarlos).

### Cómo se entrega (lo que sabemos y lo que no)

Sabemos: el README pide **un repo tuyo, público**, con los ficheros de la tabla. La pantalla final dice
"sube el repo". **No sabemos** el canal para mandar la URL.

**Decisión del candidato:** entregar un **zip** del proyecto (por formulario o correo), en la rama local
`feat/jota-apply`, **sin push ni PR** a `Tailor-Mind/tm-dev-challenge` (es el `origin`; no se empuja nada ahí).
El zip incluye a propósito `.agents/skills/tm-challenge/` y `jota-apply/` (contexto previo y hallazgos) para que se vea
cómo se extendió el armazón con IA. Debe decirse en `SUPUESTOS.md` (ya está) y en el correo de envío.

Reglas del zip:

- **Incluir `.git`.** Los commits con hora y `R-xx:` son la evidencia que el README dice mirar; sin `.git`
  desaparece. Si prefieren no recibirlo, alternativa: `git bundle` o `git log` exportado en `commits.txt`.
- **Excluir `.tm-run`** (clave del reto) y los `.love` generados.
- Comprobar que el zip arranca: descomprimir en otra carpeta y correr `lovec.exe . --test` y `love .`.

```powershell
# desde la raíz del repo, con todo commiteado
$dest = "$env:USERPROFILE\Desktop\tm-reto-jose.zip"
$tmp = Join-Path $env:TEMP 'tm-reto-zip'; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
git clone . $tmp --branch feat/jota-apply --quiet            # copia limpia: sin .tm-run ni ficheros sin commitear
Compress-Archive -Path "$tmp\*", "$tmp\.git", "$tmp\.agents", "$tmp\.gitignore" -DestinationPath $dest -Force
```

(`git clone` solo lleva lo commiteado, así que `.tm-run` queda fuera; `Compress-Archive` con `*` omite los ocultos,
por eso se añaden `.git`, `.agents` y `.gitignore` explícitamente. Verifica el contenido con
`Expand-Archive` en otra ruta.)

Antes de enviar, pregunta por correo a `billy@tailormind.io` si aceptan zip en lugar de repo público.

Opciones consideradas:

1. **Zip por formulario/correo** (elegida): evita un PR visible a otros candidatos y no obliga a publicar nada.
2. **Repo propio público**: lo que pide el README literalmente; es la alternativa si rechazan el zip.
3. **PR contra `Tailor-Mind/tm-dev-challenge`**: descartado, sería visible para todos y mezcla la entrega con el armazón.

Los commits llevan hora y son la evidencia: no reescribas historia (`rebase`, `push --force`) durante el reto.

### chat.md

- Cruda, sin editar ni resumir: tus prompts, respuestas, correcciones y callejones.
- **Cómo guardarla**: al cerrar, exporta la sesión a Markdown (Copilot CLI: `/share`; en VS Code, la acción de
  exportar chat). Como respaldo, los eventos crudos están en `C:\Users\<usuario>\.copilot\session-state\<id-sesión>\`.
  No resumas: si el contexto se compacta, el export/log sigue teniendo lo literal; el resumen no vale.
- Haz el export **también a mitad de prueba** (p. ej. tras el minuto 15) por si algo falla al final.
- **Secretos**: la clave del reto, el correo y rutas locales pueden aparecer en la
  conversación. El repo es público. Si los tachas, hazlo con un marcador visible
  (`[CLAVE-OCULTA]`) y deja constancia en `SUPUESTOS.md`; es la única edición aceptable.
- Si la sesión se partió en varias, concaténalas en orden con un separador con fecha/hora.

### Checklist final

- [ ] `love .` arranca desde un clon limpio y se juega
- [ ] `lovec.exe . --test` en verde
- [ ] Un commit por requisito entrado, con `R-xx:`
- [ ] `SUPUESTOS.md`: supuestos, lo que quedó fuera con motivo, lo no verificado de la IA
- [ ] `chat.md`, `PLAN-SELLADO.md`, `REQUISITOS-RECIBIDOS.md` commiteados (ya no están en `.gitignore`)
- [ ] Sin la clave ni datos personales en el repo
- [ ] Zip generado desde un clon limpio (con `.git`, sin `.tm-run`), probado en otra carpeta y enviado por el canal acordado
- [ ] Fecha límite del correo (21 de diciembre, 23:59 hora de Lima) respetada

Si el canal de envío de la URL no está claro, **pregunta a `billy@tailormind.io`**
antes de cerrar: ni el README ni la pantalla final dicen dónde se manda.
