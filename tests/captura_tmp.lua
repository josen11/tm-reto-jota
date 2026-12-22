return function (t)
  t("captura temporal", function (esperar)
    local mundo = require("src.mundo")
    local pintar = require("src.pintar")
    local lienzo = love.graphics.newCanvas(960, 540)
    local function foto(nombre, m)
      love.graphics.setCanvas(lienzo); love.graphics.clear()
      pintar.mundo(m)
      love.graphics.setCanvas()
      lienzo:newImageData():encode("png", nombre)
    end
    local a = mundo.nuevo(960, 540, 3)
    a.peligrosActivos = false
    for _ = 1, 90 do a:actualizar(1 / 60, { derecha = true }) end
    a.monedas[1].tomada = true; a.hist[3] = 1
    a.jugador.poder = 5
    foto("hud1.png", a)
    local b = mundo.nuevo(960, 540, 3)
    b.perdio = true; b.vidas = 0
    foto("hud2.png", b)
    esperar(true)
  end)
end
