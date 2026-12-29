return function (t)
  local function arranque(reanuda)
    local llamadas = {}
    local function contar(nombre, resultado)
      return function ()
        llamadas[nombre] = (llamadas[nombre] or 0) + 1
        return resultado
      end
    end
    local function prohibido()
      error("el modo juego no debe usar el reto")
    end
    local mundo = {
      actualizar = contar("actualizar"),
      reiniciar = contar("reiniciar"),
      irANivel = function (_, n)
        llamadas.nivel = (llamadas.nivel or 0) + 1
        llamadas.destino = n
        return true
      end,
    }
    local requisitos = {
      run = "partida guardada", minutos = 45,
      reanudar = contar("reanudar", reanuda),
      refrescar = contar("red"),
      comoTexto = prohibido,
    }
    local plan = {
      activo = false,
      abrir = contar("plan"),
      teclado = contar("tecladoPlan", false),
      texto = contar("textoPlan"),
    }
    local modulos = {
      ["src.mundo"] = { nuevo = function () return mundo end },
      ["src.pintar"] = {
        mundo = contar("dibujar"),
        requisitos = contar("panel"),
        rueda = contar("rueda"),
      },
      ["src.requisitos"] = requisitos,
      ["src.plan"] = plan,
      ["src.decision"] = {
        actualizar = contar("decision"),
        bloquea = contar("bloquea", false),
        dibujar = contar("dibujarDecision"),
        teclado = contar("tecladoDecision", false),
        cerrarAviso = contar("cerrarAviso"),
        terminarYa = contar("entregar"),
        texto = contar("textoDecision"),
      },
      ["src.sonido"] = {
        procesar = contar("sonido"),
        silenciar = contar("silenciar"),
      },
    }
    local entorno = setmetatable({
      love = {
        graphics = {
          getWidth = function () return 960 end,
          getHeight = function () return 540 end,
        },
        keyboard = { isDown = function () return false end },
        system = { setClipboardText = prohibido },
        event = { quit = contar("salir") },
      },
      require = function (nombre)
        assert(modulos[nombre], "modulo inesperado: " .. nombre)
        return modulos[nombre]
      end,
    }, { __index = _G })
    local fuente = assert(love.filesystem.read("main.lua"))
    local chunk
    if setfenv then
      chunk = assert(loadstring(fuente, "main.lua"))
      setfenv(chunk, entorno)
    else
      chunk = assert(load(fuente, "main.lua", "t", entorno))
    end
    chunk()
    return entorno.love, llamadas
  end

  t("love . juega sin reanudar ni usar el reto guardado", function (esperar)
    local juego, llamadas = arranque(true)
    juego.load({})
    juego.update(45 * 60)
    juego.draw()
    for _, tecla in ipairs({ "tab", "e", "c", "9", "1", "0", "r", "m" }) do
      juego.keypressed(tecla)
    end
    juego.textinput("motivo")
    juego.wheelmoved(0, 1)
    juego.update(1 / 60)
    juego.draw()
    esperar(llamadas.actualizar == 2 and llamadas.dibujar == 2, "el juego debe seguir funcionando")
    esperar(llamadas.nivel == 3 and llamadas.destino == 10 and llamadas.reiniciar == 1 and llamadas.silenciar == 1,
      "se conservan las teclas del juego")
    for _, nombre in ipairs({
      "reanudar", "plan", "red", "decision", "bloquea", "panel", "dibujarDecision",
      "tecladoPlan", "tecladoDecision", "cerrarAviso", "entregar",
      "textoPlan", "textoDecision", "rueda",
    }) do
      esperar(llamadas[nombre] == nil, "no debe activar " .. nombre)
    end
  end)

  t("--run conserva la reanudacion explicita del reto", function (esperar)
    local juego, llamadas = arranque(true)
    juego.load({ "--run", "prueba", "--clave", "prueba" })
    juego.update(1 / 60)
    juego.draw()
    esperar(llamadas.reanudar == 1 and llamadas.plan == nil, "debe reanudar sin abrir otro plan")
    esperar(llamadas.red == 1 and llamadas.decision == 1 and llamadas.panel == 1,
      "el reto explicito conserva red, decision y panel")
  end)

  t("--run sin partida conserva la apertura del plan", function (esperar)
    local juego, llamadas = arranque(false)
    juego.load({ "--run", "prueba", "--clave", "prueba" })
    esperar(llamadas.reanudar == 1 and llamadas.plan == 1, "debe abrir el plan si no puede reanudar")
  end)
end
