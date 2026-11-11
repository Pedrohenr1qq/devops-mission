-- Tela 1: Tela de Início (Inspiração Persona 5 + Terminal SRE)
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Button = require("src.ui.button")
local ScreenManager = require("src.screens.screen_manager")
local State = require("src.game.state")
local Incidents = require("src.game.incidents")
local Toast = require("src.ui.toast")

local TitleScreen = {
    buttons = {},
    terminalLogs = {
        { time = "19:24:02", tag = "INFO", text = "lua_vm: Love2D runtime boot OK", color = "CYAN" },
        { time = "19:24:04", tag = "OK", text = "CI/CD runner docker://alpine-node:20 spawned", color = "EMERALD" },
        { time = "19:24:07", tag = "WARN", text = "git commit #f7a912: 'hotfix no controller sem testes unitarios'", color = "AMBER" },
        { time = "19:24:11", tag = "FATAL", text = "unhandled exception: nil pointer dereference in auth.lua:84", color = "CRIMSON" },
        { time = "19:24:12", tag = "ALERT", text = "Healthcheck failed for service [auth-api] - 3 retries exhausted", color = "CRIMSON" },
        { time = "19:24:15", tag = "WARN", text = "Kubernetes scheduler attempting auto-rollback...", color = "AMBER" }
    },
    logTimer = 0,
    cursorBlink = 0
}

function TitleScreen.enter()
    TitleScreen.buttons = {
        Button.new({
            x = 70, y = 330, w = 360, h = 48,
            num = "01", label = "Iniciar Missão [Sprint 01]",
            primary = true,
            onClick = function()
                State.reset()
                ScreenManager.set("game")
            end
        }),
        Button.new({
            x = 70, y = 390, w = 360, h = 48,
            num = "02", label = "Simular Incidente P1",
            onClick = function()
                State.reset()
                ScreenManager.set("game")
                Incidents.triggerSimulated()
            end
        }),
        Button.new({
            x = 70, y = 450, w = 360, h = 48,
            num = "03", label = "Configurar Pipeline CI/CD",
            onClick = function()
                Toast.show("Pipeline CI/CD configurada com 5 estagios ativos.", "[CI]", Constants.COLORS.CYAN)
            end
        }),
        Button.new({
            x = 70, y = 510, w = 360, h = 48,
            num = "04", label = "Manual de Sobrevivência SRE",
            onClick = function()
                ScreenManager.set("manual")
            end
        })
    }
end

