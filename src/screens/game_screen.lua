-- Tela 2: Visualizador de Pipeline CI/CD por Fases + Pop-ups de Falha
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Fonts = require("src.ui.fonts")
local Icons = require("src.ui.icons")
local Button = require("src.ui.button")
local Viewport = require("src.ui.viewport")
local ScreenManager = require("src.screens.screen_manager")
local State = require("src.game.state")
local Save = require("src.game.save")
local Toast = require("src.ui.toast")
local PipelineRunner = require("src.game.pipeline_runner")

local GameScreen = {
    menuBtn = nil,
    optionBoxes = {},
    hoveredOption = nil,
    minimizeBox = nil,
    hoveredMinimize = false,
    paused = false,
    pauseButtons = {}
}

local function saveAndReturnToMenu()
    GameScreen.paused = false
    if State.gameStatus == "playing" and Save.saveCurrentGame(State, PipelineRunner) then
        Toast.show("Progresso da missao salvo!", "passed", Constants.COLORS.PRIMARY)
    end
    ScreenManager.set("title")
end

local function buildPauseButtons()
    local mw, mh = 360, 324
    local mx = (Constants.BASE_WIDTH - mw) / 2
    local my = (Constants.BASE_HEIGHT - mh) / 2
    local bx = mx + 30
    local bw = mw - 60

    GameScreen.pauseButtons = {
        Button.new({
            x = bx, y = my + 78, w = bw, h = 46,
            icon = "rocket",
            label = "Continuar",
            primary = true,
            onClick = function()
                GameScreen.paused = false
            end
        }),
        Button.new({
            x = bx, y = my + 136, w = bw, h = 46,
            icon = "server",
            label = "Salvar Jogo",
            onClick = function()
                GameScreen.paused = false
                ScreenManager.set("slots", { mode = "save", returnTo = "game" })
            end
        }),
        Button.new({
            x = bx, y = my + 194, w = bw, h = 46,
            icon = "git",
            label = "Carregar Jogo",
            disabled = not Save.hasAnySlot(),
            onClick = function()
                GameScreen.paused = false
                ScreenManager.set("slots", { mode = "load", returnTo = "game" })
            end
        }),
        Button.new({
            x = bx, y = my + 252, w = bw, h = 46,
            label = "Sair para o Menu",
            danger = true,
            onClick = saveAndReturnToMenu
        })
    }
end

function GameScreen.openPause()
    GameScreen.paused = true
    buildPauseButtons()
end

function GameScreen.closePause()
    GameScreen.paused = false
end

function GameScreen.enter(params)
    params = params or {}
    GameScreen.paused = false
    GameScreen.pauseButtons = {}
    GameScreen.menuBtn = Button.new({
        x = 1140, y = 18, w = 100, h = 38,
        label = "Menu",
        onClick = GameScreen.openPause
    })
    GameScreen.optionBoxes = {}
    GameScreen.hoveredOption = nil
    GameScreen.minimizeBox = nil
    GameScreen.hoveredMinimize = false
    if params.preserveRun or PipelineRunner.hasLoadedSnapshot then
        PipelineRunner.hasLoadedSnapshot = false
    else
        PipelineRunner.loadPhase(State.selectedPhaseIndex or 1)
    end
end

function GameScreen:update(dt)
    if State.gameStatus == "victory" or State.gameStatus == "defeat" then
        ScreenManager.set("report")
        return
    end

    local mx, my = Viewport.getMousePosition()
    if GameScreen.paused then
        for _, btn in ipairs(GameScreen.pauseButtons) do
            btn:update(mx, my)
        end
        return
    end

    State.update(dt)
    PipelineRunner.update(dt)

    if GameScreen.menuBtn then
        GameScreen.menuBtn:update(mx, my)
    end

    -- Hover nas opções e no botão minimizar/restaurar do pop-up
    GameScreen.hoveredOption = nil
    GameScreen.hoveredMinimize = false
    local popup = PipelineRunner.activePopup
    if popup then
        if GameScreen.minimizeBox then
            local mb = GameScreen.minimizeBox
            if mx >= mb.x and mx <= mb.x + mb.w and my >= mb.y and my <= mb.y + mb.h then
                GameScreen.hoveredMinimize = true
            end
        end
        if not popup.minimized then
            local wrongMap = popup.job and popup.job.triedWrongOptions or {}
            for i, box in ipairs(GameScreen.optionBoxes) do
                if not wrongMap[i] and mx >= box.x and mx <= box.x + box.w and my >= box.y and my <= box.y + box.h then
                    GameScreen.hoveredOption = i
                    break
                end
            end
        end
    end
