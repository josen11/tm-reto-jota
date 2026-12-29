--[[
  El mundo del juego: física, colisiones y estado. **Lua puro**.

  Aquí no se llama a `love.*` a propósito. Todo lo que decide qué pasa vive en
  este fichero, y por eso se puede probar sin abrir una ventana: `love . --test`
  corre los tests contra este módulo en medio segundo.

  Lo que pinta está en `pintar.lua`. Si te ves llamando a love.graphics desde
  aquí, casi seguro que la lógica se está mezclando con el dibujo.
]]

local mundo = {}
mundo.__index = mundo

local niveles = require("src.niveles")

local GRAVEDAD = 1800      -- px/s²
local VELOCIDAD = 260      -- px/s en horizontal
local IMPULSO = 620        -- px/s al saltar
local VIDAS = 3
local ALTO_REF = 540       -- el alto para el que están escritos los niveles
local PAUSA_META = 1.5     -- segundos que se ve la meta antes de pasar de nivel
local VEL_BARRIDO = 650    -- px/s durante el barrido
local DUR_BARRIDO = 0.2    -- s que dura; recorre ~130 px
local ESPERA_BARRIDO = 0.5 -- s hasta poder repetirlo, y solo tras volver a pisar suelo
local ANCHO, ALTO = 28, 36 -- tamaño normal del personaje
local PODER_DUR = 8        -- s que dura el rayo
local PODER_VEL = 1.35     -- multiplica la velocidad con el rayo
local PODER_TAM = 1.25     -- y el tamaño
local RADIO_ITEM = 11      -- las monedas y los rayos son cajas de 22 px
local TOQUE_DOBLE = 0.25   -- s entre dos toques de la misma dirección para el barrido

--- Anota un suceso (salto, barrido, vida, meta, nivel) para quien quiera oírlo.
--- El mundo no suena: `src/sonido.lua` lee y vacía esta lista.
function mundo:emitir(evento)
  local e = self.eventos
  if #e < 32 then e[#e + 1] = evento end
end

--- Un mundo nuevo, con el nivel `nivel` (el 1 por defecto) leído de `src/niveles/`.
--- `ancho` y `alto` son los de la vista; el mundo es más largo (`anchoMundo`).
function mundo.nuevo(ancho, alto, nivel)
  local m = setmetatable({}, mundo)
  m.ancho, m.alto = ancho or 960, alto or 540
  m.eventos = {}
  -- Lo que llevas recogido por nivel y las veces que has muerto; sobreviven a morir
  -- (R-25) y solo se reinician al repetir el nivel.
  m.hist, m.muertes = {}, 0
  m.jugador = { x = 80, y = 100, vx = 0, vy = 0, w = ANCHO, h = ALTO, enSuelo = false, mirando = 1,
                barrido = 0, espera = 0, puedeBarrer = true, poder = 0, grande = false }
  -- Los pinchos hacen daño; los tests lo apagan para comprobar solo el recorrido.
  m.peligrosActivos = true
  m:cargarNivel(nivel or 1)
  return m
end

