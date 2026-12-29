-- Lo que se ve. Nada de lógica aquí: si una decisión del juego acaba en este
-- fichero, deja de poder probarse sin abrir una ventana.
local pintar = {}

local TEMA_BASE = {
  cielo = { { 0.07, 0.08, 0.11 }, { 0.12, 0.14, 0.2 } },
  sol = { 0.9, 0.9, 0.9 }, colinas = { 0.15, 0.17, 0.22 }, suelo = { 0.18, 0.21, 0.27 },
}

local function color(c, a) love.graphics.setColor(c[1], c[2], c[3], a or 1) end

local function jefe(m)
  local b = m.jefe
  if not b or b.vidas == 0 then return end
  local cx = b.x + b.w / 2
  local a = b.inmune > 0 and math.floor(m.t * 12) % 2 == 0 and 0.4 or 1
  love.graphics.setColor(0.95, 0.8, 0.55, a)
  love.graphics.rectangle("fill", b.x + 20, b.y + 25, b.w - 40, b.h - 25, 12)
  love.graphics.setColor(0.6, 0.12, 0.3, a)
  love.graphics.ellipse("fill", cx, b.y + 24, b.w / 2, 26)
  love.graphics.setColor(1, 0.7, 0.35, a)
  for _, dx in ipairs({ -28, 0, 28 }) do love.graphics.circle("fill", cx + dx, b.y + 18, 7) end
  love.graphics.setColor(0.15, 0.05, 0.1, a)
  for _, dx in ipairs({ -12, 12 }) do
    love.graphics.rectangle("fill", cx + dx - 4, b.y + 48, 8, 10, 2)
    love.graphics.setLineWidth(3)
    love.graphics.line(cx + dx - 6, b.y + 41 - dx / 4, cx + dx + 6, b.y + 41 + dx / 4)
  end
  love.graphics.setLineWidth(1)
  love.graphics.setColor(1, 0.85, 0.2, a)
  love.graphics.polygon("fill", cx - 18, b.y, cx, b.y - 16, cx + 18, b.y)
end

local function portal(m)
  local p = m.portal
  if not p or not m.secretoDesbloqueado or (m.jefe and m.jefe.vidas > 0) then return end
  local cx, cy = p.x + p.w / 2, p.y + p.h / 2
  love.graphics.setColor(0.5, 0.2, 0.9, 0.8)
  love.graphics.ellipse("fill", cx, cy, p.w / 2, p.h / 2)
  love.graphics.setColor(0.5, 1, 1)
  love.graphics.setLineWidth(4)
  love.graphics.ellipse("line", cx, cy, p.w / 2, p.h / 2)
  love.graphics.setLineWidth(1)
  love.graphics.setColor(1, 1, 1)
  love.graphics.printf("S / ↓", p.x - 15, p.y - 24, p.w + 30, "center")
end

--- El fondo: cielo en degradado, sol o luna, estrellas, nubes y colinas que se
--- desplazan más despacio que el mundo (parallax). Todo dibujado, sin imágenes.
local function fondo(m)
  local tema = m.tema or TEMA_BASE
  local W, H, cam = m.ancho, m.alto, m.camaraX or 0

  local franjas = 32
  for i = 0, franjas - 1 do
    local k = i / (franjas - 1)
    local a, b = tema.cielo[1], tema.cielo[2]
    love.graphics.setColor(a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k)
    love.graphics.rectangle("fill", 0, H / franjas * i, W, H / franjas + 1)
  end

  if tema.estrellas then
    love.graphics.setColor(1, 1, 1, 0.85)
    for i = 1, 40 do
      love.graphics.circle("fill", (i * 97) % W, (i * 53) % (H * 0.6), i % 3 == 0 and 1.8 or 1)
    end
  end

  color(tema.sol)
  love.graphics.circle("fill", W * 0.78, 90, 34)
  color(tema.sol, 0.25)
  love.graphics.circle("fill", W * 0.78, 90, 52)

  if tema.nubes then
    love.graphics.setColor(1, 1, 1, tema.estrellas and 0.12 or 0.85)
    for i = 1, 7 do
      local cx = (i * 310 - cam * 0.25) % (W + 300) - 150
      local cy = 50 + (i * 37) % 120
      love.graphics.ellipse("fill", cx, cy, 60, 20)
      love.graphics.ellipse("fill", cx + 34, cy - 12, 40, 18)
      love.graphics.ellipse("fill", cx - 36, cy - 6, 34, 15)
    end
  end

  -- Las colinas van pálidas: son decoración y no deben competir con las plataformas.
  color(tema.colinas, 0.5)
  for i = 1, 6 do
    local cx = (i * 420 - cam * 0.5) % (W + 500) - 250
    love.graphics.ellipse("fill", cx, H - 40, 260, 110 + (i * 23) % 60)
  end