end

function GameScreen:mousepressed(x, y, button)
    if button ~= 1 then return end

    if GameScreen.paused then
        for _, btn in ipairs(GameScreen.pauseButtons) do
            if btn:mousepressed(x, y, button) then
                return
            end
        end
        return
    end

    if GameScreen.menuBtn and GameScreen.menuBtn:mousepressed(x, y, button) then
        return
    end

    local popup = PipelineRunner.activePopup
    if popup then
        if GameScreen.minimizeBox then
            local mb = GameScreen.minimizeBox
            if x >= mb.x and x <= mb.x + mb.w and y >= mb.y and y <= mb.y + mb.h then
                PipelineRunner.togglePopupMinimized()
                return
            end
        end
        if not popup.minimized then
            for i, box in ipairs(GameScreen.optionBoxes) do
                if x >= box.x and x <= box.x + box.w and y >= box.y and y <= box.y + box.h then
                    PipelineRunner.selectOption(i)
                    return
                end
            end
        end
    end
end

function GameScreen:keypressed(key)
    if GameScreen.paused then
        if key == "escape" then
            GameScreen.closePause()
        end
        return
    end

    if key == "f5" then
        local lastSlot = Save.getLastUsedSlot()
        if lastSlot then
            if Save.saveToSlot(lastSlot) then
                Toast.show("Jogo salvo no Slot " .. tostring(lastSlot) .. "!", "passed", Constants.COLORS.SUCCESS)
            end
        else
            ScreenManager.set("slots", { mode = "save", returnTo = "game" })
        end
        return
    elseif key == "f9" then
        ScreenManager.set("slots", { mode = "load", returnTo = "game" })
        return
    end

    if key == "escape" then
        GameScreen.openPause()
        return
    end

    local popup = PipelineRunner.activePopup
    if popup then
        if key == "tab" or key == "m" then
            PipelineRunner.togglePopupMinimized()
            return
        end
        if not popup.minimized then
            if key == "a" then PipelineRunner.selectOption(1)
            elseif key == "b" then PipelineRunner.selectOption(2)
            elseif key == "c" then PipelineRunner.selectOption(3)
            elseif key == "d" then PipelineRunner.selectOption(4)
            end
        end
    end
end

