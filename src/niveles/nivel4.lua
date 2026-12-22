-- Nivel 4: el abismo. Huecos de 250 px: el salto solo cubre ~207, así que hay que
-- saltar y barrer (X o Shift) en el aire. Pocos pinchos, para que el reto sea el barrido.
return {
  nombre = "Nivel 4 · El abismo (barrido)",
  consejo = "BARRIDO: toca dos veces → (o X / Shift) EN EL AIRE para cruzar los huecos de 250 px",
  anchoMundo = 3500,
  inicio = { x = 80, y = 100 },
  tema = {
    cielo = { { 0.05, 0.18, 0.28 }, { 0.2, 0.55, 0.62 } },
    sol = { 0.8, 1.0, 0.95 },
    colinas = { 0.1, 0.42, 0.5 },
    suelo = { 0.55, 0.9, 0.85 },
    nubes = true,
    estrellas = true,
  },
  plataformas = {
    { x = 0, y = 500, w = 900, h = 40 },
    -- Hueco 900-1150 (250 px).
    { x = 1150, y = 500, w = 700, h = 40 },
    { x = 1450, y = 450, w = 40, h = 50, obstaculo = true },
    -- Hueco 1850-2100.
    { x = 2100, y = 500, w = 600, h = 40 },
    { x = 2400, y = 450, w = 40, h = 50, obstaculo = true },
    -- Hueco 2700-2950.
    { x = 2950, y = 500, w = 550, h = 40 },
  },
  peligros = {
    { x = 520, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 2.4, fase = 0 } },
    { x = 1700, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 2.2, fase = 0.5 } },
    { x = 3200, y = 500, w = 40, h = 70, mueve = { amp = -70, periodo = 2.0, fase = 0 } },
  },
  monedas = { { x = 1025, y = 380 }, { x = 1975, y = 380 }, { x = 2825, y = 380 } },
  rayos = { { x = 1300, y = 468 } },
  meta = { x = 3350, y = 410, w = 36, h = 90 },
}
