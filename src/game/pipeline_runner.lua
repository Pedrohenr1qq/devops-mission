-- Motor de Execução da Pipeline CI/CD (Estilo GitLab / GitHub Actions)
local Phases = require("src.game.phases")
local State = require("src.game.state")
local Save = require("src.game.save")
local Audio = require("src.audio")
local Toast = require("src.ui.toast")
local Constants = require("src.constants")

local PipelineRunner = {
    phase = nil,
    stages = {},
    currentStageIdx = 1,
    currentJobIdx = 1,
    jobTimer = 0,
    popupDelayTimer = 0,
    pendingFailureJob = nil,

    -- Pop-up de falha ativo
    activePopup = nil, -- { job, failure, feedback, feedbackIsBad, shakeTimer }

    -- Transição de fase concluída
    phaseComplete = false,
    phaseCompleteTimer = 0,
    time = 0,
    hasLoadedSnapshot = false,

    -- Histórico de estágios por fase para visualização final
    phaseSnapshots = {}
}

local function cloneStages(stages)
    local copy = {}
    for _, st in ipairs(stages) do
        local stCopy = { name = st.name, jobs = {} }
        for _, jb in ipairs(st.jobs) do
            table.insert(stCopy.jobs, {
                id = jb.id,
                name = jb.name,
                icon = jb.icon,
                status = jb.status
            })
        end
        table.insert(copy, stCopy)
    end
    return copy
end

function PipelineRunner.getAllPhasesSummary()
    local summary = {}
    for i, ph in ipairs(Phases) do
        local stagesData = nil
        if i == State.currentPhaseIndex and PipelineRunner.phase and PipelineRunner.phase.id == ph.id then
            stagesData = cloneStages(PipelineRunner.stages)
        elseif PipelineRunner.phaseSnapshots[i] then
            stagesData = PipelineRunner.phaseSnapshots[i]
        else
            stagesData = {}
            for _, st in ipairs(ph.stages) do
                local stCopy = { name = st.name, jobs = {} }
                for _, jb in ipairs(st.jobs) do
                    table.insert(stCopy.jobs, {
                        id = jb.id,
                        name = jb.name,
                        icon = jb.icon,
                        status = "pending"
                    })
                end
                table.insert(stagesData, stCopy)
            end
        end
        table.insert(summary, {
            id = ph.id,
            name = ph.name,
            branch = ph.branch,
            stages = stagesData
        })
    end
    return summary
end

local function findJobCoords(targetJob)
    if not targetJob then return nil end
    for sIdx, st in ipairs(PipelineRunner.stages) do
        for jIdx, jb in ipairs(st.jobs) do
            if jb == targetJob then
                return { stageIdx = sIdx, jobIdx = jIdx }
            end
        end
    end
    return nil
end

function PipelineRunner.exportSnapshot()
    local stagesData = {}
    for sIdx, st in ipairs(PipelineRunner.stages) do
        local jobsData = {}
        for jIdx, jb in ipairs(st.jobs) do
            local wrongCopy = {}
            if jb.triedWrongOptions then
                for k, v in pairs(jb.triedWrongOptions) do
                    wrongCopy[k] = v
                end
            end
            jobsData[jIdx] = {
                id = jb.id,
                status = jb.status,
                progress = jb.progress,
                willFail = jb.willFail,
                rewarded = jb.rewarded,
                triedWrongOptions = wrongCopy,
                lastFeedback = jb.lastFeedback,
                pendingFailToast = jb.pendingFailToast
            }
        end
        stagesData[sIdx] = { jobs = jobsData }
    end

    local snapshotsCopy = {}
    for phIdx, stList in pairs(PipelineRunner.phaseSnapshots) do
        snapshotsCopy[phIdx] = cloneStages(stList)
    end

    local activePopupData = nil
    if PipelineRunner.activePopup then
        local coords = findJobCoords(PipelineRunner.activePopup.job)
        if coords then
            activePopupData = {
                stageIdx = coords.stageIdx,
                jobIdx = coords.jobIdx,
                feedback = PipelineRunner.activePopup.feedback,
                feedbackIsBad = PipelineRunner.activePopup.feedbackIsBad,
                shakeTimer = PipelineRunner.activePopup.shakeTimer,
                minimized = PipelineRunner.activePopup.minimized
            }
        end
    end

    return {
        phaseIndex = State.currentPhaseIndex,
        currentStageIdx = PipelineRunner.currentStageIdx,
        currentJobIdx = PipelineRunner.currentJobIdx,
        jobTimer = PipelineRunner.jobTimer,
        popupDelayTimer = PipelineRunner.popupDelayTimer,
        pendingFailureJobRef = findJobCoords(PipelineRunner.pendingFailureJob),
        activePopup = activePopupData,
        phaseComplete = PipelineRunner.phaseComplete,
        phaseCompleteTimer = PipelineRunner.phaseCompleteTimer,
        stages = stagesData,
        phaseSnapshots = snapshotsCopy
    }