local function drawTopBar()
    local lg = love.graphics
    local c = Constants.COLORS
    local phase = PipelineRunner.phase

    -- Barra superior branca
    Renderer.drawCard(0, 0, Constants.BASE_WIDTH, 74, 0, c.BG_SURFACE, c.BORDER, 1, true)

    -- Indicador de Fase + Dots visuais
    local badgeText = string.format("FASE %d/%d", State.currentPhaseIndex, State.totalPhases)
    Renderer.drawBadge(40, 14, badgeText, c.PRIMARY, c.PRIMARY_SOFT, Fonts.get(12))

    -- Dots de progresso das 4 fases
    for i = 1, State.totalPhases do
        local dx = 132 + (i - 1) * 20
        local dy = 26
        if i < State.currentPhaseIndex then
            Icons.drawStatus("passed", dx, dy, 7, 0)
        elseif i == State.currentPhaseIndex then
            lg.setColor(c.PRIMARY)
            lg.circle("fill", dx, dy, 7)
            lg.setColor(1, 1, 1, 1)
            lg.circle("fill", dx, dy, 2.5)
        else
            lg.setColor(c.BORDER_STRONG)
            lg.circle("line", dx, dy, 6)
        end
    end

    -- Badge de Dificuldade da Fase
    if phase and phase.difficulty then
        local diffFg, diffBg = c.SUCCESS, c.SUCCESS_SOFT
        if phase.difficulty == "Medio" then
            diffFg, diffBg = c.PRIMARY, c.PRIMARY_SOFT
        elseif phase.difficulty == "Dificil" then
            diffFg, diffBg = c.WARNING, c.WARNING_SOFT
        elseif phase.difficulty == "Expert" then
            diffFg, diffBg = c.DANGER, c.DANGER_SOFT
        end
        Renderer.drawBadge(215, 14, "Nivel: " .. phase.difficulty, diffFg, diffBg, Fonts.get(11))
    end

    -- Nome da Fase e Branch
    Fonts.set(16)
    lg.setColor(c.TEXT_MAIN)
    lg.print(phase and phase.name or "Pipeline", 40, 44)

    if phase then
        Fonts.set(12)
        Icons.drawJobIcon("git", 345, 52, 15, c.TEXT_DIM)
        lg.setColor(c.TEXT_DIM)
        lg.print(phase.branch, 358, 45)
    end

    -- Medidor de Estabilidade (Saúde)
    local healthX, healthY = 560, 18
    local healthCol = c.SUCCESS
    if State.health < 35 then
        healthCol = c.DANGER
    elseif State.health < 65 then
        healthCol = c.WARNING
    end

    Icons.drawJobIcon("heart", healthX + 12, healthY + 18, 22, healthCol)
    Fonts.set(12)
    lg.setColor(c.TEXT_DIM)
    lg.print("Estabilidade", healthX + 32, healthY + 2)
    Fonts.set(14)
    lg.setColor(healthCol)
    lg.print(string.format("%d%%", State.health), healthX + 185, healthY)
    Renderer.drawProgressBar(healthX + 32, healthY + 22, 190, 10, State.health, healthCol, c.BG_SUBTLE)

    -- Medidor de Pontuação
    local scoreX, scoreY = 835, 16
    local scoreNeg = State.score < 0
    local scoreBg = scoreNeg and c.DANGER_SOFT or c.PRIMARY_SOFT
    local scoreFg = scoreNeg and c.DANGER or c.PRIMARY
    Renderer.drawCard(scoreX, scoreY, 210, 42, 10, scoreBg, scoreFg, 1, false)
    Icons.drawJobIcon("trophy", scoreX + 24, scoreY + 21, 20, scoreFg)
    Fonts.set(12)
    lg.setColor(c.TEXT_DIM)
    lg.print("Pontos", scoreX + 46, scoreY + 5)
    Fonts.set(16)
    lg.setColor(scoreFg)
    lg.print(string.format("%d pts", State.score), scoreX + 46, scoreY + 20)

    if GameScreen.menuBtn then
        GameScreen.menuBtn:draw()
    end
end

