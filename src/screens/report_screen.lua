-- Tela 3: Relatório Pedagógico da Sprint & Pós-Morte SRE
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Button = require("src.ui.button")
local ScreenManager = require("src.screens.screen_manager")
local State = require("src.game.state")
local Metrics = require("src.game.metrics")

local ReportScreen = {
    buttons = {},
    cachedMetrics = nil
}

function ReportScreen.enter()
    ReportScreen.cachedMetrics = Metrics.calculate()

    ReportScreen.buttons = {
        Button.new({
            x = 380, y = 635, w = 240, h = 45,
            label = "Jogar Novamente [Sprint 01]", primary = true,
            onClick = function()
                State.reset()
                ScreenManager.set("game")
            end
        }),
        Button.new({
            x = 660, y = 635, w = 240, h = 45,
            label = "Voltar ao Menu Principal",
            onClick = function()
                ScreenManager.set("title")
            end
        })
    }
end

function ReportScreen:update(dt)
    local mx, my = love.mouse.getPosition()
    for _, btn in ipairs(ReportScreen.buttons) do
        btn:update(mx, my)
    end
end

function ReportScreen:mousepressed(x, y, button)
    for _, btn in ipairs(ReportScreen.buttons) do
        if btn:mousepressed(x, y, button) then
            return
        end
    end
end

function ReportScreen:keypressed(key)
    if key == "space" or key == "return" or key == "1" then
        State.reset()
        ScreenManager.set("game")
    elseif key == "escape" or key == "2" then
        ScreenManager.set("title")
    end
end

