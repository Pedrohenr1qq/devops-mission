-- Tela 3: Relatório Final da Missão / Colapso do Sistema (Light UI)
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Fonts = require("src.ui.fonts")
local Icons = require("src.ui.icons")
local Button = require("src.ui.button")
local Viewport = require("src.ui.viewport")
local ScreenManager = require("src.screens.screen_manager")
local State = require("src.game.state")
local Save = require("src.game.save")
local Metrics = require("src.game.metrics")
local PipelineRunner = require("src.game.pipeline_runner")

local ReportScreen = {
    buttons = {},
    closePipelineBtn = nil,
    cachedMetrics = nil,
    showFullPipeline = false,
    fullPipelineData = nil,
    time = 0
}

function ReportScreen.enter()
    ReportScreen.cachedMetrics = Metrics.calculate()
    ReportScreen.showFullPipeline = false
    ReportScreen.fullPipelineData = PipelineRunner.getAllPhasesSummary()

    local phaseIdx = State.selectedPhaseIndex or State.currentPhaseIndex
    Save.recordPhaseResult(phaseIdx, {
        completed = (State.gameStatus == "victory"),
        score = State.score,
        health = State.health,
        rank = ReportScreen.cachedMetrics.rank
    })
    Save.clearRun()

    ReportScreen.buttons = {
        Button.new({
            x = 225, y = 610, w = 240, h = 50,
            icon = "rocket",
            label = "Jogar Novamente",
            primary = true,
            onClick = function()
                State.reset(State.selectedPhaseIndex)
                ScreenManager.set("game")
            end
        }),
        Button.new({
            x = 495, y = 610, w = 275, h = 50,
            icon = "server",
            label = "Ver Pipeline Completa",
            onClick = function()
                ReportScreen.showFullPipeline = true
            end
        }),
        Button.new({
            x = 800, y = 610, w = 240, h = 50,
            icon = "git",
            label = "Escolher Outra Fase",
            onClick = function()
                ScreenManager.set("phases")
            end
        })
    }

    ReportScreen.closePipelineBtn = Button.new({
        x = 530, y = 618, w = 220, h = 44,
        label = "Voltar ao Relatorio",
        primary = true,
        onClick = function()
            ReportScreen.showFullPipeline = false
        end
    })
end

function ReportScreen:update(dt)
    ReportScreen.time = ReportScreen.time + dt
    local mx, my = Viewport.getMousePosition()
    if ReportScreen.showFullPipeline then
        if ReportScreen.closePipelineBtn then
            ReportScreen.closePipelineBtn:update(mx, my)
        end
        return
    end
    for _, btn in ipairs(ReportScreen.buttons) do
        btn:update(mx, my)
    end
end

function ReportScreen:mousepressed(x, y, button)
    if ReportScreen.showFullPipeline then
        if ReportScreen.closePipelineBtn and ReportScreen.closePipelineBtn:mousepressed(x, y, button) then
            return
        end
        return
    end
    for _, btn in ipairs(ReportScreen.buttons) do
        if btn:mousepressed(x, y, button) then
            return
        end
    end
end

function ReportScreen:keypressed(key)
    if ReportScreen.showFullPipeline then
        if key == "escape" or key == "space" or key == "return" then
            ReportScreen.showFullPipeline = false
        end
        return
    end
    if key == "space" or key == "return" or key == "1" then
        State.reset()
        ScreenManager.set("game")
    elseif key == "p" or key == "2" then
        ReportScreen.showFullPipeline = true
    elseif key == "escape" or key == "3" then
        ScreenManager.set("title")
    end
end