local function drawPipelineGraph()
    local lg = love.graphics
    local c = Constants.COLORS
    local stages = PipelineRunner.stages
    local numStages = #stages
    if numStages == 0 then return end

    local cardX, cardY, cardW, cardH = 40, 96, 1200, 458
    Renderer.drawCard(cardX, cardY, cardW, cardH, 16, c.BG_SURFACE, c.BORDER, 1, true)

    -- Cabeçalho do grafo da Pipeline
    Fonts.set(15)
    lg.setColor(c.TEXT_MAIN)
    lg.print("Pipeline Graph", cardX + 28, cardY + 22)

    local pipeStatus = "Executando..."
    local pipeFg, pipeBg = c.PRIMARY, c.PRIMARY_SOFT
    if PipelineRunner.activePopup or PipelineRunner.pendingFailureJob then
        pipeStatus = "Falha no Job"
        pipeFg, pipeBg = c.DANGER, c.DANGER_SOFT
    elseif PipelineRunner.phaseComplete then
        pipeStatus = "Pipeline Aprovada"
        pipeFg, pipeBg = c.SUCCESS, c.SUCCESS_SOFT
    end
    Renderer.drawBadge(cardX + 155, cardY + 18, pipeStatus, pipeFg, pipeBg, Fonts.get(12))

    if PipelineRunner.phase then
        Fonts.set(12)
        lg.setColor(c.TEXT_DIM)
        lg.print(PipelineRunner.phase.subtitle, cardX + 310, cardY + 24)
    end

    lg.setColor(c.BORDER)
    lg.line(cardX + 24, cardY + 58, cardX + cardW - 24, cardY + 58)

    -- Layout das colunas de estágios
    local areaX = cardX + 44
    local areaW = cardW - 88
    local colGap = 48
    local jobW = math.floor((areaW - (numStages - 1) * colGap) / numStages)
    jobW = math.min(245, jobW)
    local totalUsedW = numStages * jobW + (numStages - 1) * colGap
    local startX = cardX + math.floor((cardW - totalUsedW) / 2)
    local stageTopY = cardY + 78
    local jobH = 98
    local jobGap = 22

    -- Calcula centros dos jobs para desenhar conectores antes dos cards
    local stageCenters = {}
    for sIdx, stage in ipairs(stages) do
        local sx = startX + (sIdx - 1) * (jobW + colGap)
        stageCenters[sIdx] = {}
        local totalJobsH = #stage.jobs * jobH + (#stage.jobs - 1) * jobGap
        local firstJobY = stageTopY + 34 + math.floor((310 - totalJobsH) / 2)
        for jIdx, job in ipairs(stage.jobs) do
            local jy = firstJobY + (jIdx - 1) * (jobH + jobGap)
            stageCenters[sIdx][jIdx] = {
                x = sx,
                y = jy,
                cx = sx + jobW / 2,
                cy = jy + jobH / 2
            }
        end
    end

    -- Conectores entre estágios
    for sIdx = 1, numStages - 1 do
        local prevStage = stages[sIdx]
        local currCenters = stageCenters[sIdx]
        local nextCenters = stageCenters[sIdx + 1]

        -- Cor da linha baseada no estado do estágio anterior
        local lineCol = c.BORDER_STRONG
        local allPassed = true
        local anyFailed = false
        for _, jb in ipairs(prevStage.jobs) do
            if jb.status == "failed" then anyFailed = true end
            if jb.status ~= "passed" then allPassed = false end
        end
        if anyFailed then lineCol = c.DANGER
        elseif allPassed then lineCol = c.SUCCESS end

        for _, c1 in ipairs(currCenters) do
            for _, c2 in ipairs(nextCenters) do
                Renderer.drawPipelineConnector(c1.x + jobW, c1.cy, c2.x, c2.cy, lineCol, 2.5)
            end
        end
    end

    -- Desenha cada Estágio e seus Jobs
    for sIdx, stage in ipairs(stages) do
        local sx = startX + (sIdx - 1) * (jobW + colGap)

        -- Título do Estágio
        Fonts.set(12)
        lg.setColor(c.TEXT_DIM)
        lg.print(string.upper(stage.name), sx + 6, stageTopY)

        for jIdx, job in ipairs(stage.jobs) do
            local pos = stageCenters[sIdx][jIdx]
            local jx, jy = pos.x, pos.y

            local fillCol = c.BG_SURFACE
            local borderCol = c.BORDER_STRONG
            local borderW = 1.5
            local statusLabel = "Aguardando"
            local statusCol = c.TEXT_MUTED

            if job.status == "running" then
                fillCol = { 245/255, 249/255, 1.0, 1.0 }
                borderCol = c.PRIMARY
                borderW = 2
                statusLabel = "Executando..."
                statusCol = c.PRIMARY
            elseif job.status == "passed" then
                fillCol = { 247/255, 254/255, 249/255, 1.0 }
                borderCol = c.SUCCESS
                borderW = 2
                statusLabel = "Passou"
                statusCol = c.SUCCESS
            elseif job.status == "failed" then
                fillCol = { 1.0, 246/255, 246/255, 1.0 }
                borderCol = c.DANGER
                borderW = 2
                statusLabel = "Falhou!"
                statusCol = c.DANGER
            end

            Renderer.drawCard(jx, jy, jobW, jobH, 12, fillCol, borderCol, borderW, true)

            -- Ícone de Status estilo GitLab (V verde / X vermelho / Spinner azul)
            Icons.drawStatus(job.status, jx + 26, jy + 36, 13, PipelineRunner.time)

            -- Ícone temático do job no canto direito
            Icons.drawJobIcon(job.icon, jx + jobW - 24, jy + 26, 18, borderCol)

            -- Nome do Job
            Fonts.set(14)
            lg.setColor(c.TEXT_MAIN)
            lg.print(job.name, jx + 48, jy + 20)

            -- Status curto
            Fonts.set(12)
            lg.setColor(statusCol)
            lg.print(statusLabel, jx + 48, jy + 42)

            -- Barra de progresso na base do job card
            local barPct = 0
            if job.status == "running" then
                barPct = job.progress * 100
            elseif job.status == "passed" or job.status == "failed" then
                barPct = 100
            end
            Renderer.drawProgressBar(jx + 14, jy + jobH - 18, jobW - 28, 6, barPct, statusCol, c.BG_SUBTLE)
        end
    end

    -- Banner de Fase Concluída
    if PipelineRunner.phaseComplete then
        Renderer.drawCard(cardX + 340, cardY + cardH - 58, 520, 42, 10, c.SUCCESS_SOFT, c.SUCCESS, 1.5, false)
        Icons.drawStatus("passed", cardX + 368, cardY + cardH - 37, 11, 0)
        Fonts.set(14)
        lg.setColor(c.SUCCESS)
        local msg = (State.singlePhaseMode or State.currentPhaseIndex >= State.totalPhases)
            and "Pipeline concluida! Gerando relatorio..."
            or "Fase concluida! Carregando proxima pipeline..."
        lg.print(msg, cardX + 390, cardY + cardH - 46)
    end
