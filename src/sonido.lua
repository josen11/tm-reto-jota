--[[
  El sonido. Todo se genera por código (SoundData): sin ficheros de audio ni
  dependencias. El mundo no suena; solo anota sucesos en `mundo.eventos` y aquí se
  leen, se vacían y se reproducen. La música depende del nivel en curso.

  Si no hay dispositivo de audio, se desactiva en silencio y el juego sigue.
]]
local sonido = { silenciado = false, desactivado = false }

local RATE = 22050
local efectos, musica, actual = {}, {}, nil

local function datos(seg, f)
  local n = math.floor(seg * RATE)
  local sd = love.sound.newSoundData(n, RATE, 16, 1)
  for i = 0, n - 1 do
    local t = i / RATE
    sd:setSample(i, math.max(-1, math.min(1, f(t, i / n))))
  end
  return sd
end

local function onda(forma, fase)
  local x = fase % 1
  if forma == "cuadrada" then return x < 0.5 and 1 or -1 end
  if forma == "triangulo" then return 4 * math.abs(x - 0.5) - 1 end
  if forma == "sierra" then return 2 * x - 1 end
  return math.sin(2 * math.pi * x)
end

--- Un tono que baja o sube de `f0` a `f1`, con ataque corto y caída suave.
local function barrido(seg, f0, f1, vol, forma)
  local fase = 0
  return datos(seg, function (t, k)
    fase = fase + (f0 + (f1 - f0) * k) / RATE
    return onda(forma, fase) * vol * math.min(1, t * 200) * (1 - k) ^ 1.5
  end)
end

local function notas(lista, paso, vol, forma)
  local fase, total = 0, #lista * paso
  return datos(total, function (t)
    local i = math.min(#lista, math.floor(t / paso) + 1)
    local dentro = (t - (i - 1) * paso) / paso
    local f = lista[i]
    if f == 0 then return 0 end
    fase = fase + f / RATE
    return onda(forma, fase) * vol * math.min(1, dentro * 30) * (1 - dentro * 0.6)
  end)
end

local function crearEfectos()
  efectos.salto = barrido(0.14, 330, 700, 0.35, "cuadrada")
  efectos.vida = barrido(0.4, 420, 90, 0.4, "sierra")
  efectos.nivel = notas({ 520, 780 }, 0.07, 0.3, "triangulo")
  efectos.moneda = notas({ 988, 1319 }, 0.06, 0.3, "cuadrada")
  efectos.rayo = barrido(0.3, 300, 1400, 0.3, "sierra")
  efectos.golpeJefe = barrido(0.2, 180, 450, 0.35, "triangulo")
  efectos.jefeVencido = notas({ 392, 523, 659, 784 }, 0.12, 0.35, "triangulo")
  efectos.barrido = datos(0.2, function (t, k)
    return (math.random() * 2 - 1) * 0.3 * math.sin(math.pi * k) * (1 - k * 0.5)
  end)
  -- Fanfarria de la meta: arpegio ascendente y un acorde final.
  efectos.meta = notas({ 523, 659, 784, 1047, 784, 1047, 1319, 1319 }, 0.11, 0.38, "cuadrada")
end

-- Una melodía de ocho notas por nivel (Hz); 0 es silencio. Cambian escala y tempo.
local PISTAS = {
  { paso = 0.30, forma = "triangulo", notas = { 262, 330, 392, 330, 294, 349, 440, 349 } },
  { paso = 0.26, forma = "triangulo", notas = { 220, 262, 330, 262, 247, 294, 370, 294 } },
  { paso = 0.22, forma = "cuadrada", notas = { 196, 0, 233, 196, 175, 0, 220, 175 } },
  { paso = 0.20, forma = "triangulo", notas = { 330, 392, 494, 392, 330, 440, 523, 440 } },
}

local function pista(n)
  if not musica[n] then
    local p = PISTAS[(n - 1) % #PISTAS + 1]
    local lista = {}
    for _ = 1, 2 do for _, f in ipairs(p.notas) do lista[#lista + 1] = f end end
    local fuente = love.audio.newSource(notas(lista, p.paso, p.forma == "cuadrada" and 0.12 or 0.22, p.forma), "static")
    fuente:setLooping(true)
    fuente:setVolume(0.5)
    musica[n] = fuente
  end
  return musica[n]
end

local function tocar(nombre)
  local sd = efectos[nombre]
  if not sd then return end
  local fuente = love.audio.newSource(sd, "static")
  fuente:setVolume(0.7)
  fuente:play()
end

function sonido.silenciar()
  sonido.silenciado = not sonido.silenciado
  if sonido.silenciado then
    if actual then pcall(function () musica[actual]:pause() end) end
  elseif actual then
    pcall(function () musica[actual]:play() end)
  end
  return sonido.silenciado
end

--- Se llama cada cuadro con el mundo: reproduce los sucesos y cambia la música de nivel.
function sonido.procesar(m)
  if sonido.desactivado then m.eventos = m.eventos or {}; return end
  local ok, err = pcall(function ()
    if not next(efectos) then crearEfectos() end
    local ev = m.eventos or {}
    for i = 1, #ev do
      if not sonido.silenciado then
        if ev[i] == "meta" and actual then musica[actual]:stop() end
        tocar(ev[i])
      end
    end
    for i = #ev, 1, -1 do ev[i] = nil end

    if m.nivel ~= actual or (not m.gano and actual and not sonido.silenciado
        and not musica[actual]:isPlaying()) then
      if actual then musica[actual]:stop() end
      actual = m.nivel
      if not sonido.silenciado then pista(actual):play() end
    end
  end)
  if not ok then sonido.desactivado = true; sonido.error = tostring(err) end
end

--- Para las pruebas: los efectos y la música se generan sin error y no están vacíos.
function sonido.comprobar()
  crearEfectos()
  for nombre, sd in pairs(efectos) do
    assert(sd:getSampleCount() > 0, "efecto vacío: " .. nombre)
  end
  for n = 1, #PISTAS do
    local p = PISTAS[n]
    assert(notas(p.notas, p.paso, 0.2, p.forma):getSampleCount() > 0, "pista vacía " .. n)
  end
  return true
end

return sonido
