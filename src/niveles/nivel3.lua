-- Nivel 3: la tormenta. Columnas que bajan desde arriba (amp positiva), pinchos
-- que suben, huecos más cortos y un viento que cambia de dirección.
return {
  nombre = "Nivel 3 · Tormenta de noche",
  anchoMundo = 3400,
  inicio = { x = 80, y = 100 },
  -- Gunbound: el viento cambia de fuerza y sentido cada 3 s siguiendo esta lista (px/s).
  viento = { cambio = 3, valores = { 80, -60, 100, -40, 70, -100, 50, -80 } },
  tema = {
    cielo = { { 0.07, 0.08, 0.2 }, { 0.25, 0.22, 0.45 } },
    sol = { 0.92, 0.94, 1.0 },
    colinas = { 0.16, 0.18, 0.32 },
    suelo = { 0.36, 0.4, 0.62 },
    nubes = true,
    estrellas = true,
  },
  plataformas = {
    { x = 0, y = 500, w = 820, h = 40 },
    { x = 640, y = 450, w = 40, h = 50, obstaculo = true },
    -- Huecos de 90 px: con el viento en contra el salto cubre unos 120.
    { x = 910, y = 500, w = 790, h = 40 },
    { x = 1500, y = 440, w = 40, h = 60, obstaculo = true },
    { x = 1790, y = 500, w = 710, h = 40 },
    { x = 1900, y = 410, w = 120, h = 18 },
    { x = 2590, y = 500, w = 810, h = 40 },
    { x = 2750, y = 420, w = 40, h = 80, obstaculo = true },
  },
  peligros = {
    { x = 420, y = -60, w = 40, h = 430, mueve = { amp = 130, periodo = 2.6, fase = 0 } },
    { x = 1100, y = -60, w = 40, h = 430, mueve = { amp = 130, periodo = 2.4, fase = 0.3 } },
    { x = 1330, y = -60, w = 40, h = 430, mueve = { amp = 130, periodo = 2.4, fase = 0.65 } },
    { x = 2060, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 1.8, fase = 0 } },
    { x = 2250, y = -60, w = 40, h = 430, mueve = { amp = 130, periodo = 2.2, fase = 0 } },
    { x = 2370, y = -60, w = 40, h = 430, mueve = { amp = 130, periodo = 2.2, fase = 0.5 } },
    { x = 2900, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 1.8, fase = 0 } },
    { x = 3020, y = -60, w = 40, h = 430, mueve = { amp = 130, periodo = 2.2, fase = 0.5 } },
  },
  monedas = { { x = 865, y = 400 }, { x = 1960, y = 370 }, { x = 2545, y = 400 } },
  rayos = { { x = 1600, y = 468 } },
  meta = { x = 3250, y = 410, w = 36, h = 90 },
}
