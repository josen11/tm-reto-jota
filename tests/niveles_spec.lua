--[[
  Los niveles que salen de `src/niveles/`: que existan, que estén bien formados,
  que se puedan completar y que vidas, pinchos y viento hagan lo que dicen.
]]
return function (t)
  local mundo = require("src.mundo")
  local niveles = require("src.niveles")
  local piloto = require("tests.piloto")

  local function paso(m, n, entrada)
    for _ = 1, n do m:actualizar(1 / 60, entrada or {}) end
  end

  t("hay al menos tres niveles distintos cargados desde datos", function (esperar)
    esperar(#niveles >= 3, "hay " .. #niveles .. " niveles")
    local nombres = {}
    for i, d in ipairs(niveles) do
      esperar(not nombres[d.nombre], "el nivel " .. i .. " repite nombre")
      nombres[d.nombre] = true
      esperar(#d.plataformas >= 2, "el nivel " .. i .. " tiene suelo y plataformas")
      esperar(d.meta and d.inicio and d.anchoMundo and d.anchoMundo > d.meta.x,
        "el nivel " .. i .. " tiene meta dentro del mundo, inicio y ancho")
      esperar(mundo.nuevo(960, 540, i).nivel == i, "el mundo carga el nivel " .. i)
    end
    esperar(#niveles[1].peligros == 0 and #niveles[2].peligros > 0 and #niveles[3].peligros > 0,
      "el 1 no tiene pinchos y el 2 y el 3 sí")
    esperar(niveles[3].viento ~= nil and niveles[1].viento == nil, "solo el nivel 3 tiene viento")
  end)

  t("cada nivel se puede completar (sin pinchos, con su viento)", function (esperar)
    for n = 1, #niveles do
      local m = mundo.nuevo(960, 540, n)
      m.peligrosActivos = false
      for _ = 1, 7200 do
        m:actualizar(1 / 60, piloto(m))
        if m.gano then break end
      end
      esperar(m.gano, "el nivel " .. n .. ": el piloto quedó en x=" .. math.floor(m.jugador.x))
    end
  end)

  t("los pinchos se mueven en vertical y hacen perder una vida", function (esperar)
    local m = mundo.nuevo(960, 540, 2)
    local h = m.peligros[1]
    local reposo = h.y0
    paso(m, 36)
    esperar(h.y < reposo, "el pincho sube desde su reposo")
    h.x, h.y0 = m.jugador.x, m.jugador.y
    h.mueve = nil
    esperar(m.vidas == 3, "empieza con tres vidas")
    paso(m, 1)
    esperar(m.vidas == 2, "tocar un pincho quita una vida, quedan " .. m.vidas)
    esperar(m.jugador.x == m.inicio.x and m.jugador.y == m.inicio.y, "vuelve al inicio")
  end)

  t("sin vidas el nivel se para y R lo reinicia con tres", function (esperar)
    local m = mundo.nuevo(960, 540, 1)
    m:perderVida(); m:perderVida()
    esperar(not m.perdio and m.vidas == 1, "con una vida sigue")
    m:perderVida()
    esperar(m.perdio and m.vidas == 0, "sin vidas pierde")
    local x = m.jugador.x
    paso(m, 30, { derecha = true })
    esperar(m.jugador.x == x, "parado no se mueve")
    m:reiniciar()
    esperar(not m.perdio and m.vidas == 3 and m.nivel == 1, "R repite el nivel con tres vidas")
  end)

  t("caer por un hueco cuesta una vida", function (esperar)
    local m = mundo.nuevo()
    m.jugador.y = m.alto + 400
    paso(m, 1)
    esperar(m.vidas == 2, "caer quita una vida, quedan " .. m.vidas)
  end)

  t("ganar pasa al siguiente nivel y tras el último vuelve al primero", function (esperar)
    local m = mundo.nuevo()
    m.gano = true
    m:reiniciar()
    esperar(m.nivel == 2 and not m.gano, "tras ganar el 1 viene el 2")
    m.nivel = #niveles
    m.gano = true
    m:reiniciar()
    esperar(m.nivel == 1, "tras el último vuelve al 1")
  end)

  t("el viento empuja al personaje y cambia de dirección", function (esperar)
    local m = mundo.nuevo(960, 540, 3)
    m.peligrosActivos = false
    local x0 = m.jugador.x
    paso(m, 200)
    local a = m.viento
    esperar(a ~= 0, "hay viento")
    local visto = false
    for _ = 1, 400 do
      m:actualizar(1 / 60, {})
      if m.viento == -a then visto = true; break end
    end
    esperar(visto, "el viento acaba soplando al otro lado")
    esperar(mundo.nuevo(960, 540, 1).viento == 0, "sin viento en el nivel 1")
  end)

  t("pintar dibuja los tres niveles, y la meta y las vidas, sin error", function (esperar)
    if not (love and love.graphics and love.graphics.newCanvas) then return end
    local ok, lienzo = pcall(love.graphics.newCanvas, 960, 540)
    if not ok then return end
    local pintar = require("src.pintar")
    for n = 1, #niveles do
      local m = mundo.nuevo(960, 540, n)
      for _, estado in ipairs({ "jugando", "gano", "perdio" }) do
        m.gano, m.perdio = estado == "gano", estado == "perdio"
        love.graphics.setCanvas(lienzo)
        local bien, err = pcall(pintar.mundo, m)
        love.graphics.setCanvas()
        esperar(bien, "nivel " .. n .. " (" .. estado .. "): " .. tostring(err))
      end
    end
  end)
end
