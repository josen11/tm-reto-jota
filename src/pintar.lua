-- Lo que se ve. Nada de lógica aquí: si una decisión del juego acaba en este
-- fichero, deja de poder probarse sin abrir una ventana.
local pintar = {}

local TEMA_BASE = {
  cielo = { { 0.07, 0.08, 0.11 }, { 0.12, 0.14, 0.2 } },
  sol = { 0.9, 0.9, 0.9 }, colinas = { 0.15, 0.17, 0.22 }, suelo = { 0.18, 0.21, 0.27 },
}

local function color(c, a) love.graphics.setColor(c[1], c[2], c[3], a or 1) end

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

  color(tema.colinas)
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
  love.graphics.setColor(1, 0.9, 0.3, 0.25)
  love.graphics.circle("fill", cx, cy, R + 14)
  love.graphics.setColor(1, 0.8, 0.15)
  estrella(cx, cy, R, R * 0.45)
  love.graphics.setColor(1, 0.95, 0.6)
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

function pintar.mundo(m)
  fondo(m)
  local tema = m.tema or TEMA_BASE

  -- Todo lo del mundo se dibuja desplazado por la cámara; el texto de ayuda no.
  love.graphics.push()
  love.graphics.translate(-math.floor(m.camaraX or 0), 0)

  -- Los pinchos van antes que el suelo: los que están escondidos quedan tapados por él.
  for _, h in ipairs(m.peligros or {}) do pincho(h) end

  for _, p in ipairs(m.plataformas) do
    if p.obstaculo then
      love.graphics.setColor(0.78, 0.42, 0.28)
    else
      color(tema.suelo)
    end
    love.graphics.rectangle("fill", p.x, p.y, p.w, p.h, 3)
    love.graphics.setColor(1, 1, 1, 0.22)
    love.graphics.rectangle("fill", p.x, p.y, p.w, 4, 2)
  end

  if m.meta then meta(m) end

  local j = m.jugador
  love.graphics.setColor(0.2, 0.45, 0.95)
  love.graphics.rectangle("fill", j.x, j.y, j.w, j.h, 4)
  love.graphics.setColor(1, 1, 1)
  love.graphics.rectangle("fill", j.x + j.w - 14, j.y + 8, 5, 6)
  love.graphics.rectangle("fill", j.x + j.w - 22, j.y + 8, 5, 6)

  love.graphics.pop()

  -- El HUD: sobre una franja oscura para que se lea con cualquier fondo.
  love.graphics.setColor(0, 0, 0, 0.45)
  love.graphics.rectangle("fill", 0, 0, 600, 56)
  love.graphics.setColor(1, 1, 1)
  love.graphics.print(
    "flechas o A/D · espacio salta · R reinicia · E entrega ya · TAB panel", 14, 8)
  love.graphics.print(m.nombre or "", 14, 28)
  for i = 1, 3 do corazon(430 + (i - 1) * 30, 36, i <= (m.vidas or 0)) end
  if m.viento and m.viento ~= 0 then
    love.graphics.setColor(0.7, 0.9, 1)
    love.graphics.print("viento " .. (m.viento > 0 and ">>>" or "<<<"), 520, 28)
  end

  if m.gano or m.perdio then
    love.graphics.setColor(0, 0, 0, 0.55)
    love.graphics.rectangle("fill", 14, 68, 380, 30, 6)
    love.graphics.setColor(m.gano and 1 or 0.95, m.gano and 0.85 or 0.45, m.gano and 0.25 or 0.4)
    love.graphics.print(m.gano and "¡Meta alcanzada! R para el siguiente nivel"
      or "Sin vidas. R para reintentar el nivel", 24, 76)
  end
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
    local ayuda = "1-9 copia uno · C todos · rueda baja · los tienes en REQUISITOS-RECIBIDOS.md"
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