function TitleScreen:update(dt)
    local mx, my = love.mouse.getPosition()
    for _, btn in ipairs(TitleScreen.buttons) do
        btn:update(mx, my)
    end

    TitleScreen.logTimer = TitleScreen.logTimer + dt
    TitleScreen.cursorBlink = (TitleScreen.cursorBlink + dt * 2) % 1.0

    -- Adiciona log dinâmico a cada 4 segundos no terminal preview
    if TitleScreen.logTimer >= 4.0 then
        TitleScreen.logTimer = 0
        local pool = {
            { tag = "TRACE", text = "prometheus: scrape target latency 14ms", color = "TEXT_DIM" },
            { tag = "K8S", text = "pod/checkout-api-7b89f status: Running (2/2)", color = "EMERALD" },
            { tag = "INGRESS", text = "nginx-proxy: 14.820 req/sec | HTTP 200: 98.4%", color = "CYAN" },
            { tag = "WARN", text = "memory consumption reaching 84% on node-worker-02", color = "AMBER" }
        }
        local item = pool[math.random(1, #pool)]
        table.insert(TitleScreen.terminalLogs, {
            time = os.date("%H:%M:%S"),
            tag = item.tag,
            text = item.text,
            color = item.color
        })
        if #TitleScreen.terminalLogs > 8 then
            table.remove(TitleScreen.terminalLogs, 1)
        end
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
    if key == "space" or key == "1" or key == "2" or key == "return" then
        State.reset()
        ScreenManager.set("game")
    elseif key == "3" then
        Toast.show("Pipeline CI/CD carregada com sucesso.", "[CI]", Constants.COLORS.CYAN)
    elseif key == "4" or key == "m" then
        ScreenManager.set("manual")
    end
end

function TitleScreen:draw()
    local lg = love.graphics
    local c = Constants.COLORS

    -- Top Meta Info
    lg.setColor(c.TEXT_DIM)
    lg.print("INCIDENT SRE // SEV-1 ACTIVE // ON-CALL ROTATION", 70, 25)
    lg.setColor(c.CYAN)
    lg.print("ENGINE: LÖVE 2D (Lua 5.1 / JIT) | BUILD: v1.0.0-mvp", 840, 25)

    -- Divisor sutil
    lg.setColor(c.BORDER_TECH)
    lg.line(70, 48, 1210, 48)

    -- LEFT: Hero Brand & Slanted Persona 5 Menu
    lg.setColor(c.CYAN)
    lg.print("ENGENHARIA DE SOFTWARE // SIMULADOR DE OPERAÇÕES", 70, 80)

    -- Título Glitch / Neon
    lg.setColor(c.TEXT_MAIN)
    lg.setFont(love.graphics.newFont(38))
    lg.print("DEVOPS", 70, 105)
    lg.setColor(c.CRIMSON)
    lg.print("MISSION", 70, 148)

    -- Descrição
    lg.setFont(love.graphics.newFont(13))
    lg.setColor(c.TEXT_DIM)
    local desc = "Codificar é fácil. Fazer o deploy em produção às 18h de uma sexta-feira sem quebrar o banco de dados é onde nascem as lendas. Salve os servidores antes da Sprint expirar!"
    lg.printf(desc, 70, 215, 460, "left")

    -- Botões de Ação
    lg.setFont(love.graphics.newFont(14))
    for _, btn in ipairs(TitleScreen.buttons) do
        btn:draw()
    end

    -- RIGHT: Terminal SRE Monitor Card
    local termX, termY, termW, termH = 590, 75, 620, 520
    Renderer.drawSlantedBox(termX, termY, termW, termH, 10, c.BG_SURFACE, c.BORDER_TECH, 1)

    -- Terminal Top Bar
    lg.setColor(c.BG_CARD)
    lg.rectangle("fill", termX + 2, termY + 2, termW - 4, 32)
    -- Dots
    lg.setColor(c.CRIMSON)
    lg.circle("fill", termX + 18, termY + 18, 5)
    lg.setColor(c.AMBER)
    lg.circle("fill", termX + 34, termY + 18, 5)
    lg.setColor(c.EMERALD)
    lg.circle("fill", termX + 50, termY + 18, 5)
    -- Title
    lg.setColor(c.TEXT_DIM)
    lg.setFont(love.graphics.newFont(12))
    lg.print("sre-core-terminal // production-cluster-04", termX + 70, termY + 11)

    -- Live Incident Alert Card
    local alertX, alertY, alertW, alertH = termX + 18, termY + 48, termW - 36, 110
    Renderer.drawSlantedBox(alertX, alertY, alertW, alertH, 6, { 0.18, 0.03, 0.07, 0.9 }, c.BORDER_HOT, 1)

    Renderer.drawBadge(alertX + 14, alertY + 12, "P1 - CRÍTICO", c.CRIMSON, { 0.35, 0.05, 0.1, 0.9 })
    lg.setColor(c.AMBER)
    lg.print("TEMPO RESTANTE: 03:00", alertX + alertW - 170, alertY + 14)

    lg.setColor(c.TEXT_MAIN)
    lg.setFont(love.graphics.newFont(14))
    lg.print("Crash no Pod de Autenticação (OAuth2)", alertX + 14, alertY + 45)

    lg.setColor(c.TEXT_DIM)
    lg.setFont(love.graphics.newFont(12))
    lg.print("Taxa de Erro 500: ", alertX + 14, alertY + 76)
    lg.setColor(c.CRIMSON)
    lg.print("42.8%", alertX + 130, alertY + 76)

    lg.setColor(c.TEXT_DIM)
    lg.print("Clientes Afetados: ", alertX + 240, alertY + 76)
    lg.setColor(c.AMBER)
    lg.print("14.290", alertX + 360, alertY + 76)

    -- Terminal Stream Logs
    local logBoxY = alertY + alertH + 18
    lg.setColor(c.BG_CARD)
    lg.rectangle("fill", termX + 18, logBoxY, termW - 36, 280, 4, 4)
    lg.setColor(c.BORDER_CARD)
    lg.rectangle("line", termX + 18, logBoxY, termW - 36, 280, 4, 4)

    lg.setFont(love.graphics.newFont(11))
    local lineY = logBoxY + 12
    for _, logLine in ipairs(TitleScreen.terminalLogs) do
        lg.setColor(c.TEXT_MUTED)
        lg.print("[" .. logLine.time .. "]", termX + 26, lineY)

        local tagCol = c[logLine.color] or c.CYAN
        lg.setColor(tagCol)
        lg.print(string.format("[%-5s]", logLine.tag), termX + 90, lineY)

        lg.setColor(c.TEXT_MAIN)
        lg.print(logLine.text, termX + 155, lineY)

        lineY = lineY + 28
    end

    -- Prompt inferior do terminal
    lg.setColor(c.TEXT_DIM)
    lg.print("STATUS: ", termX + 26, termY + termH - 32)
    lg.setColor(c.CRIMSON)
    lg.print("ALERTA VERMELHO", termX + 80, termY + termH - 32)

    lg.setColor(c.CYAN)
    local promptText = "PRESSIONE [ESPACO] OU [1] PARA ENTRAR NA SPRINT"
    if TitleScreen.cursorBlink > 0.5 then
        promptText = promptText .. " _"
    end
    lg.print(promptText, termX + 230, termY + termH - 32)

    -- Bottom Ticker Footer
    lg.setColor(c.BORDER_TECH)
    lg.line(70, 675, 1210, 675)

    lg.setColor(c.TEXT_DIM)
    lg.setFont(love.graphics.newFont(11))
    lg.print("MEMORIA JVM: ", 70, 688)
    lg.setColor(c.CRIMSON)
    lg.print("92% CRITICA", 160, 688)

    lg.setColor(c.TEXT_DIM)
    lg.print("PIPELINE: ", 270, 688)
    lg.setColor(c.CYAN)
    lg.print("GITHUB ACTIONS / LOVE 2D", 335, 688)

    lg.setColor(c.TEXT_DIM)
    lg.print("OBJETIVO: ", 560, 688)
    lg.setColor(c.TEXT_MAIN)
    lg.print("Evitar downtime e zerar debitos tecnicos", 630, 688)

    lg.setColor(c.TEXT_MUTED)
    lg.print("DISCIPLINA: ENG. DE SOFTWARE // 2026", 960, 688)
end

return TitleScreen
