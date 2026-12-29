--[[
  Los casos de demo. Son de verdad y pasan: sirven para ver cómo se prueba esto
  y para que tengas una red desde el minuto uno.

  Añade los tuyos aquí mismo. Se corren con `love . --test`, sin instalar nada.
]]
return function (t)
  local mundo = require("src.mundo")

  t("el jugador cae con la gravedad", function (esperar)
    local m = mundo.nuevo()
    local y0 = m.jugador.y
    m:actualizar(0.1, {})
    esperar(m.jugador.y > y0, "debería haber bajado")
  end)

  t("el suelo lo para", function (esperar)
    local m = mundo.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    esperar(m.jugador.enSuelo, "tendría que estar en el suelo")
    esperar(m.jugador.y + m.jugador.h <= m.alto - 40 + 0.5, "no atraviesa el suelo")
  end)

  t("mantener salto pulsado no repite el impulso en el aire", function (esperar)
    local m = mundo.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy < 0, "el salto le da impulso hacia arriba")
    local vy = m.jugador.vy
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy > vy, "en el aire, saltar otra vez no hace nada")
  end)

  t("no se sale por los lados", function (esperar)
    local m = mundo.nuevo()
    for _ = 1, 600 do m:actualizar(1 / 60, { izquierda = true }) end
    esperar(m.jugador.x >= 0, "se quedó dentro por la izquierda")
  end)

  t("caerse del mundo devuelve al inicio", function (esperar)
    local m = mundo.nuevo()
    m.jugador.y = m.alto + 400
    m:actualizar(1 / 60, {})
    esperar(m.jugador.y == m.inicio.y, "vuelve donde empezó")
  end)

  -- Apoyado encima de la plataforma `p`, no solo a su altura.
  local function sobre(m, p)
    local j = m.jugador
    return j.enSuelo and j.y + j.h == p.y and j.x + j.w > p.x and j.x < p.x + p.w
  end

  t("desde el suelo se sube a la primera plataforma", function (esperar)
    local m = mundo.nuevo()
    local p1 = m.plataformas[2]
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    local llego = false
    for _ = 1, 600 do
      m:actualizar(1 / 60, { derecha = true, saltar = m.jugador.enSuelo })
      if sobre(m, p1) then llego = true; break end
    end
    esperar(llego, "saltando hacia la derecha tendría que acabar encima")
  end)

  t("desde la primera plataforma se sube a la segunda", function (esperar)
    local m = mundo.nuevo()
    local p1, p2 = m.plataformas[2], m.plataformas[3]
    local j = m.jugador
    -- Colocado en el borde derecho de la primera, ya apoyado.
    j.x, j.y, j.vy = p1.x + p1.w - j.w, p1.y - j.h, 0
    m:actualizar(1 / 60, {})
    esperar(sobre(m, p1), "empieza apoyado en la primera")
    local llego = false
    m:actualizar(1 / 60, { derecha = true, saltar = true })
    for _ = 1, 120 do
      m:actualizar(1 / 60, { derecha = true })
      if sobre(m, p2) then llego = true; break end
    end
    esperar(llego, "un salto hacia la derecha tendría que dejarlo encima")
  end)

  t("la cámara sigue al personaje sin pasarse del borde izquierdo", function (esperar)
    local m = mundo.nuevo()
    m:actualizar(1 / 60, {})
    esperar(m.camaraX == 0, "al inicio la cámara está en 0, está en " .. m.camaraX)
    m.jugador.x = 1500
    m:actualizar(1 / 60, {})
    esperar(m.camaraX > 0 and m.jugador.x - m.camaraX < m.ancho * 0.5,
      "con el personaje lejos, la cámara lo mantiene en la parte izquierda de la vista")
  end)

  t("un bloque del camino lo frena si no se salta", function (esperar)
    local m = mundo.nuevo()
    local bloque
    for _, p in ipairs(m.plataformas) do
      if p.obstaculo then bloque = p; break end
    end
    esperar(bloque ~= nil, "el nivel tiene obstáculos")
    for _ = 1, 600 do m:actualizar(1 / 60, { derecha = true }) end
    esperar(m.jugador.x + m.jugador.w <= bloque.x + 0.5, "el primer bloque no se atraviesa")
  end)

  t("caer en un hueco del suelo devuelve al inicio", function (esperar)
    local m = mundo.nuevo()
    local j = m.jugador
    -- Justo antes del primer hueco, sin saltar: tiene que caerse.
    local hueco
    for _, p in ipairs(m.plataformas) do
      if not p.obstaculo and p.y >= m.alto - 40 and p.x > 0 then hueco = p.x; break end
    end
    j.x, j.y = hueco - 200, m.alto - 40 - j.h
    for _ = 1, 600 do
      m:actualizar(1 / 60, { derecha = true })
      if j.x == m.inicio.x and j.y == m.inicio.y then break end
    end
    esperar(j.x == m.inicio.x and j.y == m.inicio.y, "al caer al hueco vuelve al inicio")
  end)

  t("no se sale por el final del mundo", function (esperar)
    local m = mundo.nuevo()
    m.jugador.x = m.anchoMundo - 10
    for _ = 1, 60 do m:actualizar(1 / 60, { derecha = true }) end
    esperar(m.jugador.x + m.jugador.w <= m.anchoMundo, "se queda dentro del mundo")
  end)

  t("doble salto: segunda pulsacion en el aire, nunca una tercera", function (esperar)
    local m = mundo.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    m:actualizar(1 / 60, { saltar = true })
    for _ = 1, 12 do m:actualizar(1 / 60, {}) end
    local vy = m.jugador.vy
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy < vy and m.jugador.saltos == 2, "la segunda pulsacion renueva el impulso")
    m:actualizar(1 / 60, {})
    vy = m.jugador.vy
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy > vy and m.jugador.saltos == 2, "no existe tercer salto")
    for _ = 1, 150 do m:actualizar(1 / 60, {}) end
    esperar(m.jugador.enSuelo and m.jugador.saltos == 0, "aterrizar recarga los saltos")
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy < 0 and m.jugador.saltos == 1, "puede volver a saltar")
  end)

  t("caer de un borde permite un salto de rescate y morir lo recarga", function (esperar)
    local m = mundo.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    m.jugador.x, m.jugador.y = 1050, 500 - m.jugador.h
    m:actualizar(1 / 60, {})
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy < 0 and m.jugador.saltos == 2, "queda un impulso al caer")
    m:perderVida()
    esperar(m.jugador.saltos == 1, "reaparece con el salto de rescate")
  end)

  t("el doble salto interrumpe el barrido para no perder su impulso", function (esperar)
    local m = mundo.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    m:actualizar(1 / 60, { saltar = true })
    m:actualizar(1 / 60, { barrido = true })
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.barrido == 0 and m.jugador.vy < 0, "el salto corta el barrido")
  end)
end
