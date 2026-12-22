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

  t("ganar pasa solo al siguiente nivel; tras el último se queda en la meta", function (esperar)
    local m = mundo.nuevo()
    m.gano = true
    paso(m, 60)
    esperar(m.nivel == 1 and m.gano, "durante la pausa se ve la meta, sigue en el 1")
    paso(m, 60)
    esperar(m.nivel == 2 and not m.gano and m.vidas == 3, "pasados 1,5 s carga el 2 con tres vidas")
    m.gano = true
    m:reiniciar()
    esperar(m.nivel == 3, "R también salta al siguiente")
    m:irANivel(#niveles)
    m.gano = true
    paso(m, 180)
    esperar(m.nivel == #niveles and m.gano, "tras el último nivel no pasa a ninguno")
    m:reiniciar()
    esperar(m.nivel == 1, "R tras el último vuelve al 1")
  end)

  t("R-25: las monedas recogidas siguen recogidas al morir y el marcador no baja", function (esperar)
    local m = mundo.nuevo(960, 540, 1)
    esperar(#m.monedas == 3, "cada nivel tiene 3 monedas")
    local c = m.monedas[1]
    m.jugador.x, m.jugador.y = c.x, c.y
    m:actualizar(1 / 60, {})
    esperar(c.tomada and m:monedasNivel() == 1, "tocar una moneda la recoge")
    m:perderVida()
    esperar(c.tomada and m:monedasNivel() == 1 and m.vidas == 2,
      "tras morir sigue recogida, el marcador no baja")
    m.jugador.x, m.jugador.y = c.x, c.y
    m:actualizar(1 / 60, {})
    esperar(m:monedasNivel() == 1, "no se recoge dos veces")
    local total = 0
    for n = 1, #niveles do total = total + #mundo.nuevo(960, 540, n).monedas end
    esperar(total == 3 * #niveles, "3 monedas por nivel")
    m:reiniciar()
    esperar(m:monedasNivel() == 0 and not m.monedas[1].tomada, "repetir el nivel las repone")
  end)

  t("el rayo hace al personaje más rápido y grande un rato, y se acaba", function (esperar)
    local m = mundo.nuevo(960, 540, 1)
    m.peligrosActivos = false
    paso(m, 120)
    local j = m.jugador
    local w0, h0 = j.w, j.h
    local r = m.rayos[1]
    j.x, j.y = r.x, r.y
    m:actualizar(1 / 60, {})
    esperar(j.poder > 0, "recoger el rayo da poder")
    m:actualizar(1 / 60, {})
    esperar(j.w > w0 and j.h > h0, "crece")
    local x0 = j.x
    paso(m, 10, { derecha = true })
    esperar(j.x - x0 > 10 * 260 / 60 * 1.2, "corre más rápido, avanzó " .. (j.x - x0))
    paso(m, 60 * 9, {})
    esperar(j.poder == 0 and j.w == w0 and j.h == h0, "tras ~8 s vuelve a su tamaño")
  end)

  t("el rayo no incrusta al personaje: crece cuando hay hueco", function (esperar)
    local m = mundo.nuevo(960, 540, 1)
    m.peligrosActivos = false
    paso(m, 120)
    local j = m.jugador
    -- Debajo de la primera plataforma (y=410): el hueco libre mide menos que el tamaño grande.
    local p = m.plataformas[2]
    j.x, j.y = p.x + 20, p.y + p.h + 1
    j.poder = 3
    m:actualizar(1 / 60, {})
    esperar(not j.grande, "con la plataforma encima no crece")
    j.x = p.x + p.w + 60
    m:actualizar(1 / 60, {})
    m:actualizar(1 / 60, {})
    esperar(j.grande, "en cuanto hay hueco, crece")
    for _, q in ipairs(m.plataformas) do
      esperar(not (j.x < q.x + q.w and q.x < j.x + j.w and j.y < q.y + q.h and q.y < j.y + j.h),
        "no queda dentro de ninguna plataforma")
    end
  end)

  t("el nivel 1 se completa con el rayo recogido por el camino", function (esperar)
    local m = mundo.nuevo(960, 540, 1)
    m.peligrosActivos = false
    local rayoVisto = false
    for _ = 1, 7200 do
      m:actualizar(1 / 60, piloto(m))
      if m.jugador.poder > 0 then rayoVisto = true end
      if m.gano then break end
    end
    esperar(m.gano, "se completa")
    esperar(rayoVisto, "el piloto pasó por el rayo y aun así llegó")
  end)

  t("tocar dos veces la misma dirección hace el barrido; una sola vez no", function (esperar)
    local function barridos(m)
      local n = 0
      for _, e in ipairs(m.eventos) do if e == "barrido" then n = n + 1 end end
      return n
    end
    local m = mundo.nuevo(960, 540, 1)
    m.peligrosActivos = false
    paso(m, 120)
    m.eventos = {}
    paso(m, 20, { derecha = true })
    esperar(barridos(m) == 0, "mantener pulsado no barre")
    paso(m, 30, {})
    paso(m, 1, { derecha = true })
    paso(m, 3, {})
    paso(m, 1, { derecha = true })
    esperar(barridos(m) == 1, "dos toques seguidos barren, barridos: " .. barridos(m))
    paso(m, 60, {})
    m.eventos = {}
    paso(m, 1, { derecha = true })
    paso(m, 30, {})
    paso(m, 1, { derecha = true })
    esperar(barridos(m) == 0, "dos toques muy separados no barren")
    paso(m, 60, {})
    paso(m, 1, { izquierda = true })
    paso(m, 3, {})
    paso(m, 1, { derecha = true })
    esperar(barridos(m) == 0, "izquierda y luego derecha no cuenta como doble toque")
  end)

  t("el barrido impulsa en horizontal sin gravedad, una vez por salto", function (esperar)
    local m = mundo.nuevo(960, 540, 1)
    m.peligrosActivos = false
    local j = m.jugador
    paso(m, 120)
    esperar(j.enSuelo, "apoyado")
    local x0 = j.x
    paso(m, 12, { barrido = true })
    esperar(j.x - x0 > 100, "barre unos 130 px, avanzó " .. (j.x - x0))
    paso(m, 60, {})
    -- Salta y barre en el aire: la altura no cae durante el barrido.
    m:actualizar(1 / 60, { saltar = true })
    paso(m, 10, {})
    local y1 = j.y
    paso(m, 3, { barrido = true })
    esperar(math.abs(j.y - y1) < 1, "sin gravedad durante el barrido")
    paso(m, 20, { barrido = true })
    local barridos = 0
    for _, e in ipairs(m.eventos) do if e == "barrido" then barridos = barridos + 1 end end
    esperar(barridos == 2, "un barrido en suelo y otro en el aire, no más: " .. barridos)
  end)

  t("el nivel 4 (prototipo fuera de la lista) no se pasa sin barrido pero sí con él", function (esperar)
    local nivel4 = require("src.niveles.nivel4")
    niveles[#niveles + 1] = nivel4
    local n = #niveles
    local function correr(sin)
      local m = mundo.nuevo(960, 540, n)
      m.peligrosActivos = false
      for _ = 1, 7200 do
        m:actualizar(1 / 60, piloto(m, sin))
        if m.gano then return true end
      end
      return false
    end
    local conB, sinB = correr(false), correr(true)
    niveles[n] = nil
    esperar(conB, "con barrido se completa")
    esperar(not sinB, "sin barrido los huecos de 250 px son imposibles")
  end)

  t("con el rayo los pinchos no hacen daño; sin él sí", function (esperar)
    local m = mundo.nuevo(960, 540, 2)
    local h = m.peligros[1]
    h.mueve = nil
    h.x, h.y0, h.y = m.jugador.x, m.jugador.y, m.jugador.y
    m.jugador.poder = 3
    paso(m, 3)
    esperar(m.vidas == 3, "con el rayo no pierde vida, tiene " .. m.vidas)
    m.jugador.poder = 0
    h.x, h.y0, h.y = m.jugador.x, m.jugador.y, m.jugador.y
    paso(m, 1)
    esperar(m.vidas == 2, "sin rayo sí la pierde, tiene " .. m.vidas)
  end)

  t("el mundo anota sucesos para el sonido y no crece sin límite", function (esperar)
    local m = mundo.nuevo()
    m.eventos = {}
    m:actualizar(1 / 60, {})
    paso(m, 120, {})
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.eventos[#m.eventos] == "salto", "saltar anota salto")
    m:perderVida()
    esperar(m.eventos[#m.eventos] == "vida", "perder vida anota vida")
    for _ = 1, 100 do m:emitir("x") end
    esperar(#m.eventos <= 32, "la lista tiene tope")
  end)

  t("el viento cambia de fuerza y sentido cada 3 s y se anuncia", function (esperar)
    local cfg = { cambio = 3, valores = { 80, -60, 100 } }
    local v0, r0 = mundo.vientoEn(cfg, 0)
    local v1 = mundo.vientoEn(cfg, 3.01)
    local v3, r3 = mundo.vientoEn(cfg, 8.5)
    esperar(v0 == 80 and v1 == -60 and v3 == 100, "sigue la lista: " .. v0 .. ", " .. v1 .. ", " .. v3)
    esperar(r0 == 3 and r3 > 0.4 and r3 < 0.6, "cuenta atrás hasta el próximo cambio")
    esperar(mundo.vientoEn(cfg, 9.1) == 80, "al acabar la lista da la vuelta")
    esperar(mundo.vientoEn(nil, 5) == 0, "sin viento en los niveles que no lo definen")

    local m = mundo.nuevo(960, 540, 3)
    m.peligrosActivos = false
    esperar(m.viento ~= 0, "el nivel 3 empieza ya con viento")
    local a = m.viento
    local cambio = false
    for _ = 1, 400 do
      m:actualizar(1 / 60, {})
      if m.viento ~= a then cambio = true; break end
    end
    esperar(cambio and m.t > 2.9 and m.t < 3.2, "cambia hacia los 3 s, fue en " .. m.t)
    esperar(mundo.nuevo(960, 540, 1).viento == 0, "sin viento en el nivel 1")
  end)

  t("las teclas de nivel saltan al nivel pedido y rechazan los que no existen", function (esperar)
    local m = mundo.nuevo()
    m:perderVida()
    for n = 1, #niveles do
      esperar(m:irANivel(n) and m.nivel == n and m.vidas == 3, "salta al nivel " .. n .. " con tres vidas")
    end
    local antes = m.nivel
    esperar(not m:irANivel(#niveles + 1) and not m:irANivel(0) and m.nivel == antes,
      "un nivel que no existe no cambia nada")
  end)

  t("el personaje mira hacia donde anda y mantiene la última dirección", function (esperar)
    local m = mundo.nuevo()
    esperar(m.jugador.mirando == 1, "empieza mirando a la derecha")
    paso(m, 5, { izquierda = true })
    esperar(m.jugador.mirando == -1, "a la izquierda mira a la izquierda")
    paso(m, 5, {})
    esperar(m.jugador.mirando == -1, "parado conserva la dirección")
    paso(m, 5, { derecha = true })
    esperar(m.jugador.mirando == 1, "a la derecha mira a la derecha")
  end)

  t("el sonido genera efectos y música para cada nivel sin error", function (esperar)
    local ok, err = pcall(require("src.sonido").comprobar)
    esperar(ok, tostring(err))
  end)

  t("pintar dibuja los niveles, la meta y las vidas, sin error", function (esperar)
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
