-- Tela 2: Dashboard de Gameplay (CI/CD Factory + Kanban + SRE Telemetry)
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Button = require("src.ui.button")
local ScreenManager = require("src.screens.screen_manager")
local State = require("src.game.state")
local CICD = require("src.game.cicd")
local Kanban = require("src.game.kanban")
local Modules = require("src.game.modules")
local Incidents = require("src.game.incidents")

local GameScreen = {
    hudButtons = {},
    sreButtons = {},
    moduleCardHover = nil,
    stageNodeHover = nil,
    kanbanHover = nil
}

function GameScreen.enter()
    -- Botões rápidos do Top HUD
    GameScreen.hudButtons = {
        Button.new({
            x = 1040, y = 14, w = 130, h = 34,
            label = "[!] Simular Falha", danger = true, slanted = false,
            onClick = function()
                Incidents.triggerSimulated()
            end
        }),
        Button.new({
            x = 1180, y = 14, w = 70, h = 34,
            label = "Menu", slanted = false,
            onClick = function()
                ScreenManager.set("title")
            end
        })
    }

    -- Botões táticos SRE do rodapé
    GameScreen.sreButtons = {
        Button.new({
            x = 30, y = 672, w = 190, h = 38,
            label = "[<<] Rollback Emergencial", danger = true, slanted = true,
            onClick = function()
                State.applyRollback()
            end
        }),
        Button.new({
            x = 230, y = 672, w = 170, h = 38,
            label = "[+] Escalar +3 Pods", primary = true, slanted = true,
            onClick = function()
                State.scalePods()
            end
        }),
        Button.new({
            x = 410, y = 672, w = 170, h = 38,
            label = "[CLR] Limpar Cache Redis", slanted = true,
            onClick = function()
                State.flushCache()
            end
        }),
        Button.new({
            x = 590, y = 672, w = 170, h = 38,
            label = "[DIAG] Rodar Diagnostico", slanted = true,
            onClick = function()
                State.runHealthCheck()
            end
        })
    }

    CICD.reset()
    Kanban.reset()
    Modules.reset()
    Incidents.reset()
end

function GameScreen:update(dt)
    -- Verifica vitória ou derrota
    if State.gameStatus == "victory" or State.gameStatus == "defeat" then
        ScreenManager.set("report")
        return
    end

    State.update(dt)
    CICD.update(dt)
    Incidents.update(dt)

    local mx, my = love.mouse.getPosition()
    for _, btn in ipairs(GameScreen.hudButtons) do
        btn:update(mx, my)
    end
    for _, btn in ipairs(GameScreen.sreButtons) do
        btn:update(mx, my)
    end
end

function GameScreen:mousepressed(x, y, button)
    if button ~= 1 then return end

    -- HUD Buttons
    for _, btn in ipairs(GameScreen.hudButtons) do
        if btn:mousepressed(x, y, button) then return end
    end

    -- SRE Action Buttons
    for _, btn in ipairs(GameScreen.sreButtons) do
        if btn:mousepressed(x, y, button) then return end
    end

    -- 1. Clique nos nós da esteira CI/CD
    -- Coordenadas dos 5 nós
    local nodeW = 100
    local nodeH = 75
    local nodeStartY = 110
    local startX = 40
    local spacing = 115

    for i = 1, 5 do
        local nx = startX + (i - 1) * spacing
        if x >= nx and x <= nx + nodeW and y >= nodeStartY and y <= nodeStartY + nodeH then
            if i == 2 then
                -- Corrigir testes unitários
                CICD.fixTests()
                return
            elseif i == 5 then
                -- Deploy em produção
                CICD.deployProduction()
                return
            end
        end
    end

    -- 2. Clique nos Módulos de Automação
    local modStartX = 40
    local modStartY = 245
    local modW = 138
    local modH = 70
    local modSpacing = 145

    for i, mod in ipairs(Modules.catalog) do
        local mxPos = modStartX + (i - 1) * modSpacing
        if x >= mxPos and x <= mxPos + modW and y >= modStartY and y <= modStartY + modH then
            Modules.buy(mod.id)
            return
        end
    end

    -- 3. Clique nos Cards do Kanban
    local kanbanStartX = 660
    local colW = 186
    local colGap = 12
    local cardStartY = 135
    local cardH = 75

    -- Coluna 1: A Fazer -> Mover para Em Execução
    local col1X = kanbanStartX
    for i, card in ipairs(Kanban.todo) do
        local cy = cardStartY + (i - 1) * (cardH + 10)
        if x >= col1X and x <= col1X + colW and y >= cy and y <= cy + cardH then
            Kanban.startTask(i)
            return
        end
    end

    -- Coluna 2: Em Execução -> Resolver e Deployar
    local col2X = kanbanStartX + colW + colGap
    for i, card in ipairs(Kanban.doing) do
        local cy = cardStartY + (i - 1) * (cardH + 10)
        if x >= col2X and x <= col2X + colW and y >= cy and y <= cy + cardH then
            Kanban.resolveTask(i)
            return
        end
    end
