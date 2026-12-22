-- Nivel 1: la pradera. Solo bloques fijos y dos huecos en el suelo.
-- Las coordenadas son para una ventana de 540 px de alto; el mundo las ajusta si cambia.
return {
  nombre = "Nivel 1 · La pradera",
  -- Se enseña el barrido en el primer nivel, aunque solo lo exija el nivel 4.
  consejo = "Barrido: toca dos veces → (o X / Shift). Salta y barre en el aire para ir más lejos",
  consejoHasta = 10,
  anchoMundo = 3300,
  inicio = { x = 80, y = 100 },
  tema = {
    cielo = { { 0.36, 0.67, 0.96 }, { 0.78, 0.92, 1.0 } },
    sol = { 1.0, 0.9, 0.4 },
    colinas = { 0.42, 0.74, 0.48 },
    suelo = { 0.3, 0.58, 0.32 },
    nubes = true,
  },
  plataformas = {
    { x = 0, y = 500, w = 1000, h = 40 },
    -- Cada escalón sube 90 px: el salto llega a unos 107.
    { x = 220, y = 410, w = 180, h = 18 },
    { x = 480, y = 320, w = 200, h = 18 },
    { x = 760, y = 450, w = 40, h = 50, obstaculo = true },
    -- Hueco de 140 px (1000-1140): el salto cubre unos 179.
    { x = 1140, y = 500, w = 960, h = 40 },
    { x = 1400, y = 440, w = 40, h = 60, obstaculo = true },
    { x = 1650, y = 420, w = 40, h = 80, obstaculo = true },
    { x = 1800, y = 410, w = 160, h = 18 },
    { x = 2240, y = 500, w = 1060, h = 40 },
    { x = 2500, y = 450, w = 40, h = 50, obstaculo = true },
    { x = 2760, y = 420, w = 40, h = 80, obstaculo = true },
  },
  peligros = {},
  -- Centros. Las monedas premian saltar un hueco o subir a una plataforma.
  monedas = { { x = 310, y = 370 }, { x = 580, y = 280 }, { x = 1070, y = 400 } },
  rayos = { { x = 1250, y = 468 } },
  meta = { x = 3100, y = 410, w = 36, h = 90 },
}
