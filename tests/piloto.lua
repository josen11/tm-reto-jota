--[[
  Un piloto automático para las pruebas: corre a la derecha y salta ante un
  bloque o un hueco; si el hueco es demasiado grande para el salto, barre en el aire.
  Sirve para comprobar que un nivel se puede completar. `sinBarrido` lo desactiva.
]]
return function (m, sinBarrido)
  local j = m.jugador
  if m.jefe and m.jefe.vidas > 0 and j.x + j.w > m.jefe.minX - 80 then
    local dx = m.jefe.x + m.jefe.w / 2 - (j.x + j.w / 2)
    return { derecha = dx > 6, izquierda = dx < -6, saltar = j.enSuelo }
  end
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
  local aire = not j.enSuelo and j.vy > -50 and not sueloEn(j.x + j.w + 12)
  return {
    derecha = true,
    saltar = j.enSuelo and peligro(),
    barrido = not sinBarrido and aire,
  }
end
