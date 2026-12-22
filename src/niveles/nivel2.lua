-- Nivel 2: el atardecer. Pinchos que suben desde el suelo (amp negativa) y
-- vuelven a esconderse. `periodo` en segundos y `fase` en ciclos (0 a 1).
return {
  nombre = "Nivel 2 · Pinchos del atardecer",
  anchoMundo = 3300,
  inicio = { x = 80, y = 100 },
  tema = {
    cielo = { { 0.98, 0.55, 0.35 }, { 1.0, 0.85, 0.55 } },
    sol = { 1.0, 0.95, 0.7 },
    colinas = { 0.8, 0.5, 0.52 },
    suelo = { 0.27, 0.15, 0.22 },
    nubes = true,
  },
  plataformas = {
    { x = 0, y = 500, w = 1200, h = 40 },
    { x = 300, y = 410, w = 160, h = 18 },
    -- Hueco de 130 px (1200-1330).
    { x = 1330, y = 500, w = 1100, h = 40 },
    { x = 1500, y = 450, w = 40, h = 50, obstaculo = true },
    -- Hueco de 130 px (2430-2560).
    { x = 2560, y = 500, w = 740, h = 40 },
    { x = 2980, y = 420, w = 40, h = 80, obstaculo = true },
  },
  peligros = {
    { x = 520, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 2.4, fase = 0 } },
    { x = 800, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 2.4, fase = 0.5 } },
    { x = 1010, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 2.0, fase = 0.25 } },
    { x = 1650, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 2.2, fase = 0 } },
    { x = 1810, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 2.2, fase = 0.5 } },
    { x = 2100, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 1.8, fase = 0.2 } },
    { x = 2700, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 2.0, fase = 0 } },
    { x = 2850, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 2.0, fase = 0.5 } },
  },
  monedas = { { x = 380, y = 370 }, { x = 1265, y = 400 }, { x = 2495, y = 400 } },
  rayos = { { x = 1100, y = 468 } },
  meta = { x = 3150, y = 410, w = 36, h = 90 },
}
