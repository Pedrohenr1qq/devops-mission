-- Cálculo de Métricas Finais e Classificação SRE
local State = require("src.game.state")

local Metrics = {}

function Metrics.calculate()
    local s = State.stats
    local score = State.score
    local health = State.health
    local totalDecisions = s.fixesApplied + s.workaroundsUsed + s.aggravations
    local accuracy = totalDecisions > 0 and math.floor((s.fixesApplied / totalDecisions) * 100) or 100

    local rank = "Estagiario de Plantao"
    if State.gameStatus == "defeat" then
        rank = "Sistema em Colapso"
    elseif score >= 1100 and s.aggravations == 0 then
        rank = "Arquiteto DevOps Lenda"
    elseif score >= 850 then
        rank = "Engenheiro SRE Senior"
    elseif score >= 550 then
        rank = "Especialista CI/CD Pleno"
    end

    return {
        score = score,
        health = health,
        phasesCompleted = s.phasesCompleted,
        totalPhases = State.totalPhases,
        jobsPassed = s.jobsPassed,
        fixesApplied = s.fixesApplied,
        workaroundsUsed = s.workaroundsUsed,
        aggravations = s.aggravations,
        accuracy = accuracy,
        totalTime = s.totalTime,
        rank = rank
    }
end

return Metrics
