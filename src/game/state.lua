-- Estado Centralizado e Desacoplado da Partida (DevOps Mission)
local Constants = require("src.constants")
local Audio = require("src.audio")
local Toast = require("src.ui.toast")

local State = {
    -- Telemetria principal
    health = Constants.GAMEPLAY.INITIAL_HEALTH,
    rage = Constants.GAMEPLAY.INITIAL_RAGE,
    devPoints = Constants.GAMEPLAY.INITIAL_DEV_POINTS,
    deploysDone = 0,
    targetDeploys = Constants.GAMEPLAY.TARGET_DEPLOYS,
    sprintTimer = Constants.GAMEPLAY.SPRINT_DURATION,

    -- Estado da partida: "title", "playing", "victory", "defeat", "manual"
    gameStatus = "playing",
    defeatReason = "",

    -- Módulos de automação adquiridos
    activeModules = {},

    -- Mini Console de Logs
    logs = {},
    maxLogs = 8,

    -- Estatísticas para Relatório Pedagógico SRE
    stats = {
        totalIncidents = 0,
        rollbacksExecuted = 0,
        testsFixed = 0,
        failedDeploys = 0,
        healthySeconds = 0,
        totalGameSeconds = 0,
        startTime = 0
    }
}

function State.reset()
    State.health = Constants.GAMEPLAY.INITIAL_HEALTH
    State.rage = Constants.GAMEPLAY.INITIAL_RAGE
    State.devPoints = Constants.GAMEPLAY.INITIAL_DEV_POINTS
    State.deploysDone = 0
    State.sprintTimer = Constants.GAMEPLAY.SPRINT_DURATION
    State.gameStatus = "playing"
    State.defeatReason = ""
    State.activeModules = {}
    State.logs = {}

    State.stats = {
        totalIncidents = 0,
        rollbacksExecuted = 0,
        testsFixed = 0,
        failedDeploys = 0,
        healthySeconds = 0,
        totalGameSeconds = 0,
        startTime = (love and love.timer and love.timer.getTime()) or 0
    }

    State.addLog("INFO", "Cluster Kubernetes inicializado com sucesso.", "CYAN")
    State.addLog("INFO", "Sprint de Produção iniciada: Black Friday Deploy.", "EMERALD")
end

function State.addLog(tag, msg, colorName)
    local timeStr = "00:00"
    if love and love.timer then
        local t = math.floor(love.timer.getTime() % 3600)
        local m = math.floor(t / 60)
        local s = t % 60
        timeStr = string.format("%02d:%02d", m, s)
    end

    table.insert(State.logs, {
        time = timeStr,
        tag = tag or "LOG",
        msg = msg,
        color = Constants.COLORS[colorName or "CYAN"] or Constants.COLORS.TEXT_MAIN
    })

    if #State.logs > State.maxLogs then
        table.remove(State.logs, 1)
    end
end

function State.updateMetrics(dHealth, dRage, dDeploys, dPoints)
    State.health = math.max(0, math.min(100, State.health + (dHealth or 0)))
    State.rage = math.max(0, math.min(100, State.rage + (dRage or 0)))
    State.deploysDone = math.max(0, State.deploysDone + (dDeploys or 0))
    State.devPoints = math.max(0, State.devPoints + (dPoints or 0))

    -- Condições de derrota e vitória
    if State.health <= 0 then
        State.gameStatus = "defeat"
        State.defeatReason = "COLAPSO DO SERVIDOR: A saúde dos serviços chegou a 0%."
        Audio.playSfx("alert_p1")
    elseif State.rage >= 100 then
        State.gameStatus = "defeat"
        State.defeatReason = "REVOLTA DOS CLIENTES: Frustração atingiu 100% devido a falhas consecutivas."
        Audio.playSfx("alert_p1")
    elseif State.deploysDone >= State.targetDeploys then
        State.gameStatus = "victory"
        Audio.playSfx("test_pass")
    end
end

function State.update(dt)
    if State.gameStatus ~= "playing" then return end

    State.sprintTimer = State.sprintTimer - dt
    State.stats.totalGameSeconds = State.stats.totalGameSeconds + dt

    if State.health >= 70 then
        State.stats.healthySeconds = State.stats.healthySeconds + dt
    end

    if State.sprintTimer <= 0 then
        State.sprintTimer = 0
        if State.deploysDone >= State.targetDeploys then
            State.gameStatus = "victory"
            Audio.playSfx("test_pass")
        else
            State.gameStatus = "defeat"
            State.defeatReason = "PRAZO ESGOTADO: A Sprint terminou antes de atingir a meta de deploys."
            Audio.playSfx("test_fail")
        end
    end
end

-- Ações Táticas SRE
function State.applyRollback()
    State.stats.rollbacksExecuted = State.stats.rollbacksExecuted + 1
    State.updateMetrics(20, -15, 0, 0)
    Audio.playSfx("rollback")
    State.addLog("WARN", "Rollback Emergencial executado: Cluster restaurado para tag estável anterior.", "CYAN")
    Toast.show("ROLLBACK CONCLUIDO: Servidor estabilizado.", "[ROLLBACK]", Constants.COLORS.CYAN)
end

function State.scalePods()
    State.updateMetrics(8, -8, 0, 0)
    Audio.playSfx("ticket_done")
    State.addLog("INFO", "Kubernetes HPA: +3 replicas provisionadas para absorver carga.", "EMERALD")
    Toast.show("ESCALONAMENTO: 3 novos containers ativos.", "[SCALE]", Constants.COLORS.EMERALD)
end

function State.flushCache()
    State.updateMetrics(10, -5, 0, 15)
    Audio.playSfx("ticket_done")
    State.addLog("INFO", "Redis FlushDB: Cache purgado e 4.2 GB de RAM liberados.", "AMBER")
    Toast.show("REDIS FLUSH: Memoria liberada e sessoes recicladas.", "[FLUSH]", Constants.COLORS.AMBER)
end

function State.runHealthCheck()
    State.updateMetrics(3, -4, 0, 0)
    Audio.playSfx("click")
    State.addLog("INFO", "HealthCheck SRE: 12 microsservicos verificados, latencia media 38ms.", "EMERALD")
    Toast.show("DIAGNOSTICO: Todos os endpoints respondendo OK.", "[DIAG]", Constants.COLORS.EMERALD)
end

function State.triggerIncident(title, dHealth, dRage)
    title = title or "Incidente P1 nao tratado"
    dHealth = dHealth or -25
    dRage = dRage or 20
    State.stats.totalIncidents = State.stats.totalIncidents + 1
    State.updateMetrics(dHealth, dRage, 0, 0)
    Audio.playSfx("alert_p1")
    State.addLog("CRIT", "INCIDENTE P1: " .. title, "CRIMSON")
    Toast.show("ALERTA CRITICO: " .. title, "[P1]", Constants.COLORS.CRIMSON)
end

return State