end

local function drawBottomStrip()
    local lg = love.graphics
    local c = Constants.COLORS

    -- Card esquerdo: Status do Runner
    Renderer.drawCard(40, 574, 410, 114, 14, c.BG_SURFACE, c.BORDER, 1, true)
    Fonts.set(13)
    lg.setColor(c.TEXT_DIM)
    lg.print("Status do Runner", 64, 592)

    local statusIcon = "running"
    local statusText = "Executando estagios da pipeline..."
    local failedPopup = PipelineRunner.activePopup
    local failedJob = (failedPopup and failedPopup.job) or PipelineRunner.pendingFailureJob
    if failedJob then
        statusIcon = "failed"
        local ctx = (failedJob.failure and failedJob.failure.context) or "Resolva a falha no pop-up."
        statusText = failedJob.name .. ": " .. ctx
    elseif PipelineRunner.phaseComplete then
        statusIcon = "passed"
        statusText = "Deploy da fase aprovado com sucesso!"
    end

    Icons.drawStatus(statusIcon, 78, 642, 15, PipelineRunner.time)
    Fonts.set(13)
    lg.setColor(c.TEXT_MAIN)
    lg.printf(statusText, 106, 622, 325, "left")

    -- Card direito: Histórico visual compacto (Chips)
    Renderer.drawCard(470, 574, 770, 114, 14, c.BG_SURFACE, c.BORDER, 1, true)
    Fonts.set(13)
    lg.setColor(c.TEXT_DIM)
    lg.print("Atividade Recente", 494, 592)

    if #State.recentEvents == 0 then
        Fonts.set(13)
        lg.setColor(c.TEXT_MUTED)
        lg.print("Aguardando eventos dos jobs...", 494, 634)
    else
        local chipX = 494
        local chipY = 626
        for i, ev in ipairs(State.recentEvents) do
            if chipX > 1060 then break end
            local fg, bg = c.SUCCESS, c.SUCCESS_SOFT
            if ev.status == "failed" then
                fg, bg = c.DANGER, c.DANGER_SOFT
            elseif ev.status == "warning" then
                fg, bg = c.WARNING, c.WARNING_SOFT
            end
            local f = Fonts.get(12)
            local tw = f:getWidth(ev.label)
            local cw = tw + 40
            Renderer.drawCard(chipX, chipY, cw, 34, 17, bg, fg, 1, false)
            Icons.drawStatus(ev.status, chipX + 18, chipY + 17, 8, 0)
            Fonts.set(12)
            lg.setColor(fg)
            lg.print(ev.label, chipX + 32, chipY + 9)
            chipX = chipX + cw + 10
        end
    end
