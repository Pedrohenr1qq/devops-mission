-- Quadro Kanban de Crises e Gestão Ágil
local State = require("src.game.state")
local Audio = require("src.audio")
local Toast = require("src.ui.toast")
local Constants = require("src.constants")

local Kanban = {
    wipLimit = Constants.GAMEPLAY.KANBAN_WIP_LIMIT,
    todo = {},
    doing = {},
    done = {},
    ticketPool = {
        { tag = "BUG #1024", severity = "critical", title = "Memory leak no cache Redis", assignee = "Dev Pleno", points = 40, health = 8, rage = -10 },
        { tag = "CVE-2026", severity = "warning", title = "Vulnerabilidade em lib crypto", assignee = "SecOps", points = 30, health = 5, rage = -8 },
        { tag = "STORY #89", severity = "feature", title = "Nova API de Checkout Pix", assignee = "PO / Dev", points = 50, health = 6, rage = -12 },
        { tag = "HOTFIX", severity = "critical", title = "Crash no Pool do PostgreSQL", assignee = "Dev Sênior", points = 45, health = 10, rage = -15 },
        { tag = "TASK #412", severity = "feature", title = "Rastreamento OpenTelemetry", assignee = "Arquiteto", points = 35, health = 5, rage = -5 },
        { tag = "BUG #2048", severity = "critical", title = "Timeout no Gateway Nginx 504", assignee = "SRE Jr", points = 40, health = 8, rage = -10 },
        { tag = "SECURITY", severity = "warning", title = "Renovação de certificado SSL", assignee = "SecOps", points = 25, health = 4, rage = -6 },
        { tag = "STORY #95", severity = "feature", title = "Fila de processamento Kafka", assignee = "Tech Lead", points = 55, health = 7, rage = -10 }
    }
}

function Kanban.reset()
    Kanban.todo = {
        { tag = "BUG #1024", severity = "critical", title = "Memory leak no cache Redis", assignee = "Dev Pleno", points = 40, health = 8, rage = -10 },
        { tag = "CVE-2026", severity = "warning", title = "Vulnerabilidade em lib crypto", assignee = "SecOps", points = 30, health = 5, rage = -8 },
        { tag = "STORY #89", severity = "feature", title = "Nova API Checkout Pix", assignee = "PO / Dev", points = 50, health = 6, rage = -12 }
    }
    Kanban.doing = {
        { tag = "HOTFIX", severity = "critical", title = "Crash no Pool PostgreSQL", assignee = "Dev Sênior", points = 45, health = 10, rage = -15 },
        { tag = "TASK #412", severity = "feature", title = "Logs OpenTelemetry", assignee = "Arquiteto", points = 35, health = 5, rage = -5 }
    }
    Kanban.done = {
        { tag = "MERGED", severity = "done", title = "Otimização de queries SQL", assignee = "deploy: v1.12.0" },
        { tag = "MERGED", severity = "done", title = "Ingress Nginx SSL Setup", assignee = "deploy: v1.11.9" }
    }
end

function Kanban.startTask(index)
    local card = Kanban.todo[index]
    if not card then return false end

    -- Validação pedagógica do limite de WIP (Work in Progress)
    if #Kanban.doing >= Kanban.wipLimit then
        Audio.playSfx("test_fail")
        Toast.show("LIMITE DE WIP EXCEDIDO (" .. Kanban.wipLimit .. ")! Conclua tarefas em andamento primeiro.", "[WIP]", Constants.COLORS.AMBER)
        State.addLog("WARN", "Tentativa de puxar card violou o limite de WIP (" .. Kanban.wipLimit .. ").", "AMBER")
        return false
    end

    table.remove(Kanban.todo, index)
    table.insert(Kanban.doing, card)
    Audio.playSfx("click")
    State.addLog("TASK", "Card iniciado em execução: " .. card.title, "CYAN")
    return true
end

function Kanban.resolveTask(index)
    local card = Kanban.doing[index]
    if not card then return false end

    table.remove(Kanban.doing, index)
    table.insert(Kanban.done, 1, {
        tag = "MERGED",
        severity = "done",
        title = card.title,
        assignee = "deploy: v1." .. (12 + #Kanban.done) .. ".0"
    })

    State.updateMetrics(card.health or 6, card.rage or -8, 1, card.points or 35)
    Audio.playSfx("ticket_done")
    State.addLog("MERGE", string.format("Card concluído: '%s' (+%d pts)", card.title, card.points or 35), "EMERALD")
    Toast.show("TICKET RESOLVIDO: " .. card.title, "[DONE]", Constants.COLORS.EMERALD)

    -- Repõe o backlog de tarefas automaticamente a partir do pool
    if #Kanban.todo < 3 then
        local nextCard = Kanban.ticketPool[math.random(1, #Kanban.ticketPool)]
        table.insert(Kanban.todo, nextCard)
    end

    return true
end

return Kanban