function ReportScreen:draw()
    local lg = love.graphics
    local c = Constants.COLORS
    local m = ReportScreen.cachedMetrics or Metrics.calculate()

    local isVictory = (State.gameStatus == "victory")

    -- Banner de Resultado
    local bannerCol = isVictory and c.EMERALD or c.CRIMSON
    local bannerBg = isVictory and { 0.04, 0.18, 0.1, 0.95 } or { 0.22, 0.04, 0.08, 0.95 }

    Renderer.drawSlantedBox(120, 25, 1040, 95, 8, bannerBg, bannerCol, 2)

    lg.setFont(love.graphics.newFont(24))
    lg.setColor(bannerCol)
    local titleText = isVictory and "[SUCESSO] SPRINT CONCLUIDA! O DEPLOY DE SEXTA-FEIRA FOI UM SUCESSO!"
                               or "[ALERTA] COLAPSO OPERACIONAL! OS SERVIDORES CAIRAM EM PRODUCAO!"
    lg.print(titleText, 140, 40)

    lg.setFont(love.graphics.newFont(13))
    lg.setColor(c.TEXT_MAIN)
    local subText = isVictory and string.format("Você entregou todas as %d tarefas da meta sem permitir que o cluster entrasse em colapso.", State.targetDeploys)
                              or (State.defeatReason ~= "" and State.defeatReason or "O sistema atingiu o limite crítico de tolerância a falhas.")
    lg.print(subText, 140, 75)

    -- Card de Pontuação e Rank
    Renderer.drawSlantedBox(120, 135, 1040, 75, 6, c.BG_SURFACE, c.BORDER_TECH, 1)

    lg.setFont(love.graphics.newFont(12))
    lg.setColor(c.TEXT_DIM)
    lg.print("PONTUAÇÃO GERAL SRE:", 145, 150)
    lg.setFont(love.graphics.newFont(22))
    lg.setColor(c.CYAN)
    lg.print(string.format("%d PTS", m.score), 145, 170)

    lg.setFont(love.graphics.newFont(12))
    lg.setColor(c.TEXT_DIM)
    lg.print("CLASSIFICAÇÃO DE OPERAÇÕES:", 460, 150)
    lg.setFont(love.graphics.newFont(18))
    lg.setColor(c.EMERALD)
    lg.print(m.rank, 460, 172)

    lg.setFont(love.graphics.newFont(12))
    lg.setColor(c.TEXT_DIM)
    lg.print("TEMPO DE SPRINT RESTANTE:", 840, 150)
    local remM = math.floor(State.sprintTimer / 60)
    local remS = math.floor(State.sprintTimer % 60)
    lg.setFont(love.graphics.newFont(18))
    lg.setColor(c.AMBER)
    lg.print(string.format("%02d:%02d", remM, remS), 840, 172)

    -- Grade de 6 Métricas Ágeis (Cards 3x2)
    local metricsData = {
        { name = "Throughput (Entregas / Minuto)", val = string.format("%.1f deploys/min", m.throughput), desc = "Volume de entregas de valor por unidade de tempo", col = c.CYAN },
        { name = "Lead Time Médio por Tarefa", val = string.format("%.1f segundos", m.leadTimeSec), desc = "Tempo médio entre início do card e publicação", col = c.CYAN },
        { name = "Taxa de Defeitos em Deploys", val = string.format("%.1f%%", m.defectRate), desc = "Proporção de publicações que falharam em produção", col = (m.defectRate > 20 and c.CRIMSON or c.EMERALD) },
        { name = "Uptime Saudável do Cluster", val = string.format("%.1f%%", m.uptime), desc = "Tempo em que os microsserviços estiveram saudáveis", col = (m.uptime > 75 and c.EMERALD or c.AMBER) },
        { name = "Rollbacks de Emergência", val = string.format("%d executados", m.rollbacks), desc = "Reversões rápidas que evitaram desastres maiores", col = c.AMBER },
        { name = "Satisfação Final do Cliente", val = string.format("%d%%", m.clientSatisfaction), desc = "Nível de confiança dos usuários na estabilidade", col = (m.clientSatisfaction > 60 and c.EMERALD or c.CRIMSON) },
    }

    local cardW = 330
    local cardH = 90
    local startX = 120
    local startY = 225
    local gapX = 25
    local gapY = 15

    for i, md in ipairs(metricsData) do
        local row = math.floor((i - 1) / 3)
        local col = (i - 1) % 3
        local mx = startX + col * (cardW + gapX)
        local my = startY + row * (cardH + gapY)

        Renderer.drawSlantedBox(mx, my, cardW, cardH, 4, c.BG_SURFACE, c.BORDER_CARD, 1)

        lg.setFont(love.graphics.newFont(11))
        lg.setColor(c.TEXT_DIM)
        lg.print(md.name, mx + 12, my + 10)

        lg.setFont(love.graphics.newFont(16))
        lg.setColor(md.col)
        lg.print(md.val, mx + 12, my + 32)

        lg.setFont(love.graphics.newFont(9))
        lg.setColor(c.TEXT_MUTED)
        lg.printf(md.desc, mx + 12, my + 62, cardW - 24, "left")
    end

    -- Caixa de Síntese Pedagógica DevOps
    local boxY = 445
    Renderer.drawSlantedBox(120, boxY, 1040, 165, 6, c.BG_CARD, c.BORDER_TECH, 1)

    lg.setFont(love.graphics.newFont(14))
    lg.setColor(c.CYAN)
    lg.print("[INFO] APRENDIZADO PEDAGOGICO DEVOPS // CONCLUSOES DA SPRINT", 140, boxY + 16)

    lg.setFont(love.graphics.newFont(12))
    lg.setColor(c.TEXT_MAIN)
    local pedText = "1. Automação Salva Vidas: Tentar fazer deploys manuais com testes quebrados sempre termina em desastre.\n" ..
                    "2. Limites de WIP Previnem Gargalos: Trabalhar em poucas coisas por vez diminui o tempo de espera e erros de merge.\n" ..
                    "3. Rollback não é Fracasso: Reverter rapidamente uma versão instável é o sinal mais claro de maturidade operacional em SRE.\n" ..
                    "4. Monitoramento Contínuo: Observar métricas em tempo real (Saúde do Pod e Frustração) permite agir antes do usuário abrir chamado."
    lg.printf(pedText, 140, boxY + 45, 1000, "left")

    -- Botões de Ação
    for _, btn in ipairs(ReportScreen.buttons) do
        btn:draw()
    end
end

return ReportScreen