function ReportScreen:draw()
    local lg = love.graphics
    local c = Constants.COLORS
    local m = ReportScreen.cachedMetrics or Metrics.calculate()
    local isVictory = (State.gameStatus == "victory")

    Renderer.drawSubtleGrid(Constants.BASE_WIDTH, Constants.BASE_HEIGHT, 48)

    -- Card Hero de Resultado
    local accent = isVictory and c.SUCCESS or c.DANGER
    local softBg = isVictory and c.SUCCESS_SOFT or c.DANGER_SOFT
    Renderer.drawCard(140, 48, 1000, 155, 16, c.BG_SURFACE, accent, 2, true)

    Icons.drawSystemIllustration(isVictory and "victory" or "collapse", 225, 125, 84, ReportScreen.time)

    Renderer.drawBadge(295, 72, isVictory and "DEPLOY CONCLUIDO" or "SISTEMA EM COLAPSO", accent, softBg, Fonts.get(12))

    Fonts.set(26)
    lg.setColor(c.TEXT_MAIN)
    local titleText = isVictory
        and "Todas as Pipelines Foram Entregues!"
        or "A Infraestrutura Entrou em Colapso!"
    lg.print(titleText, 295, 106)

    Fonts.set(14)
    lg.setColor(c.TEXT_DIM)
    local subText = isVictory
        and "Excelente trabalho! Voce resolveu as falhas de CI/CD e manteve a producao estavel."
        or (State.defeatReason ~= "" and State.defeatReason or "Decisoes criticas derrubaram a estabilidade dos servidores.")
    lg.print(subText, 295, 146)

    -- Card de Pontuação + Rank
    Renderer.drawCard(140, 224, 1000, 100, 14, c.BG_SURFACE, c.BORDER, 1, true)

    Fonts.set(12)
    lg.setColor(c.TEXT_DIM)
    lg.print("PONTUACAO FINAL", 180, 244)
    Fonts.set(30)
    lg.setColor(m.score >= 0 and c.PRIMARY or c.DANGER)
    lg.print(string.format("%d pts", m.score), 180, 268)

    Fonts.set(12)
    lg.setColor(c.TEXT_DIM)
    lg.print("CLASSIFICACAO", 480, 244)
    Fonts.set(22)
    lg.setColor(accent)
    lg.print(m.rank, 480, 272)

    Fonts.set(12)
    lg.setColor(c.TEXT_DIM)
    lg.print("ESTABILIDADE FINAL", 910, 244)
    Fonts.set(26)
    lg.setColor(m.health >= 60 and c.SUCCESS or (m.health >= 30 and c.WARNING or c.DANGER))
    lg.print(string.format("%d%%", m.health), 910, 270)

    -- 4 Cards Visuais de Métricas
    local cards = {
        { icon = "rocket", label = "Fases Concluidas", val = string.format("%d / %d", m.phasesCompleted, m.totalPhases), col = c.PRIMARY, bg = c.PRIMARY_SOFT },
        { icon = "shield", label = "Correcoes Reais", val = tostring(m.fixesApplied), col = c.SUCCESS, bg = c.SUCCESS_SOFT },
        { icon = "wrench", label = "Paliativos Usados", val = tostring(m.workaroundsUsed), col = c.WARNING, bg = c.WARNING_SOFT },
        { icon = "alert",  label = "Falhas Agravadas", val = tostring(m.aggravations), col = c.DANGER, bg = c.DANGER_SOFT },
    }

    local cw, ch, gap = 232, 130, 24
    for i, card in ipairs(cards) do
        local cx = 140 + (i - 1) * (cw + gap)
        local cy = 350
        Renderer.drawCard(cx, cy, cw, ch, 14, c.BG_SURFACE, c.BORDER, 1, true)

        lg.setColor(card.bg)
        lg.circle("fill", cx + 40, cy + 44, 20)
        Icons.drawJobIcon(card.icon, cx + 40, cy + 44, 20, card.col)

        Fonts.set(12)
        lg.setColor(c.TEXT_DIM)
        lg.print(card.label, cx + 24, cy + 78)

        Fonts.set(24)
        lg.setColor(c.TEXT_MAIN)
        lg.print(card.val, cx + 76, cy + 30)
    end

    -- Botões de Ação
    Fonts.set(15)
    for _, btn in ipairs(ReportScreen.buttons) do
        btn:draw()
    end

    -- Modal de Visualização da Pipeline Completa (todas as 4 fases)
    if ReportScreen.showFullPipeline then
        lg.setColor(c.MODAL_BACKDROP)
        lg.rectangle("fill", 0, 0, Constants.BASE_WIDTH, Constants.BASE_HEIGHT)

        local mx, my, mw, mh = 50, 36, 1180, 648
        Renderer.drawCard(mx, my, mw, mh, 16, c.BG_SURFACE, c.PRIMARY, 2, true)

        Fonts.set(20)
        lg.setColor(c.TEXT_MAIN)
        lg.print("Pipeline Completa (Todas as Fases)", mx + 28, my + 20)

        Fonts.set(12)
        lg.setColor(c.TEXT_DIM)
        lg.print("Visao geral de todos os estagios e jobs executados na missao", mx + 28, my + 48)

        local phases = ReportScreen.fullPipelineData or {}
        local rowStartY = my + 82
        local rowH = 114
        local rowGap = 12

        for pIdx, ph in ipairs(phases) do
            local ry = rowStartY + (pIdx - 1) * (rowH + rowGap)
            Renderer.drawCard(mx + 24, ry, mw - 48, rowH, 12, c.BG_APP, c.BORDER, 1, false)

            -- Coluna esquerda: Info da Fase
            Renderer.drawBadge(mx + 40, ry + 16, "FASE " .. tostring(ph.id), c.PRIMARY, c.PRIMARY_SOFT, Fonts.get(11))
            Fonts.set(14)
            lg.setColor(c.TEXT_MAIN)
            lg.print(ph.name, mx + 40, ry + 48)
            Fonts.set(11)
            lg.setColor(c.TEXT_DIM)
            lg.print(ph.branch, mx + 40, ry + 72)

            -- Coluna direita: Estágios e Jobs conectados
            local stages = ph.stages or {}
            local stageStartX = mx + 300
            local stageW = 185
            local stageGap = 32
            local prevCenters = nil

            for sIdx, st in ipairs(stages) do
                local sx = stageStartX + (sIdx - 1) * (stageW + stageGap)
                local jobs = st.jobs or {}
                local currCenters = {}
                local jh = (#jobs > 1) and 40 or 54
                local jGap = 8
                local totalH = #jobs * jh + math.max(0, #jobs - 1) * jGap
                local firstY = ry + math.floor((rowH - totalH) / 2)

                for jIdx, jb in ipairs(jobs) do
                    local jy = firstY + (jIdx - 1) * (jh + jGap)
                    local borderCol = c.BORDER_STRONG
                    if jb.status == "passed" then borderCol = c.SUCCESS
                    elseif jb.status == "failed" then borderCol = c.DANGER end

                    if prevCenters then
                        for _, pc in ipairs(prevCenters) do
                            Renderer.drawPipelineConnector(pc.x, pc.y, sx, jy + jh / 2, borderCol, 2)
                        end
                    end

                    Renderer.drawCard(sx, jy, stageW, jh, 8, c.BG_SURFACE, borderCol, 1.5, false)
                    Icons.drawStatus(jb.status, sx + 20, jy + jh / 2, 9, 0)
                    Fonts.set(12)
                    lg.setColor(c.TEXT_MAIN)
                    lg.print(jb.name, sx + 38, jy + math.floor((jh - 14) / 2))

                    table.insert(currCenters, { x = sx + stageW, y = jy + jh / 2 })
                end
                prevCenters = currCenters
            end
        end

        if ReportScreen.closePipelineBtn then
            Fonts.set(14)
            ReportScreen.closePipelineBtn:draw()
        end
    end
end

return ReportScreen
