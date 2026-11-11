-- Sistema de Módulos de Automação para a Esteira CI/CD
local State = require("src.game.state")
local Audio = require("src.audio")
local Toast = require("src.ui.toast")
local Constants = require("src.constants")

local Modules = {
    catalog = {
        {
            id = "auto_rollback",
            name = "Auto-Rollback",
            category = "SRE BOT",
            cost = 100,
            desc = "Reverte versão se erro 500 > 5%",
            installed = false
        },
        {
            id = "mock_db",
            name = "Mock DB Lua",
            category = "TESTS",
            cost = 80,
            desc = "Acelera testes unitários em 50%",
            installed = false
        },
        {
            id = "auto_scaler",
            name = "Auto-Scale Pods",
            category = "K8S",
            cost = 150,
            desc = "Absorve picos de carga automaticamente",
            installed = false
        },
        {
            id = "security_gate",
            name = "Security Gate",
            category = "SECURITY",
            cost = 120,
            desc = "SonarQube: Bloqueia vazamentos de API",
            installed = false
        }
    }
}

function Modules.reset()
    for _, mod in ipairs(Modules.catalog) do
        mod.installed = false
    end
end

function Modules.isInstalled(modId)
    for _, mod in ipairs(Modules.catalog) do
        if mod.id == modId then
            return mod.installed
        end
    end
    return false
end

function Modules.buy(modId)
    for _, mod in ipairs(Modules.catalog) do
        if mod.id == modId then
            if mod.installed then
                Toast.show("Modulo ja esta instalado!", "[INFO]", Constants.COLORS.CYAN)
                return false
            end
            if State.devPoints >= mod.cost then
                State.devPoints = State.devPoints - mod.cost
                mod.installed = true
                State.activeModules[mod.id] = true
                Audio.playSfx("ticket_done")
                State.addLog("INFO", "Modulo acoplado na esteira: " .. mod.name, "EMERALD")
                Toast.show("MODULO ATIVADO: " .. mod.name, "[MOD]", Constants.COLORS.EMERALD)
                return true
            else
                Audio.playSfx("test_fail")
                Toast.show("Pontos insuficientes! Requer " .. mod.cost .. " pts.", "[ALERT]", Constants.COLORS.AMBER)
                return false
            end
        end
    end
    return false
end

return Modules
