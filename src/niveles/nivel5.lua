return {
  nombre = "Nivel 5 · Dunas doradas",
  consejo = "Las monedas altas se alcanzan con doble salto. Busca el rayo antes de los pinchos",
  consejoHasta = 12,
  anchoMundo = 3400,
  inicio = { x = 80, y = 100 },
  tema = {
    cielo = { { 0.95, 0.55, 0.25 }, { 1, 0.9, 0.6 } },
    sol = { 1, 0.98, 0.7 }, colinas = { 0.78, 0.48, 0.2 }, suelo = { 0.85, 0.66, 0.3 },
  },
  plataformas = {
    { x = 0, y = 500, w = 900, h = 40 },
    { x = 300, y = 410, w = 160, h = 18 },
    { x = 560, y = 320, w = 160, h = 18 },
    { x = 1080, y = 500, w = 820, h = 40 },
    { x = 1350, y = 440, w = 50, h = 60, obstaculo = true },
    { x = 1630, y = 420, w = 50, h = 80, obstaculo = true },
    { x = 2080, y = 500, w = 1320, h = 40 },
    { x = 2400, y = 410, w = 180, h = 18 },
    { x = 2800, y = 440, w = 50, h = 60, obstaculo = true },
  },
  peligros = {
    { x = 1500, y = 500, w = 40, h = 65, mueve = { amp = -65, periodo = 3, fase = 0 } },
    { x = 2670, y = 500, w = 40, h = 65, mueve = { amp = -65, periodo = 2.6, fase = 0.5 } },
  },
  monedas = { { x = 640, y = 280 }, { x = 990, y = 375 }, { x = 2490, y = 370 } },
  rayos = { { x = 1180, y = 468 } },
  meta = { x = 3230, y = 410, w = 36, h = 90 },
}