end

--- Una estrella de cinco puntas hecha de triángulos (el relleno de LÖVE solo
--- admite polígonos convexos).
local function estrella(cx, cy, R, r)
  local pts = {}
  for i = 0, 9 do
    local rad = (i % 2 == 0) and R or r
    local a = i * math.pi / 5 - math.pi / 2
    pts[#pts + 1] = { cx + rad * math.cos(a), cy + rad * math.sin(a) }
  end
  for i = 1, 10 do
    local a, b = pts[i], pts[i % 10 + 1]
    love.graphics.polygon("fill", cx, cy, a[1], a[2], b[1], b[2])
  end
end

local function meta(m)
  local t = love.timer.getTime()
  local cx = m.meta.x + m.meta.w / 2
  local cy = m.meta.y + m.meta.h / 2 + math.sin(t * 3) * 5
  local R = 30 + math.sin(t * 5) * 2
  local abierta = not m.jefe or m.jefe.vidas == 0
  love.graphics.setColor(1, 0.9, 0.3, abierta and 0.25 or 0.05)
  love.graphics.circle("fill", cx, cy, R + 14)
  if abierta then love.graphics.setColor(1, 0.8, 0.15) else love.graphics.setColor(0.4, 0.4, 0.45) end
  estrella(cx, cy, R, R * 0.45)
  if abierta then love.graphics.setColor(1, 0.95, 0.6) else love.graphics.setColor(0.55, 0.55, 0.6) end
  estrella(cx, cy, R * 0.55, R * 0.25)
end

local function corazon(x, y, lleno)
  if lleno then love.graphics.setColor(0.95, 0.25, 0.35) else love.graphics.setColor(0.2, 0.2, 0.25, 0.7) end
  love.graphics.circle("fill", x - 5, y, 6)
  love.graphics.circle("fill", x + 5, y, 6)
  love.graphics.polygon("fill", x - 10.5, y + 2, x + 10.5, y + 2, x, y + 15)
end

--- Un pincho: cuerpo y tres puntas en el extremo que hiere (abajo si baja, arriba si sube).
local function pincho(h)
  local abajo = h.mueve ~= nil and h.mueve.amp > 0
  love.graphics.setColor(0.9, 0.25, 0.32)
  local n, pw = 3, h.w / 3
  if abajo then
    love.graphics.rectangle("fill", h.x, h.y, h.w, h.h - 10)
    for i = 0, n - 1 do
      local x0 = h.x + i * pw
      love.graphics.polygon("fill", x0, h.y + h.h - 10, x0 + pw, h.y + h.h - 10, x0 + pw / 2, h.y + h.h)
    end
  else
    love.graphics.rectangle("fill", h.x, h.y + 10, h.w, h.h - 10)
    for i = 0, n - 1 do
      local x0 = h.x + i * pw
      love.graphics.polygon("fill", x0, h.y + 10, x0 + pw, h.y + 10, x0 + pw / 2, h.y)
    end
  end
end

--- El personaje: magenta con borde blanco y oscuro, el único de ese color en
--- pantalla, para que se encuentre de un vistazo sobre cualquier fondo. Los ojos
--- miran hacia donde anda.
local function personaje(m)
  local j = m.jugador
  -- Con el rayo: aura amarilla (parpadea en los últimos 2 s) porque es invulnerable a los pinchos.
  if (j.poder or 0) > 0 and (j.poder > 2 or math.floor(love.timer.getTime() * 8) % 2 == 0) then
    love.graphics.setColor(1, 0.95, 0.2, 0.35)
    love.graphics.ellipse("fill", j.x + j.w / 2, j.y + j.h / 2, j.w * 1.1, j.h * 0.85)
  end
  -- Estela durante el barrido: copias tenues hacia atrás.
  if (j.barrido or 0) > 0 then
    for k = 1, 4 do
      love.graphics.setColor(0.95, 0.2, 0.7, 0.45 - k * 0.09)
      love.graphics.rectangle("fill", j.x - (j.mirando or 1) * k * 14, j.y + 3, j.w, j.h - 6, 4)
    end
  end
  love.graphics.setColor(0, 0, 0, 0.35)
  love.graphics.ellipse("fill", j.x + j.w / 2, j.y + j.h + 2, j.w * 0.6, 4)
  love.graphics.setColor(0.1, 0.05, 0.15)
  love.graphics.rectangle("fill", j.x - 3, j.y - 3, j.w + 6, j.h + 6, 6)
  love.graphics.setColor(1, 1, 1)
  love.graphics.rectangle("fill", j.x - 1.5, j.y - 1.5, j.w + 3, j.h + 3, 5)
  love.graphics.setColor(0.95, 0.2, 0.7)
  love.graphics.rectangle("fill", j.x, j.y, j.w, j.h, 4)

  local d = j.mirando or 1
  local base = j.x + j.w / 2 + d * 4
  for _, dx in ipairs({ -6, 6 }) do
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("fill", base + dx - 4, j.y + 8, 8, 9, 2)
    love.graphics.setColor(0.08, 0.05, 0.12)
    love.graphics.rectangle("fill", base + dx - 2 + d * 2, j.y + 10, 4, 6, 1)
  end
end

--- Al empezar un nivel, un aro y una etiqueta señalan al jugador un par de segundos.
local function marcaDeInicio(m)
  if (m.t or 99) > 2 then return end
  local j = m.jugador
  local k = 1 - m.t / 2
  love.graphics.setColor(1, 1, 1, 0.8 * k)
  love.graphics.setLineWidth(3)
  love.graphics.circle("line", j.x + j.w / 2, j.y + j.h / 2, 34 + (1 - k) * 14)
  love.graphics.setLineWidth(1)
  love.graphics.setColor(0, 0, 0, 0.55 * k)
  love.graphics.rectangle("fill", j.x + j.w / 2 - 20, j.y - 40, 40, 20, 5)
  love.graphics.setColor(1, 1, 1, k)
  love.graphics.printf("TÚ", j.x + j.w / 2 - 20, j.y - 37, 40, "center")
end

--- Rayas que cruzan la pantalla en la dirección del viento: se ve de un vistazo
--- hacia dónde sopla y con cuánta fuerza.
pintar.rachas = 0
local function rachas(m)
  local v = m.viento or 0
  if v == 0 then return end
  pintar.rachas = pintar.rachas + v * 1.6 * love.timer.getDelta()
  love.graphics.setColor(1, 1, 1, 0.28)
  love.graphics.setLineWidth(2)
  for i = 1, 14 do
    local x = (i * 71 + pintar.rachas) % m.ancho
    local y = 70 + (i * 131) % (m.alto * 0.7)
    local largo = math.abs(v) * 0.22
    love.graphics.line(x, y, x + (v > 0 and largo or -largo), y)
  end
  love.graphics.setLineWidth(1)
end

--- El medidor de viento (como en Gunbound): flecha con la fuerza y el sentido, y
--- los segundos que faltan para que cambie.
local function medidorViento(m)
  if not m.vientoCfg then return end
  local v, cx, y = m.viento or 0, 470, 38
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("viento", 350, 7)
  love.graphics.setColor(1, 1, 1, 0.3)
  love.graphics.rectangle("fill", cx - 56, y - 3, 112, 6, 3)
  love.graphics.setColor(1, 1, 1, 0.8)
  love.graphics.rectangle("fill", cx - 1, y - 7, 2, 14)
  local largo = v * 0.55
  love.graphics.setColor(0.55, 0.9, 1)
  love.graphics.rectangle("fill", math.min(cx, cx + largo), y - 4, math.abs(largo), 8, 3)
  local d = v >= 0 and 1 or -1
  love.graphics.polygon("fill", cx + largo, y - 10, cx + largo, y + 10, cx + largo + d * 13, y)
  love.graphics.setColor(1, 1, 1)
  love.graphics.print(("cambia en %ds"):format(math.ceil(m.vientoRestante or 0)), 500, 7)
end

local fuentes = {}
local function fuente(tam)
  fuentes[tam] = fuentes[tam] or love.graphics.newFont(tam)
  return fuentes[tam]
end

local function moneda(c, t)
  local cx, cy = c.x + c.w / 2, c.y + c.h / 2 + math.sin(t * 4 + c.x) * 3
  local ancho = math.abs(math.cos(t * 3 + c.x)) * 9 + 3
  love.graphics.setColor(0.65, 0.45, 0.05)
  love.graphics.ellipse("fill", cx, cy, ancho + 2, 13)
  love.graphics.setColor(1, 0.82, 0.1)
  love.graphics.ellipse("fill", cx, cy, ancho, 11)
  love.graphics.setColor(1, 0.97, 0.6)
  love.graphics.ellipse("fill", cx - ancho * 0.25, cy - 3, ancho * 0.3, 4)
end

--- El rayo: una cuña amarilla con brillo.
local function rayo(c, t)
  local cx, cy = c.x + c.w / 2, c.y + c.h / 2 + math.sin(t * 5) * 3
  love.graphics.setColor(1, 0.95, 0.3, 0.3 + 0.15 * math.sin(t * 8))
  love.graphics.circle("fill", cx, cy, 20)
  love.graphics.setColor(0.15, 0.1, 0)
  love.graphics.polygon("fill", cx + 2, cy - 16, cx - 12, cy + 2, cx - 1, cy + 2, cx - 5, cy + 16, cx + 12, cy - 4, cx + 1, cy - 4)
  love.graphics.setColor(1, 0.9, 0.1)
  love.graphics.polygon("fill", cx + 1, cy - 13, cx - 9, cy + 1, cx, cy + 1, cx - 3, cy + 12, cx + 9, cy - 3, cx + 1, cy - 3)
end

--- El HUD: barra superior en dos filas (nivel y viento arriba; vidas, monedas,
--- barrido y rayo abajo), ayuda de teclas al pie y un cartel central en la meta o al
--- quedarse sin vidas. Todo sobre fondo oscuro para leerse con cualquier cielo.
local function hud(m)
  local H = love.graphics.getHeight()
  local j = m.jugador
  love.graphics.setColor(0, 0, 0, 0.6)
  love.graphics.rectangle("fill", 0, 0, 600, 64, 0)

  love.graphics.setFont(fuente(15))
  love.graphics.setColor(1, 1, 1)
  love.graphics.print(m.nombre or "", 14, 7)
  love.graphics.setFont(fuente(12))

  for i = 1, 3 do corazon(26 + (i - 1) * 28, 42, i <= (m.vidas or 0)) end

  moneda({ x = 112, y = 34, w = 22, h = 22 }, 0.5)
  love.graphics.setColor(1, 0.9, 0.3)
  love.graphics.print(("%d/%d"):format(m:monedasNivel(), #(m.monedas or {})), 140, 35)
  love.graphics.setColor(0.8, 0.8, 0.85)
  love.graphics.print(("total %d"):format(m:monedasTotal()), 140, 49, 0, 0.8)

  local lista = j.puedeBarrer and (j.espera or 0) <= 0
  love.graphics.setColor(lista and 0.95 or 0.4, lista and 0.2 or 0.4, lista and 0.7 or 0.45)
  love.graphics.rectangle("fill", 220, 52, 56, 4, 2)
  love.graphics.setColor(1, 1, 1, lista and 1 or 0.45)
  love.graphics.print("barrido", 220, 36)

  if (j.poder or 0) > 0 then
    love.graphics.setColor(1, 0.9, 0.1)
    love.graphics.rectangle("fill", 290, 52, 50 * j.poder / 8, 4, 2)
    love.graphics.print("rayo", 290, 36)
  end
  medidorViento(m)

  if m.jefe then
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", m.ancho - 275, 8, 260, 50, 8)
    love.graphics.setColor(1, 0.85, 0.4)
    love.graphics.print(m.jefe.vidas > 0 and "Rey de las esporas · pisa su cabeza" or "¡Jefe vencido! Busca el portal",
      m.ancho - 265, 15)
    for i = 1, 3 do corazon(m.ancho - 250 + (i - 1) * 28, 36, i <= m.jefe.vidas) end
  end

  love.graphics.setColor(1, 1, 1, 0.65)
  love.graphics.print("A-D / ← → mover · espacio: suelta y pulsa otra vez para doble salto · X/Shift barrido",
    14, H - 34)
  love.graphics.print("1-9 nivel · 0 nivel 10 · S/↓ entrar al portal · M sonido · R reinicia · Esc salir",
    14, H - 18)

  if m.consejo and (not m.consejoHasta or (m.t or 0) < m.consejoHasta) and not (m.gano or m.perdio) then
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 14, H - 82, 572, 44, 8)
    love.graphics.setColor(1, 0.9, 0.3)
    love.graphics.printf(m.consejo, 24, H - 72, 552, "left")
  end

  if m.gano or m.perdio then
    local ultimo = m.gano and m:ultimoNivel()
    love.graphics.setColor(0, 0, 0, 0.55)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), H)
    love.graphics.setColor(0.05, 0.05, 0.1, 0.9)
    love.graphics.rectangle("fill", 70, H / 2 - 70, 460, 140, 12)
    love.graphics.setColor(m.gano and 1 or 0.95, m.gano and 0.85 or 0.4, m.gano and 0.25 or 0.4)
    love.graphics.setFont(fuente(30))
    love.graphics.printf(m.gano and (ultimo and (m.nivel == 11 and "¡Secreto completado!" or "¡Diez niveles completos!") or "¡Meta alcanzada!") or "Sin vidas",
      70, H / 2 - 52, 460, "center")
    love.graphics.setFont(fuente(15))
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(
      m.gano and (ultimo and "Pulsa R para empezar de nuevo" or "Pasando al siguiente nivel…")
        or "Pulsa R para reintentar el nivel",
      70, H / 2 + 4, 460, "center")
    love.graphics.printf(("Monedas: %d/%d en este nivel · %d en total"):format(
      m:monedasNivel(), #(m.monedas or {}), m:monedasTotal()), 70, H / 2 + 34, 460, "center")
  end
  love.graphics.setFont(fuente(12))
end

function pintar.mundo(m)
  fondo(m)
  local tema = m.tema or TEMA_BASE

  -- Todo lo del mundo se dibuja desplazado por la cámara; el texto de ayuda no.
  love.graphics.push()
  love.graphics.translate(-math.floor(m.camaraX or 0), 0)

  -- Los pinchos van antes que el suelo: los que están escondidos quedan tapados por él.
  for _, h in ipairs(m.peligros or {}) do pincho(h) end

  -- Plataformas: relleno sólido con contorno oscuro y borde superior claro, para que
  -- se separen del fondo y se vea por dónde se puede pisar.
  for _, p in ipairs(m.plataformas) do
    if p.obstaculo then
      love.graphics.setColor(0.78, 0.42, 0.28)
    else
      color(tema.suelo)
    end
    love.graphics.rectangle("fill", p.x, p.y, p.w, p.h, 3)
    love.graphics.setColor(1, 1, 1, 0.3)
    love.graphics.rectangle("fill", p.x, p.y, p.w, 4, 2)
    love.graphics.setColor(0.05, 0.05, 0.1, 0.85)
    love.graphics.setLineWidth(3)
    love.graphics.rectangle("line", p.x, p.y, p.w, p.h, 3)
    love.graphics.setLineWidth(1)
  end

  if m.meta then meta(m) end
  portal(m)
  jefe(m)
  local ahora = love.timer.getTime()
  for _, c in ipairs(m.monedas or {}) do if not c.tomada then moneda(c, ahora) end end
  for _, c in ipairs(m.rayos or {}) do if not c.tomada then rayo(c, ahora) end end
  personaje(m)
  marcaDeInicio(m)

  love.graphics.pop()

  rachas(m)
  hud(m)
  love.graphics.setColor(1, 1, 1)
end

-- Cuánto está bajada la lista de requisitos, y cuánto se puede bajar.
pintar.scroll = 0
pintar.maxScroll = 0

--- La rueda del ratón mueve la lista. 40 px por muesca.
function pintar.rueda(dy)
  pintar.scroll = math.max(0, math.min(pintar.maxScroll, pintar.scroll - dy * 40))
end

function pintar.requisitos(R, copiado)
  local x, y, w = love.graphics.getWidth() - 360, 50, 346
  love.graphics.setColor(0, 0, 0, 0.72)
  love.graphics.rectangle("fill", x, y, w, love.graphics.getHeight() - y - 20, 8)

  love.graphics.setColor(0.65, 0.72, 0.85)
  if R.estado == "abriendo" then
    love.graphics.printf("Abriendo tu partida…", x + 14, y + 14, w - 28)
  elseif not R.run then
    love.graphics.printf(
      "Sin partida abierta.\n\nArranca con:\n  love . --run TU@CORREO --clave TU_CLAVE\n\n" ..
      "La clave te llegó al postular.", x + 14, y + 14, w - 28)
  else
    -- El reloj primero y grande: es el dato que gobierna todas las decisiones de
    -- la siguiente media hora.
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(R.sincronizado and R.reloj() or "--:--:--", x + 14, y + 12, w - 28)
    -- Lo que queda, al lado: el tiempo transcurrido informa, el que falta decide.
    local quedan = R.sincronizado and R.restante() or "preguntando al servidor"
    love.graphics.setColor(quedan == "se acabó" and 0.9 or 0.55,
                           quedan == "se acabó" and 0.45 or 0.62,
                           quedan == "se acabó" and 0.35 or 0.75)
    love.graphics.printf(("(%s)"):format(quedan), x + 90, y + 12, w - 28)
    love.graphics.setColor(0.55, 0.62, 0.75)
    love.graphics.printf(
      ("empezaste a las %s · tienes %d min%s"):format(
        R.horaInicio or "—", R.base,
        R.decision == "seguir" and (" + " .. R.prorroga) or ""),
      x + 14, y + 34, w - 28)
    love.graphics.printf(
      R.sincronizado and ("%s · quedan %d por llegar"):format(R.run, R.pendientes)
        or (R.run .. " · sincronizando…"),
      x + 14, y + 52, w - 28)
    -- La ayuda puede ocupar una línea o dos según el ancho de la ventana, así
    -- que se mide: con una altura fija, el primer requisito se montaba encima.
    local ayuda = "1-9 nivel · 0 nivel 10 · C copia todos · rueda baja · los tienes en REQUISITOS-RECIBIDOS.md"
    local fuente = love.graphics.getFont()
    local _, lineasAyuda = fuente:getWrap(ayuda, w - 28)
    love.graphics.setColor(0.45, 0.55, 0.7)
    love.graphics.printf(ayuda, x + 14, y + 66, w - 28)

    -- La lista crece hasta pasarse del panel: se recorta a su zona y se mueve
    -- con la rueda. Sin esto, los últimos requisitos se pintan fuera de la
    -- pantalla y no hay forma de leerlos.
    local arriba = y + 72 + fuente:getHeight() * #lineasAyuda + 8
    local abajo = love.graphics.getHeight() - 56
    love.graphics.setScissor(x, arriba, w, abajo - arriba)
    local dy = arriba + 6 - pintar.scroll
    for i, r in ipairs(R.lista) do
      -- El número delante es la tecla que lo copia: trabajar es mandarle uno al
      -- agente, no la lista entera.
      love.graphics.setColor(0.45, 0.62, 0.95)
      love.graphics.printf(tostring(i), x + 14, dy, 16)
      love.graphics.setColor(1, 1, 1)
      local titulo = ("[%s] %s"):format(r.id, r.titulo)
      local _, lineasTit = fuente:getWrap(titulo, w - 46)
      love.graphics.printf(titulo, x + 32, dy, w - 46)
      dy = dy + fuente:getHeight() * #lineasTit + 4
      love.graphics.setColor(0.6, 0.66, 0.78)
      local _, lineas = fuente:getWrap(r.cuerpo, w - 46)
      love.graphics.printf(r.cuerpo, x + 32, dy, w - 46)
      dy = dy + fuente:getHeight() * #lineas + 16
    end
    love.graphics.setScissor()

    -- Cuánto se puede bajar: lo que mide la lista menos lo que cabe.
    pintar.maxScroll = math.max(0, (dy + pintar.scroll) - abajo)
    if pintar.scroll > pintar.maxScroll then pintar.scroll = pintar.maxScroll end

    if pintar.maxScroll > 0 then
      love.graphics.setColor(0.45, 0.5, 0.62)
      if pintar.scroll > 0 then love.graphics.printf("▲", x + w - 30, arriba - 2, 20) end
      if pintar.scroll < pintar.maxScroll then love.graphics.printf("▼", x + w - 30, abajo - 16, 20) end
    end
  end

  -- El aviso de copiado va en medio de la pantalla, no en una esquina del panel:
  -- si no se ve, la tecla parece rota aunque haya funcionado.
  if copiado then
    local W, H = love.graphics.getWidth(), love.graphics.getHeight()
    love.graphics.setColor(0.1, 0.35, 0.2, 0.92)
    love.graphics.rectangle("fill", W / 2 - 190, H / 2 - 26, 380, 52, 8)
    love.graphics.setColor(0.6, 0.95, 0.7)
    love.graphics.printf(
      copiado == "todos" and "todos los requisitos, copiados"
        or ("copiado: " .. tostring(copiado)),
      W / 2 - 180, H / 2 - 8, 360, "center")
  end
  if R.run then
    love.graphics.setColor(0.4, 0.45, 0.55)
    love.graphics.printf("vía " .. (R.via or "?"), x + 14, love.graphics.getHeight() - 34, w - 28)
  end
  if R.error then
    love.graphics.setColor(0.9, 0.6, 0.3)
    love.graphics.printf("sin red: " .. R.error, x + 14, love.graphics.getHeight() - 60, w - 28)
  end
  love.graphics.setColor(1, 1, 1)
end

return pintar
