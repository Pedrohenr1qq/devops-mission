-- Tela de Guia Visual (Ícones e Legendas Rápidas, sem paredes de texto)
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Fonts = require("src.ui.fonts")
local Icons = require("src.ui.icons")
local Button = require("src.ui.button")
local Viewport = require("src.ui.viewport")
local ScreenManager = require("src.screens.screen_manager")

local ManualScreen = {
    backBtn = nil,
    time = 0
}

function ManualScreen.enter()
    ManualScreen.backBtn = Button.new({
        x = 60, y = 635, w = 220, h = 46,
        icon = "git",
        label = "Voltar ao Menu",
        primary = true,
        onClick = function()
            ScreenManager.set("title")
        end
    })
end

function ManualScreen:update(dt)
    ManualScreen.time = ManualScreen.time + dt
    local mx, my = Viewport.getMousePosition()
    if ManualScreen.backBtn then
        ManualScreen.backBtn:update(mx, my)
    end
end

function ManualScreen:mousepressed(x, y, button)
    if ManualScreen.backBtn and ManualScreen.backBtn:mousepressed(x, y, button) then
        return
    end
end

function ManualScreen:keypressed(key)
    if key == "escape" or key == "backspace" or key == "space" or key == "return" then
        ScreenManager.set("title")
    end
end

function ManualScreen:draw()
    local lg = love.graphics
    local c = Constants.COLORS

    Renderer.drawSubtleGrid(Constants.BASE_WIDTH, Constants.BASE_HEIGHT, 48)

    Fonts.set(26)
    lg.setColor(c.TEXT_MAIN)
    lg.print("Guia Visual da Pipeline", 60, 40)

    Fonts.set(14)
    lg.setColor(c.TEXT_DIM)
    lg.print("Como ler os jobs, resolver falhas e evitar o colapso do sistema", 60, 76)

    -- Card 1: Legenda de Status (Visual)
    Renderer.drawCard(60, 120, 560, 230, 14, c.BG_SURFACE, c.BORDER, 1, true)
    Fonts.set(16)
    lg.setColor(c.TEXT_MAIN)
    lg.print("1. Estados dos Jobs", 86, 142)

    local statuses = {
        { st = "running", title = "Executando", desc = "Job rodando na esteira com barra de progresso", col = c.PRIMARY },
        { st = "passed",  title = "Passou (OK)", desc = "Etapa concluida com sucesso (+30 pts)", col = c.SUCCESS },
        { st = "failed",  title = "Falhou (X)", desc = "Abre pop-up com opcoes para corrigir o erro", col = c.DANGER },
        { st = "pending", title = "Aguardando", desc = "Na fila para rodar apos o estagio anterior", col = c.TEXT_DIM },
    }
    for i, item in ipairs(statuses) do
        local iy = 185 + (i - 1) * 38
        Icons.drawStatus(item.st, 102, iy + 8, 12, ManualScreen.time)
        Fonts.set(13)
        lg.setColor(item.col)
        lg.print(item.title, 128, iy)
        lg.setColor(c.TEXT_DIM)
        lg.print(item.desc, 235, iy)
    end

    -- Card 2: Tipos de Decisão no Pop-up
    Renderer.drawCard(660, 120, 560, 230, 14, c.BG_SURFACE, c.BORDER, 1, true)
    Fonts.set(16)
    lg.setColor(c.TEXT_MAIN)
    lg.print("2. Decisoes nos Pop-ups", 686, 142)

    local choices = {
        { icon = "shield", title = "Correcao Real", desc = "Soma pontos, restaura saude e libera a pipe", col = c.SUCCESS, bg = c.SUCCESS_SOFT },
        { icon = "wrench", title = "Paliativo / Atalho", desc = "Avanca com poucos pontos e perde estabilidade", col = c.WARNING, bg = c.WARNING_SOFT },
        { icon = "alert",  title = "Acao Destrutiva", desc = "Agrava o problema, perde pontos e derruba saude", col = c.DANGER, bg = c.DANGER_SOFT },
    }
    for i, ch in ipairs(choices) do
        local cy = 186 + (i - 1) * 50
        lg.setColor(ch.bg)
        lg.circle("fill", 704, cy + 12, 16)
        Icons.drawJobIcon(ch.icon, 704, cy + 12, 16, ch.col)
        Fonts.set(13)
        lg.setColor(ch.col)
        lg.print(ch.title, 734, cy)
        Fonts.set(12)
        lg.setColor(c.TEXT_DIM)
        lg.print(ch.desc, 734, cy + 18)
    end

    -- Card 3: As 4 Fases
    Renderer.drawCard(60, 380, 560, 215, 14, c.BG_SURFACE, c.BORDER, 1, true)
    Fonts.set(16)
    lg.setColor(c.TEXT_MAIN)
    lg.print("3. As 4 Fases da Esteira", 86, 402)

    local phases = {
        { icon = "lint",   name = "Fase 1: CI Basico", sub = "Lint e Testes Unitarios" },
        { icon = "docker", name = "Fase 2: Container", sub = "Docker Build e Secret Scan" },
        { icon = "db",     name = "Fase 3: Staging", sub = "Migrations e Testes E2E" },
        { icon = "rocket", name = "Fase 4: Producao", sub = "Canary Deploy e Auto-Scaling" },
    }
    for i, ph in ipairs(phases) do
        local px = 86 + ((i - 1) % 2) * 260
        local py = 445 + math.floor((i - 1) / 2) * 68
        lg.setColor(c.PRIMARY_SOFT)
        lg.rectangle("fill", px, py, 38, 38, 8, 8)
        Icons.drawJobIcon(ph.icon, px + 19, py + 19, 20, c.PRIMARY)
        Fonts.set(13)
        lg.setColor(c.TEXT_MAIN)
        lg.print(ph.name, px + 48, py + 2)
        Fonts.set(11)
        lg.setColor(c.TEXT_DIM)
        lg.print(ph.sub, px + 48, py + 20)
    end

    -- Card 4: Colapso do Sistema
    Renderer.drawCard(660, 380, 560, 215, 14, c.BG_SURFACE, c.BORDER, 1, true)
    Fonts.set(16)
    lg.setColor(c.TEXT_MAIN)
    lg.print("4. Cuidado com o Colapso", 686, 402)

    Icons.drawSystemIllustration("collapse", 740, 500, 74, ManualScreen.time)
    Fonts.set(13)
    lg.setColor(c.TEXT_MAIN)
    lg.printf("Se a Estabilidade chegar a 0% ou sua pontuacao cair abaixo de -150 pts, a infraestrutura entra em colapso!", 805, 462, 390, "left")
    Fonts.set(12)
    lg.setColor(c.TEXT_DIM)
    lg.print("Dica: Use teclas [A], [B], [C], [D] para responder rapido nos pop-ups.", 805, 535)

    if ManualScreen.backBtn then
        ManualScreen.backBtn:draw()
    end
end

return ManualScreen