--- Copia el nivel `n` de los datos al mundo y deja la partida en su inicio.
function mundo:cargarNivel(n)
  local d = assert(niveles[n], "no existe el nivel " .. tostring(n))
  local dy = self.alto - ALTO_REF
  self.nivel, self.nombre, self.tema = n, d.nombre, d.tema
  self.anchoMundo = d.anchoMundo

  self.plataformas = {}
  for _, p in ipairs(d.plataformas) do
    self.plataformas[#self.plataformas + 1] =
      { x = p.x, y = p.y + dy, w = p.w, h = p.h, obstaculo = p.obstaculo }
  end
  -- Los peligros guardan su `y0` de reposo; `y` se recalcula cada paso.
  self.peligros = {}
  for _, p in ipairs(d.peligros or {}) do
    self.peligros[#self.peligros + 1] =
      { x = p.x, y0 = p.y + dy, y = p.y + dy, w = p.w, h = p.h, mueve = p.mueve }
  end
  self.meta = { x = d.meta.x, y = d.meta.y + dy, w = d.meta.w, h = d.meta.h }
  self.jefe = nil
  if d.jefe then
    local b = d.jefe
    self.jefe = {
      x = b.x, y = b.y + dy, w = b.w, h = b.h, vidas = 3, inmune = 0,
      minX = b.minX, maxX = b.maxX, velocidad = b.velocidad, dir = -1,
    }
  end
  self.portal = d.portal and {
    x = d.portal.x, y = d.portal.y + dy, w = d.portal.w, h = d.portal.h,
    destino = d.portal.destino,
  } or nil
  self.monedas, self.rayos = {}, {}
  for _, c in ipairs(d.monedas or {}) do
    self.monedas[#self.monedas + 1] = { x = c.x - RADIO_ITEM, y = c.y + dy - RADIO_ITEM, w = 2 * RADIO_ITEM, h = 2 * RADIO_ITEM, tomada = false }
  end
  for _, c in ipairs(d.rayos or {}) do
    self.rayos[#self.rayos + 1] = { x = c.x - RADIO_ITEM, y = c.y + dy - RADIO_ITEM, w = 2 * RADIO_ITEM, h = 2 * RADIO_ITEM, tomada = false }
  end
  self.hist[n] = 0
  self.vientoCfg = d.viento
  self.consejo, self.consejoHasta = d.consejo, d.consejoHasta
  self.inicio = { x = d.inicio.x, y = d.inicio.y + dy }

  self.t, self.tgano = 0, 0
  self.viento, self.vientoRestante = self.vientoEn(self.vientoCfg, 0)
  self.vidas = VIDAS
  self.gano, self.perdio = false, false
  self:recolocar()
  self:emitir("nivel")
end

local function solapan(a, b)
  return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end

--- La cámara sigue al personaje por la izquierda de la vista (el panel de
--- requisitos tapa la derecha), y no se sale por el inicio del mundo.
local function seguir(self)
  self.camaraX = math.max(0, self.jugador.x - self.ancho * 0.35)
end

--- Cuánto se ha desplazado un peligro respecto a su reposo: 0 y `amp`, en ciclos.
local function desplazamiento(mueve, t)
  if not mueve then return 0 end
  local ciclo = t / mueve.periodo + (mueve.fase or 0)
  return mueve.amp * (1 - math.cos(2 * math.pi * ciclo)) / 2
end

--- El viento de este instante y los segundos que faltan para que cambie. Como en
--- Gunbound: cada `cambio` segundos pasa al siguiente valor de la lista (fuerza y
--- sentido), y al acabar la lista da la vuelta. Es determinista, así que se prueba.
function mundo.vientoEn(cfg, t)
  if not cfg then return 0, 0 end
  local i = math.floor(t / cfg.cambio)
  return cfg.valores[i % #cfg.valores + 1], cfg.cambio - (t - i * cfg.cambio)
end

--- Lo que de verdad hiere: un poco menos que el dibujo, para no castigar por rozar.
local function golpea(j, h)
  return solapan(j, { x = h.x + 4, y = h.y + 6, w = h.w - 8, h = h.h - 12 })
end

function mundo:recolocar()
  local j = self.jugador
  j.x, j.y, j.vx, j.vy, j.enSuelo = self.inicio.x, self.inicio.y, 0, 0, false
  j.barrido, j.espera, j.puedeBarrer = 0, 0, true
  j.poder, j.grande, j.w, j.h = 0, false, ANCHO, ALTO
  j.dirPrev, j.ultimoToque = 0, nil
  j.saltos, j.saltoPrev = 1, false
  seguir(self)
end

--- Monedas recogidas en el nivel actual y en total (no bajan al morir).
function mundo:monedasNivel() return self.hist[self.nivel] or 0 end
function mundo:monedasTotal()
  local s = 0
  for _, n in pairs(self.hist) do s = s + n end
  return s
end

--- Quita una vida y devuelve al personaje al inicio; sin vidas, el nivel se para.
--- Las monedas ya recogidas se quedan recogidas.
function mundo:perderVida()
  self.vidas = self.vidas - 1
  self.muertes = self.muertes + 1
  if self.vidas <= 0 then self.perdio = true end
  self:emitir("vida")
  self:recolocar()
end

function mundo:ultimoNivel()
  return not niveles[self.nivel + 1] or niveles[self.nivel + 1].oculto == true
end

--- Un paso de simulación. `entrada` es { izquierda, derecha, saltar, barrido, entrar }.
function mundo:actualizar(dt, entrada)
  local j = self.jugador
  entrada = entrada or {}

  -- Con la meta alcanzada se ve un momento y se pasa al siguiente nivel; tras el
  -- último, o sin vidas, el nivel queda parado hasta pulsar R.
  if self.gano then
    self.tgano = self.tgano + dt
    if self.tgano >= PAUSA_META and not self:ultimoNivel() then self:cargarNivel(self.nivel + 1) end
    return self
  end
  if self.perdio then return self end

  self.t = self.t + dt
  self.viento, self.vientoRestante = self.vientoEn(self.vientoCfg, self.t)
  for _, h in ipairs(self.peligros) do
    h.y = h.y0 + desplazamiento(h.mueve, self.t)
  end
  local b = self.jefe
  if b and b.vidas > 0 then
    b.inmune = math.max(0, b.inmune - dt)
    b.x = b.x + b.dir * b.velocidad * dt
    if b.x <= b.minX then b.x, b.dir = b.minX, 1 end
    if b.x >= b.maxX then b.x, b.dir = b.maxX, -1 end
  end

  -- El rayo: más rápido y más grande mientras dura. Al crecer o encoger se
  -- conservan los pies. Crecer espera a que haya hueco: sin esto el personaje
  -- podía quedar incrustado en un bloque o en una plataforma baja.
  j.poder = math.max(0, j.poder - dt)
  local grande = j.poder > 0
  if grande ~= j.grande then
    local w1, h1 = ANCHO * (grande and PODER_TAM or 1), ALTO * (grande and PODER_TAM or 1)
    local caja = { x = j.x, y = j.y + j.h - h1, w = w1, h = h1 }
    local libre = true
    if grande then
      for _, p in ipairs(self.plataformas) do
        if solapan(caja, p) then libre = false; break end
      end
    end
    if libre then
      j.grande, j.y, j.w, j.h = grande, caja.y, w1, h1
    end
  end
  local k = j.grande and PODER_VEL or 1

  j.vx = 0
  if entrada.izquierda then j.vx = -VELOCIDAD * k; j.mirando = -1 end
  if entrada.derecha then j.vx = VELOCIDAD * k; j.mirando = 1 end
  j.vx = j.vx + self.viento
  if j.enSuelo then j.saltos = 0 end
  if entrada.saltar and not j.saltoPrev and j.saltos < 2 then
    j.vy = -IMPULSO
    j.enSuelo = false
    j.saltos = j.saltos + 1
    j.barrido = 0
    self:emitir("salto")
  end
  j.saltoPrev = entrada.saltar == true

  -- Barrido: un impulso horizontal corto hacia donde mira, sin gravedad mientras
  -- dura. Se lanza con X o Shift, o tocando dos veces seguidas la misma dirección.
  -- Se recarga al pisar suelo, así que es uno por salto.
  local dir = entrada.derecha and 1 or (entrada.izquierda and -1 or 0)
  local doble = false
  if dir ~= 0 and dir ~= j.dirPrev then
    local u = j.ultimoToque
    doble = u ~= nil and u.dir == dir and self.t - u.t <= TOQUE_DOBLE
    j.ultimoToque = { dir = dir, t = self.t }
  end
  j.dirPrev = dir
  if j.enSuelo and j.espera <= 0 then j.puedeBarrer = true end
  j.espera = math.max(0, j.espera - dt)
  if (entrada.barrido or doble) and j.puedeBarrer and j.barrido <= 0 then
    j.barrido, j.puedeBarrer, j.espera = DUR_BARRIDO, false, ESPERA_BARRIDO
    self:emitir("barrido")
  end
  if j.barrido > 0 then
    j.barrido = j.barrido - dt
    j.vx = j.mirando * VEL_BARRIDO + self.viento
    j.vy = 0
  else
    j.vy = j.vy + GRAVEDAD * dt
  end

  -- Se mueve un eje cada vez: así una colisión en X no se come la de Y, que es
  -- de donde salen los bugs de atravesar esquinas.
  j.x = j.x + j.vx * dt
  for _, p in ipairs(self.plataformas) do
    if solapan(j, p) then
      if j.vx > 0 then j.x = p.x - j.w elseif j.vx < 0 then j.x = p.x + p.w end
    end
  end

  local piesAntes = j.y + j.h
  j.y = j.y + j.vy * dt
  j.enSuelo = false
  for _, p in ipairs(self.plataformas) do
    if solapan(j, p) then
      if j.vy > 0 then
        j.y = p.y - j.h
        j.vy = 0
        j.enSuelo = true
        j.saltos = 0
      elseif j.vy < 0 then
        j.y = p.y + p.h
        j.vy = 0
      end
    end
  end

  if not j.enSuelo and j.saltos == 0 then j.saltos = 1 end

  -- No se sale del mundo por los lados.
  if j.x < 0 then j.x = 0 end
  if j.x + j.w > self.anchoMundo then j.x = self.anchoMundo - j.w end

  -- Caerse por un hueco o tocar un pincho cuesta una vida. Con el rayo activo los
  -- pinchos no hacen daño (caerse por un hueco sí).
  if j.y > self.alto + 200 then self:perderVida(); return self end
  if self.peligrosActivos and j.poder <= 0 then
    for _, h in ipairs(self.peligros) do
      if golpea(j, h) then self:perderVida(); return self end
    end
  end
  if b and b.vidas > 0 and solapan(j, b) then
    if j.vy > 0 and piesAntes <= b.y + 8 then
      if b.inmune <= 0 then
        b.vidas, b.inmune = b.vidas - 1, 0.8
        self:emitir("golpeJefe")
        if b.vidas == 0 then
          self.secretoDesbloqueado = true
          self:emitir("jefeVencido")
        end
      end
      j.y, j.vy, j.barrido, j.saltos = b.y - j.h, -IMPULSO, 0, 1
    elseif self.peligrosActivos and j.poder <= 0 then
      self:perderVida()
      return self
    end
  end

  -- Monedas y rayos: se recogen al tocarlos.
  for _, c in ipairs(self.monedas) do
    if not c.tomada and solapan(j, c) then
      c.tomada = true
      self.hist[self.nivel] = (self.hist[self.nivel] or 0) + 1
      self:emitir("moneda")
    end
  end
  for _, c in ipairs(self.rayos) do
    if not c.tomada and solapan(j, c) then
      c.tomada, j.poder = true, PODER_DUR
      self:emitir("rayo")
    end
  end

  local metaAbierta = not b or b.vidas == 0
  if self.portal and metaAbierta and self.secretoDesbloqueado and entrada.entrar
      and solapan(j, self.portal) then
    self:cargarNivel(self.portal.destino)
    return self
  end
  if metaAbierta and solapan(j, self.meta) then self.gano = true; self:emitir("meta") end
  seguir(self)

  return self
end

--- Salta directamente al nivel `n` (con sus tres vidas). Devuelve false si no existe.
function mundo:irANivel(n)
  if not niveles[n] or (niveles[n].oculto and not self.secretoDesbloqueado) then return false end
  self:cargarNivel(n)
  return true
end

--- R: reinicia el nivel con las tres vidas. Tras ganar, pasa al siguiente (y
--- tras el último vuelve al primero).
function mundo:reiniciar()
  local n = self.nivel
  if self.gano then n = self:ultimoNivel() and 1 or n + 1 end
  self:cargarNivel(n)
end

return mundo