end

function GameScreen:keypressed(key)
    if key == "1" then
        ScreenManager.set("title")
    elseif key == "r" then
        State.applyRollback()
    elseif key == "s" then
        State.scalePods()
    elseif key == "f" then
        CICD.fixTests()
    elseif key == "d" or key == "space" then
        CICD.deployProduction()
    elseif key == "m" then
        ScreenManager.set("manual")
    end
end

function GameScreen:draw()
    local lg = love.graphics
    local c = Constants.COLORS

    -- ========================================================
    -- TOP HUD (TELEMETRIA E STATUS DA SPRINT)
    -- ========================================================
    Renderer.drawSlantedBox(20, 8, 1240, 50, 4, c.BG_SURFACE, c.BORDER_TECH, 1)

    -- Missão
    lg.setFont(love.graphics.newFont(10))
    lg.setColor(c.TEXT_DIM)
    lg.print("FASE 01 // SPRINT DE CRISIS", 35, 14)
    lg.setFont(love.graphics.newFont(14))
    lg.setColor(c.CYAN)
    lg.print("Black Friday Deploy", 35, 28)

    -- Medidores de Telemetria
    -- 1. Saúde do Servidor
    local hCol = State.health < 40 and c.CRIMSON or (State.health < 70 and c.AMBER or c.EMERALD)
    lg.setFont(love.graphics.newFont(10))
    lg.setColor(c.TEXT_DIM)
    lg.print("SAÚDE SERVIDOR", 220, 14)
    lg.setColor(hCol)
    lg.print(string.format("%d%%", State.health), 310, 14)
    Renderer.drawProgressBar(220, 28, 120, 12, State.health, hCol, c.BG_CARD, c.BORDER_CARD)

    -- 2. Frustração do Cliente
    local rCol = State.rage > 65 and c.CRIMSON or (State.rage > 35 and c.AMBER or c.EMERALD)
    lg.setColor(c.TEXT_DIM)
    lg.print("FRUSTRAÇÃO", 370, 14)
    lg.setColor(rCol)
    lg.print(string.format("%d%%", State.rage), 450, 14)
    Renderer.drawProgressBar(370, 28, 110, 12, State.rage, rCol, c.BG_CARD, c.BORDER_CARD)

    -- 3. Taxa de Deploys
    lg.setColor(c.TEXT_DIM)
    lg.print("DEPLOYS SPRINT", 510, 14)
    lg.setColor(c.CYAN)
    lg.print(string.format("%d/%d", State.deploysDone, State.targetDeploys), 600, 14)
    local deployPercent = (State.deploysDone / State.targetDeploys) * 100
    Renderer.drawProgressBar(510, 28, 120, 12, deployPercent, c.CYAN, c.BG_CARD, c.BORDER_CARD)

    -- 4. Timer da Sprint
    local mins = math.floor(State.sprintTimer / 60)
    local secs = math.floor(State.sprintTimer % 60)
    lg.setColor(c.AMBER)
    lg.setFont(love.graphics.newFont(14))
    lg.print(string.format("SPRINT: %02d:%02d", mins, secs), 670, 22)

    -- 5. Pontos de Dev
    lg.setColor(c.EMERALD)
    lg.print(string.format("DEV: %d pts", State.devPoints), 850, 22)

    -- Botões do HUD
    for _, btn in ipairs(GameScreen.hudButtons) do
        btn:draw()
    end

    -- ========================================================
    -- PAINEL ESQUERDO: ESTEIRA CI/CD & MÓDULOS & CONSOLE
    -- ========================================================
    local pLeftX, pLeftY, pLeftW, pLeftH = 20, 68, 620, 590
    Renderer.drawSlantedBox(pLeftX, pLeftY, pLeftW, pLeftH, 6, c.BG_SURFACE, c.BORDER_TECH, 1)

    lg.setFont(love.graphics.newFont(12))
    lg.setColor(c.CYAN)
    lg.print("ESTEIRA DE CI/CD // LINHA DE PRODUÇÃO AUTOMATIZADA", pLeftX + 16, pLeftY + 12)
    lg.setColor(c.EMERALD)
    lg.print("[ON] LUA PIPELINE ACTIVE", pLeftX + pLeftW - 190, pLeftY + 12)

    -- Linha de Esteira (Conveyor Belt)
    lg.setColor(c.BORDER_TECH)
    lg.line(pLeftX + 20, pLeftY + 80, pLeftX + pLeftW - 20, pLeftY + 80)

    -- Desenha os 5 Nós do Pipeline
    local nodeW = 105
    local nodeH = 75
    local nodeStartY = pLeftY + 42
    local startX = pLeftX + 20
    local spacing = 118

    local mx, my = love.mouse.getPosition()

    for i, stage in ipairs(CICD.stages) do
        local nx = startX + (i - 1) * spacing
        local isHovered = (mx >= nx and mx <= nx + nodeW and my >= nodeStartY and my <= nodeStartY + nodeH)

        local fillCol = c.BG_CARD
        local borderCol = c.BORDER_TECH
        local iconCol = c.TEXT_DIM

        if stage.state == "success" then
            borderCol = c.EMERALD
            iconCol = c.EMERALD
            fillCol = isHovered and { 0.0, 0.25, 0.15, 0.95 } or { 0.05, 0.14, 0.1, 0.85 }
        elseif stage.state == "danger" then
            borderCol = c.CRIMSON
            iconCol = c.CRIMSON
            fillCol = isHovered and { 0.35, 0.05, 0.1, 0.95 } or { 0.2, 0.03, 0.06, 0.85 }
        elseif stage.state == "running" then
            borderCol = c.CYAN
            iconCol = c.CYAN
            fillCol = isHovered and { 0.05, 0.2, 0.25, 0.95 } or { 0.04, 0.12, 0.18, 0.85 }
        elseif stage.state == "warning" then
            borderCol = c.AMBER
            iconCol = c.AMBER
            fillCol = isHovered and { 0.25, 0.18, 0.05, 0.95 } or { 0.15, 0.1, 0.03, 0.85 }
        end

        Renderer.drawSlantedBox(nx, nodeStartY, nodeW, nodeH, 4, fillCol, borderCol, isHovered and 2 or 1)

        -- Ícone
        lg.setFont(love.graphics.newFont(16))
        lg.setColor(iconCol)
        lg.print(stage.icon, nx + math.floor((nodeW - 16) / 2), nodeStartY + 8)

        -- Nome do estágio
        lg.setFont(love.graphics.newFont(11))
        lg.setColor(c.TEXT_MAIN)
        local nw = lg.getFont():getWidth(stage.name)
        lg.print(stage.name, nx + math.floor((nodeW - nw) / 2), nodeStartY + 30)

        -- Status
        lg.setFont(love.graphics.newFont(9))
        lg.setColor(iconCol)
        local sw = lg.getFont():getWidth(stage.status)
        lg.print(stage.status, nx + math.floor((nodeW - sw) / 2), nodeStartY + 48)

        -- Ação rápida indicada
        if i == 2 and stage.state == "danger" then
            lg.setColor(c.CRIMSON)
            lg.print("[CLIQUE: CORRIGIR]", nx + 6, nodeStartY + 60)
        elseif i == 5 then
            lg.setColor(c.CYAN)
            lg.print("[CLIQUE: DEPLOY]", nx + 10, nodeStartY + 60)
        end
    end

    -- ========================================================
    -- BANDEJA DE MÓDULOS DE AUTOMAÇÃO
    -- ========================================================
    local trayY = pLeftY + 130
    lg.setFont(love.graphics.newFont(11))
    lg.setColor(c.TEXT_DIM)
    lg.print("MÓDULOS DE AUTOMAÇÃO DISPONÍVEIS (CLIQUE PARA ACOPLAR)", pLeftX + 20, trayY)

    local modStartX = pLeftX + 20
    local modStartY = trayY + 22
    local modW = 138
    local modH = 74
    local modSpacing = 145

    for i, mod in ipairs(Modules.catalog) do
        local mxPos = modStartX + (i - 1) * modSpacing
        local isHovered = (mx >= mxPos and mx <= mxPos + modW and my >= modStartY and my <= modStartY + modH)

        local fillCol = mod.installed and { 0.05, 0.22, 0.12, 0.95 } or c.BG_CARD
        local borderCol = mod.installed and c.EMERALD or (isHovered and c.CYAN or c.BORDER_CARD)

        Renderer.drawSlantedBox(mxPos, modStartY, modW, modH, 4, fillCol, borderCol, 1)

        -- Tag e Custo
        lg.setFont(love.graphics.newFont(9))
        lg.setColor(c.CYAN)
        lg.print(mod.category, mxPos + 8, modStartY + 6)

        if mod.installed then
            lg.setColor(c.EMERALD)
            lg.print("ATIVO [OK]", mxPos + modW - 58, modStartY + 6)
        else
            lg.setColor(c.AMBER)
            lg.print(string.format("-%d PTS", mod.cost), mxPos + modW - 55, modStartY + 6)
        end

        -- Nome do módulo
        lg.setFont(love.graphics.newFont(11))
        lg.setColor(c.TEXT_MAIN)
        lg.print(mod.name, mxPos + 8, modStartY + 24)

        -- Descrição
        lg.setFont(love.graphics.newFont(8))
        lg.setColor(c.TEXT_DIM)
        lg.printf(mod.desc, mxPos + 8, modStartY + 42, modW - 16, "left")
    end

    -- ========================================================
    -- LIVE MINI CONSOLE DE LOGS
    -- ========================================================
    local consoleY = trayY + 110
    local consoleH = pLeftH - (consoleY - pLeftY) - 15
    lg.setColor(c.BG_DARK)
    lg.rectangle("fill", pLeftX + 20, consoleY, pLeftW - 40, consoleH, 4, 4)
    lg.setColor(c.BORDER_CARD)
    lg.rectangle("line", pLeftX + 20, consoleY, pLeftW - 40, consoleH, 4, 4)

    lg.setFont(love.graphics.newFont(11))
    local logY = consoleY + 10
    for _, l in ipairs(State.logs) do
        lg.setColor(c.TEXT_MUTED)
        lg.print("[" .. l.time .. "]", pLeftX + 30, logY)
        lg.setColor(l.color or c.CYAN)
        lg.print(string.format("[%s]", l.tag), pLeftX + 85, logY)
        lg.setColor(c.TEXT_MAIN)
        lg.print(l.msg, pLeftX + 155, logY)
        logY = logY + 20
    end

    -- ========================================================
    -- PAINEL DIREITO: QUADRO KANBAN DE CRISES
    -- ========================================================
    local pRightX, pRightY, pRightW, pRightH = 650, 68, 610, 590
    Renderer.drawSlantedBox(pRightX, pRightY, pRightW, pRightH, 6, c.BG_SURFACE, c.BORDER_TECH, 1)

    lg.setFont(love.graphics.newFont(12))
    lg.setColor(c.CYAN)
    lg.print("QUADRO KANBAN DE CRISES // SPRINT BACKLOG", pRightX + 16, pRightY + 12)
    lg.setColor(c.TEXT_DIM)
    lg.print(string.format("WIP LIMIT: %d", Kanban.wipLimit), pRightX + pRightW - 120, pRightY + 12)

    -- 3 Colunas Kanban
    local colW = 186
    local colGap = 12
    local kanbanY = pRightY + 40
    local colH = pRightH - 55

    local columns = {
        { name = "A Fazer (Bugs)", count = #Kanban.todo, list = Kanban.todo, hint = "Clique p/ Iniciar" },
        { name = "Em Execução", count = #Kanban.doing, list = Kanban.doing, hint = "Clique p/ Concluir" },
        { name = "Deploys OK", count = #Kanban.done, list = Kanban.done, hint = "Em Produção" }
    }

    for colIdx, col in ipairs(columns) do
        local cx = pRightX + 16 + (colIdx - 1) * (colW + colGap)
        -- Fundo da coluna
        lg.setColor(c.BG_CARD)
        lg.rectangle("fill", cx, kanbanY, colW, colH, 4, 4)
        lg.setColor(c.BORDER_CARD)
        lg.rectangle("line", cx, kanbanY, colW, colH, 4, 4)

        -- Header da Coluna
        lg.setFont(love.graphics.newFont(11))
        lg.setColor(c.TEXT_MAIN)
        lg.print(col.name, cx + 8, kanbanY + 8)
        Renderer.drawBadge(cx + colW - 32, kanbanY + 6, tostring(col.count), c.CYAN, { 0.1, 0.15, 0.25, 0.9 })

        -- Cards da Coluna
        local cardStartY = kanbanY + 36
        local cardH = 78
        for cardIdx, card in ipairs(col.list) do
            local cy = cardStartY + (cardIdx - 1) * (cardH + 10)
            if cy + cardH < kanbanY + colH then
                local isHovered = (mx >= cx + 6 and mx <= cx + colW - 6 and my >= cy and my <= cy + cardH)

                local cFill = isHovered and c.BG_CARD_HOVER or { 0.08, 0.11, 0.17, 0.95 }
                local cBorder = c.BORDER_CARD
                local tagCol = c.CYAN

                if card.severity == "critical" then
                    cBorder = c.BORDER_HOT
                    tagCol = c.CRIMSON
                elseif card.severity == "warning" then
                    cBorder = { 0.4, 0.3, 0.05, 0.7 }
                    tagCol = c.AMBER
                elseif card.severity == "done" then
                    cBorder = { 0.0, 0.4, 0.2, 0.7 }
                    tagCol = c.EMERALD
                end

                Renderer.drawSlantedBox(cx + 6, cy, colW - 12, cardH, 4, cFill, cBorder, isHovered and 2 or 1)

                -- Tag e Severidade
                lg.setFont(love.graphics.newFont(9))
                lg.setColor(tagCol)
                lg.print(card.tag, cx + 12, cy + 6)
                if card.severity == "critical" then
                    lg.print("CRÍTICO", cx + colW - 65, cy + 6)
                elseif card.severity == "warning" then
                    lg.print("MÉDIO", cx + colW - 55, cy + 6)
                end

                -- Título
                lg.setFont(love.graphics.newFont(10))
                lg.setColor(c.TEXT_MAIN)
                lg.printf(card.title, cx + 12, cy + 22, colW - 24, "left")

                -- Rodapé do Card
                lg.setFont(love.graphics.newFont(9))
                lg.setColor(c.TEXT_MUTED)
                lg.print(card.assignee or "DevOps", cx + 12, cy + cardH - 18)

                if card.points then
                    lg.setColor(c.EMERALD)
                    lg.print(string.format("+%d pts", card.points), cx + colW - 55, cy + cardH - 18)
                elseif card.severity == "done" then
                    lg.setColor(c.EMERALD)
                    lg.print("[OK] STABLE", cx + colW - 70, cy + cardH - 18)
                end
            end
        end
    end

    -- ========================================================
    -- BARRA INFERIOR DE AÇÕES TÁTICAS SRE
    -- ========================================================
    for _, btn in ipairs(GameScreen.sreButtons) do
        btn:draw()
    end

    -- Status engine dock
    lg.setFont(love.graphics.newFont(11))
    lg.setColor(c.TEXT_DIM)
    lg.print("LÖVE 2D ENGINE HOOKS: love.update(dt) / love.draw()", 800, 682)
    lg.setColor(c.EMERALD)
    lg.print(string.format("| FPS: %d", love.timer.getFPS()), 1170, 682)
end

return GameScreen