end

function PipelineRunner.importSnapshot(data)
    if type(data) ~= "table" then return false end
    local phIndex = data.phaseIndex or State.currentPhaseIndex
    local template = Phases[phIndex]
    if not template then return false end

    PipelineRunner.phase = template
    PipelineRunner.stages = {}
    for sIdx, st in ipairs(template.stages) do
        local savedStage = data.stages and data.stages[sIdx]
        local stageCopy = {
            name = st.name,
            jobs = {}
        }
        for jIdx, jb in ipairs(st.jobs) do
            local savedJob = savedStage and savedStage.jobs and savedStage.jobs[jIdx]
            local wrongCopy = {}
            if savedJob and type(savedJob.triedWrongOptions) == "table" then
                for k, v in pairs(savedJob.triedWrongOptions) do
                    wrongCopy[k] = v
                end
            end
            table.insert(stageCopy.jobs, {
                id = jb.id,
                name = jb.name,
                icon = jb.icon,
                duration = jb.duration or Constants.GAMEPLAY.JOB_STEP_DELAY,
                failure = jb.failure,
                willFail = savedJob and (savedJob.willFail ~= nil) and savedJob.willFail or (jb.failure ~= nil),
                rewarded = savedJob and savedJob.rewarded or false,
                triedWrongOptions = wrongCopy,
                lastFeedback = savedJob and savedJob.lastFeedback or nil,
                pendingFailToast = savedJob and savedJob.pendingFailToast or nil,
                status = savedJob and savedJob.status or "pending",
                progress = savedJob and savedJob.progress or 0
            })
        end
        table.insert(PipelineRunner.stages, stageCopy)
    end

    PipelineRunner.currentStageIdx = data.currentStageIdx or 1
    PipelineRunner.currentJobIdx = data.currentJobIdx or 1
    PipelineRunner.jobTimer = data.jobTimer or 0
    PipelineRunner.popupDelayTimer = data.popupDelayTimer or 0
    PipelineRunner.phaseComplete = data.phaseComplete or false
    PipelineRunner.phaseCompleteTimer = data.phaseCompleteTimer or 0

    PipelineRunner.pendingFailureJob = nil
    if type(data.pendingFailureJobRef) == "table" then
        local st = PipelineRunner.stages[data.pendingFailureJobRef.stageIdx]
        PipelineRunner.pendingFailureJob = st and st.jobs[data.pendingFailureJobRef.jobIdx] or nil
    end

    PipelineRunner.activePopup = nil
    if type(data.activePopup) == "table" then
        local ap = data.activePopup
        local st = PipelineRunner.stages[ap.stageIdx]
        local jb = st and st.jobs[ap.jobIdx] or nil
        if jb and jb.failure then
            PipelineRunner.activePopup = {
                job = jb,
                failure = jb.failure,
                feedback = ap.feedback,
                feedbackIsBad = ap.feedbackIsBad,
                shakeTimer = ap.shakeTimer or 0,
                minimized = ap.minimized or false
            }
        end
    end

    PipelineRunner.phaseSnapshots = {}
    if type(data.phaseSnapshots) == "table" then
        for phIdx, stList in pairs(data.phaseSnapshots) do
            PipelineRunner.phaseSnapshots[phIdx] = cloneStages(stList)
        end
    end

    PipelineRunner.hasLoadedSnapshot = true
    return true
end

