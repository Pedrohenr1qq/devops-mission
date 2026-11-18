-- Tela 1: Tela Inicial (Light UI + Ilustração Animada de Pipeline)
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Fonts = require("src.ui.fonts")
local Icons = require("src.ui.icons")
local Button = require("src.ui.button")
local Viewport = require("src.ui.viewport")
local ScreenManager = require("src.screens.screen_manager")
local State = require("src.game.state")

local TitleScreen = {
    buttons = {},
    time = 0
}

function TitleScreen.enter()
    TitleScreen.buttons = {
        Button.new({
            x = 70, y = 370, w = 340, h = 54,
            icon = "rocket",
            label = "Escolher Fase (4 Pipelines)",
            primary = true,
            onClick = function()
                ScreenManager.set("phases")
            end
        }),
        Button.new({
            x = 70, y = 440, w = 340, h = 50,
            icon = "shield",
            label = "Guia Visual da Pipeline",
            onClick = function()
                ScreenManager.set("manual")
            end
        })
    }
end

function TitleScreen:update(dt)
    TitleScreen.time = TitleScreen.time + dt
    local mx, my = Viewport.getMousePosition()
    for _, btn in ipairs(TitleScreen.buttons) do
        btn:update(mx, my)
    end
end

function TitleScreen:mousepressed(x, y, button)
    for _, btn in ipairs(TitleScreen.buttons) do
        if btn:mousepressed(x, y, button) then
            return
        end
    end
end

function TitleScreen:keypressed(key)
    if key == "space" or key == "return" or key == "1" then
        ScreenManager.set("phases")
    elseif key == "2" or key == "m" then
        ScreenManager.set("manual")
    end
end

function TitleScreen:draw()
    local lg = love.graphics
    local c = Constants.COLORS

    Renderer.drawSubtleGrid(Constants.BASE_WIDTH, Constants.BASE_HEIGHT, 48)

    -- Header sutil
    Fonts.set(12)
    Icons.drawJobIcon("git", 82, 42, 18, c.PRIMARY)
    lg.setColor(c.TEXT_DIM)
    lg.print("GITLAB / GITHUB ACTIONS SIMULATOR", 100, 34)

    -- Badge
    Renderer.drawBadge(70, 115, "CI/CD & SRE CHALLENGE", c.PRIMARY, c.PRIMARY_SOFT, Fonts.get(12))

    -- Título Principal
    Fonts.set(48)
    lg.setColor(c.TEXT_MAIN)
    lg.print("DevOps", 70, 155)
    lg.setColor(c.PRIMARY)
    lg.print("Mission", 70, 210)

    -- Subtítulo curto e direto
    Fonts.set(16)
    lg.setColor(c.TEXT_DIM)
    lg.printf("Corrija falhas reais em pipelines de CI/CD antes que o sistema entre em colapso.", 70, 282, 440, "left")

    -- Botões
    Fonts.set(15)
    for _, btn in ipairs(TitleScreen.buttons) do
        btn:draw()
    end

    -- Atalhos discretos no rodapé esquerdo
    Fonts.set(12)
    lg.setColor(c.TEXT_MUTED)
    lg.print("[ESPACO] Iniciar   |   [F11] Tela Cheia   |   [0] Audio", 70, 520)

    -- Ilustração Animada à Direita
    Fonts.set(12)
    Icons.drawHeroPipelineIllustration(560, 110, 650, 425, TitleScreen.time)
end

return TitleScreen
