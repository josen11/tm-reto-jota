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

local GRAVEDAD = 1800      -- px/s²
local VELOCIDAD = 260      -- px/s en horizontal
local IMPULSO = 620        -- px/s al saltar

--- Un mundo nuevo: suelo con huecos, plataformas, bloques y una meta al final.
--- `ancho` y `alto` son los de la vista; el mundo es más largo (`anchoMundo`).
function motor.nuevo(ancho, alto)
  local m = setmetatable({}, motor)
  m.ancho, m.alto = ancho or 960, alto or 540
  m.anchoMundo = 3300
  m.jugador = { x = 80, y = 100, vx = 0, vy = 0, w = 28, h = 36, enSuelo = false }

  local suelo = m.alto - 40
  local function bloque(x, w, h)
    return { x = x, y = suelo - h, w = w, h = h, obstaculo = true }
  end

  m.plataformas = {
    { x = 0, y = suelo, w = 1000, h = 40 },   -- el suelo, tramo 1
    -- Cada escalón sube 90 px: el salto llega a unos 107 (IMPULSO² / 2·GRAVEDAD),
    -- así que con más de eso la plataforma se ve pero no se alcanza.
    { x = 220, y = m.alto - 130, w = 180, h = 18 },
    { x = 480, y = m.alto - 220, w = 200, h = 18 },
    bloque(760, 40, 50),
    -- Hueco de 140 px (1000–1140): el salto cubre unos 179.
    { x = 1140, y = suelo, w = 960, h = 40 }, -- tramo 2
    bloque(1400, 40, 60),
    bloque(1650, 40, 80),
    { x = 1800, y = m.alto - 130, w = 160, h = 18 },
    -- Segundo hueco (2100–2240).
    { x = 2240, y = suelo, w = 1060, h = 40 }, -- tramo 3
    bloque(2500, 40, 50),
    bloque(2760, 40, 80),
  }
  -- Todos los obstáculos miden como máximo 80 px: el salto sube ~107.
  m.meta = { x = 3100, y = suelo - 90, w = 24, h = 90 }
  m.gano = false
  m.camaraX = 0
  m.inicio = { x = m.jugador.x, y = m.jugador.y }
  return m
end

local function solapan(a, b)
  return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end

--- La cámara sigue al personaje por la izquierda de la vista (el panel de
--- requisitos tapa la derecha), y no se sale por el inicio del mundo.
local function seguir(self)
  self.camaraX = math.max(0, self.jugador.x - self.ancho * 0.35)
end

--- Un paso de simulación. `entrada` es { izquierda, derecha, saltar }.
function motor:actualizar(dt, entrada)
  local j = self.jugador
  entrada = entrada or {}

  -- Con la meta alcanzada el nivel queda parado hasta reiniciar con R.
  if self.gano then return self end

  j.vx = 0
  if entrada.izquierda then j.vx = -VELOCIDAD end
  if entrada.derecha then j.vx = VELOCIDAD end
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

  -- Si se cae del mundo, vuelve a empezar.
  if j.y > self.alto + 200 then self:reiniciar() end

  if solapan(j, self.meta) then self.gano = true end
  seguir(self)

  return self
end

function motor:reiniciar()
  local j = self.jugador
  j.x, j.y, j.vx, j.vy, j.enSuelo = self.inicio.x, self.inicio.y, 0, 0, false
  self.gano = false
  seguir(self)
end

return motor