function PipelineRunner.loadPhase(index)
    local template = Phases[index]
    if not template then
        State.gameStatus = "victory"
        Audio.playSfx("test_pass")
        return
    end

    State.currentPhaseIndex = index
    State.totalPhases = #Phases
    if index == 1 then
        PipelineRunner.phaseSnapshots = {}
    end

    PipelineRunner.phase = template
    PipelineRunner.stages = {}
    for sIdx, st in ipairs(template.stages) do
        local stageCopy = {
            name = st.name,
            jobs = {}
        }
        for jIdx, jb in ipairs(st.jobs) do
            table.insert(stageCopy.jobs, {
                id = jb.id,
                name = jb.name,
                icon = jb.icon,
                duration = jb.duration or Constants.GAMEPLAY.JOB_STEP_DELAY,
                failure = jb.failure,
                willFail = (jb.failure ~= nil),
                rewarded = false,
                triedWrongOptions = {},
                status = "pending", -- "pending" | "running" | "passed" | "failed" | "warning"
                progress = 0
            })
        end
        table.insert(PipelineRunner.stages, stageCopy)
    end

    PipelineRunner.currentStageIdx = 1
    PipelineRunner.currentJobIdx = 1
    PipelineRunner.jobTimer = 0
    PipelineRunner.popupDelayTimer = 0
    PipelineRunner.pendingFailureJob = nil
    PipelineRunner.activePopup = nil
    PipelineRunner.phaseComplete = false
    PipelineRunner.phaseCompleteTimer = 0
    PipelineRunner.hasLoadedSnapshot = false

    -- Inicia o primeiro job
    PipelineRunner.startCurrentJob()
end

function PipelineRunner.startCurrentJob()
    local stage = PipelineRunner.stages[PipelineRunner.currentStageIdx]
    if not stage then
        -- Todos os estágios da fase concluídos!
        PipelineRunner.phaseSnapshots[State.currentPhaseIndex] = cloneStages(PipelineRunner.stages)
        PipelineRunner.phaseComplete = true
        PipelineRunner.phaseCompleteTimer = 1.6
        State.stats.phasesCompleted = State.stats.phasesCompleted + 1
        State.addEvent(PipelineRunner.phase.name .. " OK", "passed")
        Toast.show("Pipeline concluida! Todos os jobs passaram.", "passed", Constants.COLORS.SUCCESS)
        Audio.playSfx("ticket_done")
        return
    end

    local job = stage.jobs[PipelineRunner.currentJobIdx]
    if not job then
        -- Avança para o próximo estágio
        PipelineRunner.currentStageIdx = PipelineRunner.currentStageIdx + 1
        PipelineRunner.currentJobIdx = 1
        PipelineRunner.startCurrentJob()
        return
    end

    job.status = "running"
    job.progress = 0
    PipelineRunner.jobTimer = 0
end

function PipelineRunner.advanceToNextJob()
    PipelineRunner.currentJobIdx = PipelineRunner.currentJobIdx + 1
    PipelineRunner.startCurrentJob()
    Save.saveCurrentGame(State, PipelineRunner)
end

function PipelineRunner.openFailurePopup(job)
    PipelineRunner.activePopup = {
        job = job,
        failure = job.failure,
        feedback = job.lastFeedback,
        feedbackIsBad = (job.lastFeedback ~= nil),
        shakeTimer = job.lastFeedback and 0.35 or 0,
        minimized = false
    }
    Save.saveCurrentGame(State, PipelineRunner)
end

function PipelineRunner.togglePopupMinimized()
    if PipelineRunner.activePopup then
        PipelineRunner.activePopup.minimized = not PipelineRunner.activePopup.minimized
    end
end

function PipelineRunner.restartFromBeginning()
    for _, st in ipairs(PipelineRunner.stages) do
        for _, jb in ipairs(st.jobs) do
            jb.status = "pending"
            jb.progress = 0
        end
    end
    PipelineRunner.currentStageIdx = 1
    PipelineRunner.currentJobIdx = 1
    PipelineRunner.jobTimer = 0
    PipelineRunner.startCurrentJob()
end

