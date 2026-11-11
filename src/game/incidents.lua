-- Gerador de Incidentes e Eventos Críticos em Produção
local State = require("src.game.state")
local CICD = require("src.game.cicd")
local Modules = require("src.game.modules")
local Constants = require("src.constants")

local Incidents = {
    timer = 0,
    interval = Constants.GAMEPLAY.INCIDENT_INTERVAL,
    incidentList = {
        {
            title = "Crash no Pod de Autenticação (OAuth2)",
            dHealth = -25,
            dRage = 20,
            breakTests = true,
            reqModule = "auto_scaler"
        },
        {
            title = "Spike de CPU em 99% após commit sem testes em produção",
            dHealth = -30,
            dRage = 25,
            breakTests = true,
            reqModule = "auto_scaler"
        },
        {
            title = "Vazamento de credencial AWS em commit público",
            dHealth = -20,
            dRage = 15,
            breakTests = false,
            reqModule = "security_gate"
        },
        {
            title = "Esgotamento de conexões no PostgreSQL (Connection Pool Exceeded)",
            dHealth = -22,
            dRage = 18,
            breakTests = true,
            reqModule = "auto_rollback"
        }
    }
}

function Incidents.reset()
    Incidents.timer = 0
end

function Incidents.update(dt)
    if State.gameStatus ~= "playing" then return end

    Incidents.timer = Incidents.timer + dt
    if Incidents.timer >= Incidents.interval then
        Incidents.timer = 0
        Incidents.triggerRandom()
    end
end

function Incidents.triggerRandom()
    local inc = Incidents.incidentList[math.random(1, #Incidents.incidentList)]
    Incidents.apply(inc)
end

function Incidents.apply(inc)
    -- Verifica se o módulo de proteção correspondente está instalado
    if inc.reqModule and Modules.isInstalled(inc.reqModule) then
        State.addLog("DEFENSE", "Incidente mitigado automaticamente pelo módulo: " .. inc.reqModule, "CYAN")
        return
    end

    State.triggerIncident(inc.title, inc.dHealth, inc.dRage)
    if inc.breakTests then
        CICD.breakTests("Incidente em produção provocou quebra na suíte de testes!")
    end
end

function Incidents.triggerSimulated()
    Incidents.apply(Incidents.incidentList[1])
end

return Incidents
