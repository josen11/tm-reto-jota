--[[
  Los niveles. Cada uno vive en su fichero de datos (`src/niveles/nivelN.lua`) y
  no contiene lógica: plataformas, peligros, meta, viento y colores. El mundo los
  lee con `cargarNivel`. Para añadir un nivel, crea el fichero y añádelo a esta lista.
]]
return {
  require("src.niveles.nivel1"),
  require("src.niveles.nivel2"),
  require("src.niveles.nivel3"),
  require("src.niveles.nivel4"),
  require("src.niveles.nivel5"),
  require("src.niveles.nivel6"),
  require("src.niveles.nivel7"),
  require("src.niveles.nivel8"),
  require("src.niveles.nivel9"),
  require("src.niveles.nivel10"),
  require("src.niveles.nivel11"),
}
