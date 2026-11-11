-- Motor da Esteira CI/CD Automatizada (Pipeline Factory)
local State = require("src.game.state")
local Modules = require("src.game.modules")
local Audio = require("src.audio")
local Toast = require("src.ui.toast")
local Constants = require("src.constants")

local CICD = {
    stages = {
        { id = "lint", name = "01. Lint", status = "PASSED", icon = "OK", state = "success", progress = 1.0 },
        { id = "tests", name = "02. Testes", status = "FALHA (3 ERROS)", icon = "X", state = "danger", progress = 0.4 },
        { id = "build", name = "03. Build", status = "BUILDING...", icon = "RUN", state = "running", progress = 0.65 },
        { id = "staging", name = "04. Staging", status = "WAITING APPROV", icon = "!", state = "warning", progress = 0.9 },
        { id = "prod", name = "05. Prod", status = "DEPLOY MANUAL", icon = ">>", state = "idle", progress = 0.0 }
    },
    autoRunTimer = 0,
    cycleDuration = 6.0
}

function CICD.reset()
    CICD.stages[1] = { id = "lint", name = "01. Lint", status = "PASSED", icon = "OK", state = "success", progress = 1.0 }
    CICD.stages[2] = { id = "tests", name = "02. Testes", status = "FALHA (3 ERROS)", icon = "X", state = "danger", progress = 0.3 }
    CICD.stages[3] = { id = "build", name = "03. Build", status = "BUILDING...", icon = "RUN", state = "running", progress = 0.5 }
    CICD.stages[4] = { id = "staging", name = "04. Staging", status = "WAITING APPROV", icon = "!", state = "warning", progress = 0.8 }
    CICD.stages[5] = { id = "prod", name = "05. Prod", status = "DEPLOY MANUAL", icon = ">>", state = "idle", progress = 0.0 }
    CICD.autoRunTimer = 0
end

function CICD.fixTests()
    local testsStage = CICD.stages[2]
    testsStage.status = "PASSED (100%)"
    testsStage.icon = "OK"
    testsStage.state = "success"
    testsStage.progress = 1.0

    State.stats.testsFixed = State.stats.testsFixed + 1
    State.updateMetrics(10, -15, 0, 20)
    Audio.playSfx("test_pass")
    State.addLog("TEST", "Hot-patch aplicado: Suite de testes unitarios 100% verde.", "EMERALD")
    Toast.show("SUCESSO: Testes unitarios corrigidos via CI!", "[OK]", Constants.COLORS.EMERALD)
end

function CICD.breakTests(reason)
    local testsStage = CICD.stages[2]
    testsStage.status = "FALHA (REGRESSAO)"
    testsStage.icon = "X"
    testsStage.state = "danger"
    testsStage.progress = 0.2
    Audio.playSfx("test_fail")
    State.addLog("FAIL", reason or "Regressao detectada em auth_spec.lua: 2 testes falharam.", "CRIMSON")
end

function CICD.deployProduction()
    local testsStage = CICD.stages[2]

    -- Dilema de Sexta-feira: Deploy com testes quebrados
    if testsStage.state == "danger" then
        if Modules.isInstalled("auto_rollback") then
            -- Auto rollback salva o jogador
            State.addLog("WARN", "Deploy abortado pelo Auto-Rollback: Testes unitarios estavam em falha!", "AMBER")
            Toast.show("AUTO-ROLLBACK: Deploy arriscado bloqueado a tempo!", "[DEFENSE]", Constants.COLORS.AMBER)
            Audio.playSfx("rollback")
            return
        end

        -- Se não tiver auto-rollback, gera incidente em produção!
        State.stats.failedDeploys = State.stats.failedDeploys + 1
        State.triggerIncident("Deploy de sexta-feira sem testes quebrou o cluster de producao!", -30, 25)
        return
    end

    -- Deploy com sucesso
    local prodStage = CICD.stages[5]
    prodStage.status = "PROD OK"
    prodStage.icon = "OK"
    prodStage.state = "success"

    State.updateMetrics(6, -10, 1, 40)
    Audio.playSfx("ticket_done")
    State.addLog("PROD", string.format("Deploy v1.%d.0 publicado com sucesso em producao!", 10 + State.deploysDone), "EMERALD")
    Toast.show("DEPLOY REALIZADO: Versao ativa em producao!", "[DEPLOY]", Constants.COLORS.EMERALD)

    -- Reseta pipeline para próximo lote após breve delay
    CICD.stages[3].status = "BUILDING..."
    CICD.stages[3].state = "running"
    CICD.stages[4].status = "WAITING APPROV"
    CICD.stages[4].state = "warning"
    prodStage.status = "DEPLOY MANUAL"
    prodStage.state = "idle"
end

function CICD.update(dt)
    if State.gameStatus ~= "playing" then return end

    -- Módulo Mock DB agiliza correção de testes automaticamente
    if Modules.isInstalled("mock_db") and CICD.stages[2].state == "danger" then
        CICD.autoRunTimer = CICD.autoRunTimer + dt
        if CICD.autoRunTimer >= 3.0 then
            CICD.autoRunTimer = 0
            CICD.fixTests()
            State.addLog("AUTO", "Mock DB: Testes corrigidos automaticamente pelo runner.", "CYAN")
        end
    end

    -- Animação suave de progresso no estágio de build
    if CICD.stages[3].state == "running" then
        CICD.stages[3].progress = (CICD.stages[3].progress + dt * 0.2) % 1.0
    end
end

return CICD
