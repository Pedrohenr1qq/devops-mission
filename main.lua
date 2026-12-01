-- DevOps Mission - Simulador Visual de Pipelines CI/CD
-- Desenvolvido em Lua / LÖVE 2D (Love2D 11.5)

local Constants = require("src.constants")
local Audio = require("src.audio")
local Toast = require("src.ui.toast")
local Viewport = require("src.ui.viewport")
local ScreenManager = require("src.screens.screen_manager")
local State = require("src.game.state")
local Save = require("src.game.save")
local PipelineRunner = require("src.game.pipeline_runner")

local TitleScreen = require("src.screens.title_screen")
local PhaseSelectScreen = require("src.screens.phase_select_screen")
local GameScreen = require("src.screens.game_screen")
local ManualScreen = require("src.screens.manual_screen")
local ReportScreen = require("src.screens.report_screen")
local SlotsScreen = require("src.screens.slots_screen")

local testMode = false
local testFrameCount = 0

function love.load(arg)
    if arg then
        for _, a in ipairs(arg) do
            if a == "--test" then
                testMode = true
            end
        end
    end

    love.graphics.setDefaultFilter("linear", "linear")
    Viewport.update()

    Audio.init()
    Audio.playBgm()

    ScreenManager.register("title", TitleScreen)
    ScreenManager.register("phases", PhaseSelectScreen)
    ScreenManager.register("game", GameScreen)
    ScreenManager.register("manual", ManualScreen)
    ScreenManager.register("report", ReportScreen)
    ScreenManager.register("slots", SlotsScreen)

    ScreenManager.set("title")
end

function love.resize(w, h)
    Viewport.update(w, h)
end

function love.update(dt)
    dt = math.min(dt, 0.1)

    ScreenManager.update(dt)
    Toast.update(dt)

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
    local winW, winH = lg.getDimensions()
    if winW <= 0 or winH <= 0 then return end

    -- Garante sincronia caso a janela seja maximizada sem disparar resize imediatamente
    if winW ~= Viewport.winW or winH ~= Viewport.winH then
        Viewport.update(winW, winH)
    end

    -- Fundo neutro de letterboxing para combinar com o tema light
    lg.clear(226/255, 232/255, 240/255, 1)

    lg.push()
    lg.translate(Viewport.offsetX, Viewport.offsetY)
    lg.scale(Viewport.scale, Viewport.scale)

    local scissorW = math.max(1, math.floor(Constants.BASE_WIDTH * Viewport.scale))
    local scissorH = math.max(1, math.floor(Constants.BASE_HEIGHT * Viewport.scale))
    lg.setScissor(Viewport.offsetX, Viewport.offsetY, scissorW, scissorH)

    lg.setColor(Constants.COLORS.BG_APP)
    lg.rectangle("fill", 0, 0, Constants.BASE_WIDTH, Constants.BASE_HEIGHT)

    ScreenManager.draw()
    Toast.draw()

    lg.setScissor()
    lg.pop()
end

function love.mousepressed(x, y, button)
    local vx, vy = Viewport.toVirtual(x, y)
    if vx >= 0 and vx <= Constants.BASE_WIDTH and vy >= 0 and vy <= Constants.BASE_HEIGHT then
        ScreenManager.mousepressed(vx, vy, button)
    end
end

function love.mousemoved(x, y, dx, dy)
    local vx, vy = Viewport.toVirtual(x, y)
    local s = Viewport.scale > 0 and Viewport.scale or 1
    ScreenManager.mousemoved(vx, vy, dx / s, dy / s)
end

function love.keypressed(key)
    if key == "f11" or (key == "f" and love.keyboard.isDown("lctrl", "rctrl")) then
        local isFull = love.window.getFullscreen()
        love.window.setFullscreen(not isFull)
        Viewport.update()
    elseif key == "0" then
        local isMuted = Audio.toggleMute()
        Toast.show(isMuted and "Audio mutado" or "Audio ativado", "passed", Constants.COLORS.PRIMARY)
    else
        ScreenManager.keypressed(key)
    end
end

function love.quit()
    if not testMode and ScreenManager.current == "game" and State.gameStatus == "playing" then
        Save.saveCurrentGame(State, PipelineRunner)
    end
end

function love.quit()
    Audio.stopBgm()
    return false
end
