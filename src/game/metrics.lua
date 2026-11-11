-- Cálculo e Consolidação de Métricas Ágeis e DevOps (Pedagógico)
local State = require("src.game.state")

local Metrics = {}

function Metrics.calculate()
    local totalSec = math.max(1, State.stats.totalGameSeconds)
    local totalMins = totalSec / 60.0

    -- Throughput: deploys concluídos por minuto
    local throughput = State.deploysDone / math.max(0.1, totalMins)

    -- Taxa de defeitos: falhas em deploys / total de tentativas
    local totalAttempts = State.deploysDone + State.stats.failedDeploys
    local defectRate = 0
    if totalAttempts > 0 then
        defectRate = (State.stats.failedDeploys / totalAttempts) * 100
    end

    -- Uptime saudável: tempo com saúde >= 70%
    local uptime = (State.stats.healthySeconds / totalSec) * 100

    -- Lead Time médio estimado (em segundos por entrega)
    local leadTimeSec = State.deploysDone > 0 and (totalSec / State.deploysDone) or 0

    -- Satisfação final do cliente
    local clientSatisfaction = math.max(0, 100 - State.rage)

    -- Pontuação Geral de Performance SRE
    local baseScore = (State.deploysDone * 100) + (State.health * 10) + (clientSatisfaction * 5)
    local penalties = (State.stats.totalIncidents * 30) + (State.stats.failedDeploys * 50)
    local finalScore = math.max(0, math.floor(baseScore - penalties))

    local rank = "SRE Júnior de Plantão"
    if finalScore >= 1800 then
        rank = "Lenda do SRE (99.999% Uptime)"
    elseif finalScore >= 1200 then
        rank = "Engenheiro DevOps Sênior"
    elseif finalScore >= 800 then
        rank = "DevOps Pleno / Especialista CI"
    end

    return {
        deploysDone = State.deploysDone,
        targetDeploys = State.targetDeploys,
        throughput = throughput,
        defectRate = defectRate,
        uptime = uptime,
        leadTimeSec = leadTimeSec,
        health = State.health,
        clientSatisfaction = clientSatisfaction,
        rollbacks = State.stats.rollbacksExecuted,
        testsFixed = State.stats.testsFixed,
        incidents = State.stats.totalIncidents,
        score = finalScore,
        rank = rank
    }
end

return Metrics