function PipelineRunner.selectOption(optionIndex)
    local popup = PipelineRunner.activePopup
    if not popup or not popup.failure then return end

    local job = popup.job
    if job.triedWrongOptions and job.triedWrongOptions[optionIndex] then
        return
    end

    local opt = popup.failure.options[optionIndex]
    if not opt then return end

    if opt.outcome == "fix" then
        State.stats.fixesApplied = State.stats.fixesApplied + 1
        State.applyDelta(opt.dScore, opt.dHealth)
        State.addEvent(job.name .. " corrigido", "passed")
        Toast.show(opt.feedback .. string.format(" (+%d pts)", opt.dScore), "passed", Constants.COLORS.SUCCESS)
        Audio.playSfx("test_pass")

        -- Fecha pop-up e re-executa o job para mostrar ele passando com V verde!
        PipelineRunner.activePopup = nil
        job.lastFeedback = nil
        job.willFail = false
        job.status = "running"
        job.progress = 0
        PipelineRunner.jobTimer = 0

    elseif opt.outcome == "workaround" then
        State.stats.workaroundsUsed = State.stats.workaroundsUsed + 1
        State.applyDelta(opt.dScore, opt.dHealth)
        State.addEvent(job.name .. " paliativo", "warning")
        Toast.show(opt.feedback .. string.format(" (%d%% saude)", opt.dHealth), "warning", Constants.COLORS.WARNING)
        Audio.playSfx("rollback")

        if State.gameStatus ~= "playing" then
            PipelineRunner.activePopup = nil
            return
        end

        PipelineRunner.activePopup = nil
        job.lastFeedback = nil
        job.willFail = false
        job.status = "running"
        job.progress = 0
        PipelineRunner.jobTimer = 0

    else -- "aggravate"
        State.stats.aggravations = State.stats.aggravations + 1
        State.applyDelta(opt.dScore, opt.dHealth)
        State.addEvent(job.name .. " agravado!", "failed")

        if State.gameStatus ~= "playing" then
            Audio.playSfx("alert_p1")
            PipelineRunner.activePopup = nil
            return
        end

        -- Sem spoiler sonoro imediato: toca clique neutro e reinicia a pipe
        job.triedWrongOptions = job.triedWrongOptions or {}
        job.triedWrongOptions[optionIndex] = true
        Audio.playSfx("click")
        Toast.show("Alteracao aplicada. Re-executando pipeline...", "running", Constants.COLORS.PRIMARY)
        job.lastFeedback = string.format("Ultima tentativa falhou: %s (%d pts, %d%% saude)", opt.feedback, opt.dScore, opt.dHealth)
        job.pendingFailToast = string.format("%s (%d pts | %d%% saude)", opt.feedback, opt.dScore, opt.dHealth)
        PipelineRunner.activePopup = nil
        job.willFail = true
        PipelineRunner.restartFromBeginning()
    end

    if State.gameStatus == "playing" then
        Save.saveCurrentGame(State, PipelineRunner)
    end
end

function PipelineRunner.nextPhase()
    if State.singlePhaseMode or State.currentPhaseIndex >= #Phases then
        State.gameStatus = "victory"
        Audio.playSfx("test_pass")
    else
        PipelineRunner.loadPhase(State.currentPhaseIndex + 1)
    end
end

function PipelineRunner.update(dt)
    PipelineRunner.time = PipelineRunner.time + dt
    if State.gameStatus ~= "playing" then return end

    -- Atualiza shake do pop-up
    if PipelineRunner.activePopup then
        if PipelineRunner.activePopup.shakeTimer > 0 then
            PipelineRunner.activePopup.shakeTimer = math.max(0, PipelineRunner.activePopup.shakeTimer - dt)
        end
        return
    end

    -- Transição de fase concluída
    if PipelineRunner.phaseComplete then
        PipelineRunner.phaseCompleteTimer = PipelineRunner.phaseCompleteTimer - dt
        if PipelineRunner.phaseCompleteTimer <= 0 then
            PipelineRunner.nextPhase()
        end
        return
    end

    -- Pequeno delay antes de abrir o pop-up após o X vermelho aparecer
    if PipelineRunner.pendingFailureJob then
        PipelineRunner.popupDelayTimer = PipelineRunner.popupDelayTimer - dt
        if PipelineRunner.popupDelayTimer <= 0 then
            local failedJob = PipelineRunner.pendingFailureJob
            PipelineRunner.pendingFailureJob = nil
            PipelineRunner.openFailurePopup(failedJob)
        end
        return
    end

    -- Execução do job atual
    local stage = PipelineRunner.stages[PipelineRunner.currentStageIdx]
    local job = stage and stage.jobs[PipelineRunner.currentJobIdx]
    if not job or job.status ~= "running" then return end

    PipelineRunner.jobTimer = PipelineRunner.jobTimer + dt
    job.progress = math.min(1.0, PipelineRunner.jobTimer / job.duration)

    if PipelineRunner.jobTimer >= job.duration then
        job.progress = 1.0
        if job.willFail then
            job.status = "failed"
            Audio.playSfx("test_fail")
            if job.pendingFailToast then
                Toast.show(job.pendingFailToast, "failed", Constants.COLORS.DANGER)
                job.pendingFailToast = nil
            end
            State.addEvent(job.name .. " falhou", "failed")
            PipelineRunner.pendingFailureJob = job
            PipelineRunner.popupDelayTimer = 0.45
        else
            job.status = "passed"
            if not job.rewarded then
                job.rewarded = true
                State.stats.jobsPassed = State.stats.jobsPassed + 1
                State.applyDelta(30, 0)
            end
            Audio.playSfx("test_pass")
            PipelineRunner.advanceToNextJob()
        end
    end
end

return PipelineRunner
