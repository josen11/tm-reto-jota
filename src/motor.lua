--[[
  El motor del juego: física, colisiones y estado. **Lua puro**.

  Aquí no se llama a `love.*` a propósito. Todo lo que decide qué pasa vive en
  este fichero, y por eso se puede probar sin abrir una ventana: `love . --test`
  corre los tests contra este módulo en medio segundo.

  Lo que pinta está en `pintar.lua`. Si te ves llamando a love.graphics desde
  aquí, casi seguro que la lógica se está mezclando con el dibujo.
]]

local motor = {}
motor.__index = motor

local niveles = require("src.niveles")

local GRAVEDAD = 1800      -- px/s²
local VELOCIDAD = 260      -- px/s en horizontal
local IMPULSO = 620        -- px/s al saltar
local VIDAS = 3
local ALTO_REF = 540       -- el alto para el que están escritos los niveles

--- Un mundo nuevo, con el nivel `nivel` (el 1 por defecto) leído de `src/niveles/`.
--- `ancho` y `alto` son los de la vista; el mundo es más largo (`anchoMundo`).
function motor.nuevo(ancho, alto, nivel)
  local m = setmetatable({}, motor)
  m.ancho, m.alto = ancho or 960, alto or 540
  m.jugador = { x = 80, y = 100, vx = 0, vy = 0, w = 28, h = 36, enSuelo = false }
  -- Los pinchos hacen daño; los tests lo apagan para comprobar solo el recorrido.
  m.peligrosActivos = true
  m:cargarNivel(nivel or 1)
  return m
end

--- Copia el nivel `n` de los datos al mundo y deja la partida en su inicio.
function motor:cargarNivel(n)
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
  self.vientoCfg, self.viento = d.viento, 0
  self.inicio = { x = d.inicio.x, y = d.inicio.y + dy }

  self.t = 0
  self.vidas = VIDAS
  self.gano, self.perdio = false, false
  self:recolocar()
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

--- El viento de este instante: `fuerza` hacia un lado y luego hacia el otro.
local function vientoEn(cfg, t)
  if not cfg then return 0 end
  return math.sin(2 * math.pi * t / cfg.periodo) >= 0 and cfg.fuerza or -cfg.fuerza
end

--- Lo que de verdad hiere: un poco menos que el dibujo, para no castigar por rozar.
local function golpea(j, h)
  return solapan(j, { x = h.x + 4, y = h.y + 6, w = h.w - 8, h = h.h - 12 })
end

function motor:recolocar()
  local j = self.jugador
  j.x, j.y, j.vx, j.vy, j.enSuelo = self.inicio.x, self.inicio.y, 0, 0, false
  seguir(self)
end

--- Quita una vida y devuelve al personaje al inicio; sin vidas, el nivel se para.
function motor:perderVida()
  self.vidas = self.vidas - 1
  if self.vidas <= 0 then self.perdio = true end
  self:recolocar()
end

--- Un paso de simulación. `entrada` es { izquierda, derecha, saltar }.
function motor:actualizar(dt, entrada)
  local j = self.jugador
  entrada = entrada or {}

  -- Con la meta alcanzada o sin vidas el nivel queda parado hasta pulsar R.
  if self.gano or self.perdio then return self end

  self.t = self.t + dt
  self.viento = vientoEn(self.vientoCfg, self.t)
  for _, h in ipairs(self.peligros) do
    h.y = h.y0 + desplazamiento(h.mueve, self.t)
  end

  j.vx = 0
  if entrada.izquierda then j.vx = -VELOCIDAD end
  if entrada.derecha then j.vx = VELOCIDAD end
  j.vx = j.vx + self.viento
  if entrada.saltar and j.enSuelo then
    j.vy = -IMPULSO
    j.enSuelo = false
  end

  j.vy = j.vy + GRAVEDAD * dt

  -- Se mueve un eje cada vez: así una colisión en X no se come la de Y, que es
  -- de donde salen los bugs de atravesar esquinas.
  j.x = j.x + j.vx * dt
  for _, p in ipairs(self.plataformas) do
    if solapan(j, p) then
      if j.vx > 0 then j.x = p.x - j.w elseif j.vx < 0 then j.x = p.x + p.w end
    end
  end

  j.y = j.y + j.vy * dt
  j.enSuelo = false
  for _, p in ipairs(self.plataformas) do
    if solapan(j, p) then
      if j.vy > 0 then
        j.y = p.y - j.h
        j.vy = 0
        j.enSuelo = true
      elseif j.vy < 0 then
        j.y = p.y + p.h
        j.vy = 0
      end
    end
  end

  -- No se sale del mundo por los lados.
  if j.x < 0 then j.x = 0 end
  if j.x + j.w > self.anchoMundo then j.x = self.anchoMundo - j.w end

  -- Caerse por un hueco o tocar un pincho cuesta una vida.
  if j.y > self.alto + 200 then self:perderVida(); return self end
  if self.peligrosActivos then
    for _, h in ipairs(self.peligros) do
      if golpea(j, h) then self:perderVida(); return self end
    end
  end

  if solapan(j, self.meta) then self.gano = true end
  seguir(self)

  return self
end

--- R: reinicia el nivel con las tres vidas. Tras ganar, pasa al siguiente (y
--- tras el último vuelve al primero).
function motor:reiniciar()
  local n = self.nivel
  if self.gano then n = n % #niveles + 1 end
  self:cargarNivel(n)
end

return motor
