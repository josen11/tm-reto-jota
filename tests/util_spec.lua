--[[
  Pruebas de `src/util.lua`. Están en verde.

  Cada una comprueba un caso y nada más: el que se le ocurrió a quien la escribió
  un martes por la tarde. Si vas a apoyarte en estas funciones, mira qué entradas
  cubren y cuáles no.
]]
return function (t)
  local util = require("src.util")

  t("el reloj formatea un minuto y medio", function (esperar)
    esperar(util.reloj(90) == "1:30", "90 s deberían ser 1:30, salió " .. util.reloj(90))
  end)

  t("limitar respeta el rango", function (esperar)
    esperar(util.limitar(5, 0, 10) == 5, "dentro del rango no toca nada")
    esperar(util.limitar(-3, 0, 10) == 0, "por debajo lo sube al mínimo")
    esperar(util.limitar(99, 0, 10) == 10, "por encima lo baja al máximo")
  end)

  t("contar cuenta los que cumplen", function (esperar)
    local monedas = { { tomada = true }, { tomada = true }, { tomada = false } }
    local n = util.contar(monedas, function (m) return m.tomada end)
    esperar(n == 2, "había dos tomadas, contó " .. n)
  end)

  t("porcentaje de la mitad", function (esperar)
    esperar(util.porcentaje(5, 10) == 50, "5 de 10 es 50%")
  end)

  t("el reloj rellena los segundos", function (esperar)
    esperar(util.reloj(65) == "1:05", "65 s deberían ser 1:05, salió " .. util.reloj(65))
    esperar(util.reloj(0) == "0:00", "0 s deberían ser 0:00, salió " .. util.reloj(0))
  end)

  t("contar incluye el último elemento", function (esperar)
    local n = util.contar({ 1, 2, 3 }, function (v) return v == 3 end)
    esperar(n == 1, "el último cumple y debía contarse, contó " .. n)
    esperar(util.contar({}, function () return true end) == 0, "lista vacía")
    esperar(util.contar({ 7 }, function () return true end) == 1, "lista de uno")
  end)

  t("porcentaje redondea, no trunca", function (esperar)
    esperar(util.porcentaje(2, 3) == 67, "2 de 3 es 67%, salió " .. util.porcentaje(2, 3))
    esperar(util.porcentaje(0, 0) == 0, "total cero no revienta")
  end)
end
