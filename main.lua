-- DevOps Mission - Da Implementacao a Producao // Simulador de Operacoes SRE
-- Desenvolvido em Lua / LÖVE 2D (Love2D 11.5)

local Constants = require("src.constants")
local Audio = require("src.audio")
local Renderer = require("src.ui.renderer")
local Toast = require("src.ui.toast")
local ScreenManager = require("src.screens.screen_manager")

local TitleScreen = require("src.screens.title_screen")
local GameScreen = require("src.screens.game_screen")
local ManualScreen = require("src.screens.manual_screen")
local ReportScreen = require("src.screens.report_screen")

-- Suporte a Escala Proporcional com Letterboxing (1280x720 base)
local scale = 1.0
local offsetX = 0
local offsetY = 0
local testMode = false
local testFrameCount = 0

local function updateWindowScale()
    local winW, winH = love.graphics.getDimensions()
    local scaleX = winW / Constants.BASE_WIDTH
    local scaleY = winH / Constants.BASE_HEIGHT
    scale = math.min(scaleX, scaleY)
    offsetX = math.floor((winW - (Constants.BASE_WIDTH * scale)) / 2)
    offsetY = math.floor((winH - (Constants.BASE_HEIGHT * scale)) / 2)
end

function love.load(arg)
    -- Verifica flag de teste headless CLI
    if arg then
        for _, a in ipairs(arg) do
            if a == "--test" then
                testMode = true
            end
        end
    end

    love.graphics.setDefaultFilter("linear", "linear")
    updateWindowScale()

    -- Inicializa subsistema de áudio
    Audio.init()
    Audio.playBgm()

    -- Registra todas as telas no ScreenManager
    ScreenManager.register("title", TitleScreen)
    ScreenManager.register("game", GameScreen)
    ScreenManager.register("manual", ManualScreen)
    ScreenManager.register("report", ReportScreen)

    -- Inicia na Tela 1: Title Screen
    ScreenManager.set("title")

    -- Toast de boas-vindas
    Toast.show("DevOps Mission inicializado com sucesso!", "[OK]", Constants.COLORS.CYAN)
end

function love.resize(w, h)
    updateWindowScale()
end

-- Converte coordenadas físicas do mouse para coordenadas lógicas da tela 1280x720
local function toVirtualCoords(mx, my)
    local vx = (mx - offsetX) / scale
    local vy = (my - offsetY) / scale
    return vx, vy
end

function love.update(dt)
    -- Limita delta time para evitar saltos em caso de lag
    dt = math.min(dt, 0.1)

    ScreenManager.update(dt)
    Toast.update(dt)

    -- Smoke test headless automatizado
    if testMode then
        testFrameCount = testFrameCount + 1
        if testFrameCount == 20 then
            ScreenManager.set("game")
        elseif testFrameCount == 50 then
            ScreenManager.set("manual")
        elseif testFrameCount == 80 then
            ScreenManager.set("report")
        elseif testFrameCount >= 100 then
            print("==> [SMOKE TEST] 100 frames renderizados com sucesso! Encerrando...")
            love.event.quit(0)
        end
    end
end

function love.draw()
    local lg = love.graphics

    -- Fundo preto de letterboxing
    lg.clear(0, 0, 0, 1)

    -- Escopo de renderização com escala proporcional
    lg.push()
    lg.translate(offsetX, offsetY)
    lg.scale(scale, scale)

    -- Recorte (scissor) do canvas lógico
    lg.setScissor(offsetX, offsetY, Constants.BASE_WIDTH * scale, Constants.BASE_HEIGHT * scale)

    -- Fundo da aplicação
    lg.setColor(Constants.COLORS.BG_DARK)
    lg.rectangle("fill", 0, 0, Constants.BASE_WIDTH, Constants.BASE_HEIGHT)

    -- Desenha a tela ativa
    ScreenManager.draw()

    -- Notificações Toast no topo
    Toast.draw()

    -- Scanlines CRT sutis no topo de toda a UI
    Renderer.drawScanlines(Constants.BASE_WIDTH, Constants.BASE_HEIGHT, 0.08)

    -- Remove recorte e restaura transformação
    lg.setScissor()
    lg.pop()
end

function love.mousepressed(x, y, button)
    local vx, vy = toVirtualCoords(x, y)
    if vx >= 0 and vx <= Constants.BASE_WIDTH and vy >= 0 and vy <= Constants.BASE_HEIGHT then
        ScreenManager.mousepressed(vx, vy, button)
    end
end

function love.mousemoved(x, y, dx, dy)
    local vx, vy = toVirtualCoords(x, y)
    ScreenManager.mousemoved(vx, vy, dx / scale, dy / scale)
end

function love.keypressed(key)
    -- Atalhos Globais de Operações
    if key == "f11" or (key == "f" and love.keyboard.isDown("lctrl", "rctrl")) then
        local isFull = love.window.getFullscreen()
        love.window.setFullscreen(not isFull)
        updateWindowScale()
    elseif key == "0" then
        local isMuted = Audio.toggleMute()
        Toast.show(isMuted and "AUDIO MUTADO" or "AUDIO ATIVADO", "[SFX]", Constants.COLORS.CYAN)
    else
        ScreenManager.keypressed(key)
    end
end

function love.quit()
    Audio.stopBgm()
    return false
end