end

local function drawFailureModal()
    local popup = PipelineRunner.activePopup
    if not popup then
        GameScreen.minimizeBox = nil
        return
    end

    local lg = love.graphics
    local c = Constants.COLORS
    local failure = popup.failure
    local job = popup.job

    -- Estado minimizado: barra compacta para permitir visualizar a pipeline inteira
    if popup.minimized then
        local bw, bh = 460, 44
        local bx = math.floor((Constants.BASE_WIDTH - bw) / 2)
        local by = 496
        GameScreen.minimizeBox = { x = bx, y = by, w = bw, h = bh }

        local isHov = GameScreen.hoveredMinimize
        Renderer.drawCard(bx, by, bw, bh, 22, isHov and c.DANGER_SOFT or c.BG_SURFACE, c.DANGER, 2, true)
        Icons.drawStatus("failed", bx + 24, by + 22, 10, PipelineRunner.time)

        Fonts.set(13)
        lg.setColor(c.TEXT_MAIN)
        lg.print("Falha em " .. job.name, bx + 44, by + 13)

        Renderer.drawBadge(bx + bw - 148, by + 9, "Abrir Pop-up [Tab]", c.TEXT_ON_DARK, c.PRIMARY, Fonts.get(11))
        return
    end

    -- Backdrop escuro suave
    lg.setColor(c.MODAL_BACKDROP)
    lg.rectangle("fill", 0, 0, Constants.BASE_WIDTH, Constants.BASE_HEIGHT)

    -- Shake ao escolher opção ruim
    local shakeX = 0
    if popup.shakeTimer > 0 then
        shakeX = math.sin(popup.shakeTimer * 55) * 8
    end

    local mw, mh = 760, 578
    local mx = math.floor((Constants.BASE_WIDTH - mw) / 2) + shakeX
    local my = math.floor((Constants.BASE_HEIGHT - mh) / 2)

    Renderer.drawCard(mx, my, mw, mh, 16, c.BG_SURFACE, c.DANGER, 2, true)

    -- Botão Minimizar no topo direito do modal
    local minW, minH = 126, 30
    local minX, minY = mx + mw - minW - 24, my + 20
    GameScreen.minimizeBox = { x = minX, y = minY, w = minW, h = minH }
    local minHov = GameScreen.hoveredMinimize
    Renderer.drawCard(minX, minY, minW, minH, 8, minHov and c.PRIMARY_SOFT or c.BG_SUBTLE, minHov and c.PRIMARY or c.BORDER_STRONG, 1, false)
    Fonts.set(12)
    lg.setColor(minHov and c.PRIMARY or c.TEXT_DIM)
    lg.print("_  Minimizar", minX + 18, minY + 7)

    -- Cabeçalho visual da falha
    Icons.drawSystemIllustration(failure.icon or "alert", mx + 58, my + 56, 58, PipelineRunner.time)

    Renderer.drawBadge(mx + 108, my + 18, "JOB FALHOU: " .. job.name, c.DANGER, c.DANGER_SOFT, Fonts.get(12))

    Fonts.set(19)
    lg.setColor(c.TEXT_MAIN)
    lg.print(failure.title, mx + 108, my + 48)

    -- Pequeno contexto do que falhou
    if failure.context then
        Fonts.set(12)
        lg.setColor(c.TEXT_DIM)
        lg.printf(failure.context, mx + 108, my + 74, mw - 140, "left")
    end

    -- Linha curta de log do erro
    Renderer.drawCard(mx + 30, my + 114, mw - 60, 34, 8, c.BG_SUBTLE, c.BORDER, 1, false)
    Fonts.set(12)
    lg.setColor(c.DANGER)
    lg.print(failure.log, mx + 44, my + 123)

    -- Banner de feedback caso tenha agravado o problema na tentativa anterior
    local optionsStartY = my + 190
    if popup.feedback then
        Renderer.drawCard(mx + 30, my + 158, mw - 60, 36, 8, c.DANGER_SOFT, c.DANGER, 1.5, false)
        Icons.drawStatus("failed", mx + 50, my + 176, 9, 0)
        Fonts.set(12)
        lg.setColor(c.DANGER)
        lg.print(popup.feedback, mx + 68, my + 168)
        optionsStartY = my + 206
    else
        Fonts.set(13)
        lg.setColor(c.TEXT_DIM)
        lg.print("Escolha uma acao para recuperar a pipeline:", mx + 30, my + 162)
        optionsStartY = my + 190
    end

    -- 4 Alternativas clicáveis (A, B, C, D)
    local letters = { "A", "B", "C", "D" }
    GameScreen.optionBoxes = {}
    local optW = mw - 60
    local optH = 74
    local optGap = 10

    for i, opt in ipairs(failure.options) do
        local ox = mx + 30
        local oy = optionsStartY + (i - 1) * (optH + optGap)
        GameScreen.optionBoxes[i] = { x = ox, y = oy, w = optW, h = optH }

        local isDisabled = (job.triedWrongOptions and job.triedWrongOptions[i]) == true
        local isHovered = (not isDisabled) and (GameScreen.hoveredOption == i)
        local bgCol = isDisabled and c.BG_SUBTLE or (isHovered and c.PRIMARY_SOFT or c.BG_CARD_HOVER)
        local borderCol = isDisabled and c.BORDER or (isHovered and c.PRIMARY or c.BORDER_STRONG)

        Renderer.drawCard(ox, oy, optW, optH, 12, bgCol, borderCol, isHovered and 2 or 1, false)

        -- Letra da alternativa [A] [B] [C] [D]
        local numBg = isDisabled and c.BG_SUBTLE or (isHovered and c.PRIMARY or c.BG_SURFACE)
        local numFg = isDisabled and c.TEXT_MUTED or (isHovered and c.TEXT_ON_DARK or c.PRIMARY)
        local numBorder = isDisabled and c.BORDER_STRONG or c.PRIMARY
        Renderer.drawCard(ox + 16, oy + 18, 36, 36, 10, numBg, numBorder, 1.5, false)
        Fonts.set(15)
        lg.setColor(numFg)
        local letter = letters[i] or tostring(i)
        local lw = Fonts.get(15):getWidth(letter)
        lg.print(letter, ox + 16 + math.floor((36 - lw) / 2), oy + 26)

        -- Texto da alternativa
        Fonts.set(14)
        lg.setColor(isDisabled and c.TEXT_MUTED or c.TEXT_MAIN)
        lg.print(opt.label, ox + 66, oy + 14)

        Fonts.set(12)
        lg.setColor(isDisabled and c.TEXT_MUTED or c.TEXT_DIM)
        lg.print(opt.hint, ox + 66, oy + 39)

        if isDisabled then
            Renderer.drawBadge(ox + optW - 108, oy + 22, "Ja tentada", c.DANGER, c.DANGER_SOFT, Fonts.get(11))
        end
    end
end

local function drawPauseModal()
    if not GameScreen.paused then return end
    local lg = love.graphics
    local c = Constants.COLORS

    lg.setColor(c.MODAL_BACKDROP)
    lg.rectangle("fill", 0, 0, Constants.BASE_WIDTH, Constants.BASE_HEIGHT)

    local mw, mh = 360, 324
    local mx = (Constants.BASE_WIDTH - mw) / 2
    local my = (Constants.BASE_HEIGHT - mh) / 2
    Renderer.drawCard(mx, my, mw, mh, 16, c.BG_SURFACE, c.PRIMARY, 2, true)

    Fonts.set(22)
    lg.setColor(c.TEXT_MAIN)
    lg.printf("Jogo Pausado", mx, my + 24, mw, "center")

    Fonts.set(14)
    for _, btn in ipairs(GameScreen.pauseButtons) do
        btn:draw()
    end
end

function GameScreen:draw()
    Renderer.drawSubtleGrid(Constants.BASE_WIDTH, Constants.BASE_HEIGHT, 48)
    drawTopBar()
    drawPipelineGraph()
    drawBottomStrip()
    drawFailureModal()
    drawPauseModal()
end

return GameScreen
