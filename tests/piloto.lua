--[[
  Un piloto automático para las pruebas: corre a la derecha y salta ante un
  bloque o un hueco. Sirve para comprobar que un nivel se puede completar.
]]
return function (m)
  local j = m.jugador
  local function sueloEn(x)
    for _, p in ipairs(m.plataformas) do
      if not p.obstaculo and x >= p.x and x <= p.x + p.w and p.y >= m.alto - 40 then return true end
    end
    return false
  end
  local function peligro()
    local frente = j.x + j.w
    for _, p in ipairs(m.plataformas) do
      if p.obstaculo and p.x - frente >= 0 and p.x - frente < 70 then return true end
    end
    return not sueloEn(frente + 12)
  end
  return { derecha = true, saltar = j.enSuelo and peligro() }
end
