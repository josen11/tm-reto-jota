--[[
  Los niveles. Cada uno vive en su fichero de datos (`src/niveles/nivelN.lua`) y
  no contiene lógica: plataformas, peligros, meta, viento y colores. El mundo los
  lee con `cargarNivel`. Para añadir un nivel, crea el fichero y añádelo a esta lista.
]]
return {
  require("src.niveles.nivel1"),
  require("src.niveles.nivel2"),
  require("src.niveles.nivel3"),
  -- nivel4.lua (El abismo, exige el barrido) queda como prototipo fuera de la lista:
  -- hoy el juego llega hasta el nivel 3. Ver application-jota/ROADMAP.md.
}
