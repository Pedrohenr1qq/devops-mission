-- Estado Centralizado da Partida (Pipeline CI/CD por Fases)
local Constants = require("src.constants")
local Audio = require("src.audio")

local State = {
    health = Constants.GAMEPLAY.INITIAL_HEALTH,
    score = Constants.GAMEPLAY.INITIAL_SCORE,
    currentPhaseIndex = 1,
    selectedPhaseIndex = 1,
    singlePhaseMode = true,
    totalPhases = 4,

    gameStatus = "playing", -- "playing" | "victory" | "defeat"
    defeatReason = "",

    recentEvents = {}, -- chips visuais curtos { label, status }

    stats = {
        jobsPassed = 0,
        fixesApplied = 0,
        workaroundsUsed = 0,
        aggravations = 0,
        phasesCompleted = 0,
        totalTime = 0
    }
}

function State.reset(phaseIndex)
    State.health = Constants.GAMEPLAY.INITIAL_HEALTH
    State.score = Constants.GAMEPLAY.INITIAL_SCORE
    State.selectedPhaseIndex = phaseIndex or 1
    State.currentPhaseIndex = State.selectedPhaseIndex
    State.singlePhaseMode = true
    State.gameStatus = "playing"
    State.defeatReason = ""
    State.recentEvents = {}

    State.stats = {
        jobsPassed = 0,
        fixesApplied = 0,
        workaroundsUsed = 0,
        aggravations = 0,
        phasesCompleted = 0,
        totalTime = 0
    }
end

function State.addEvent(label, status)
    table.insert(State.recentEvents, 1, {
        label = label,
        status = status or "passed"
    })
    if #State.recentEvents > 5 then
        table.remove(State.recentEvents)
    end
end

function State.applyDelta(dScore, dHealth)
    State.score = State.score + (dScore or 0)
    State.health = math.max(0, math.min(100, State.health + (dHealth or 0)))

    if State.health <= 0 then
        State.gameStatus = "defeat"
        State.defeatReason = "COLAPSO DO SISTEMA: A estabilidade caiu para 0% apos falhas em cascata."
        Audio.playSfx("alert_p1")
    elseif State.score <= Constants.GAMEPLAY.COLLAPSE_SCORE_LIMIT then
        State.gameStatus = "defeat"
        State.defeatReason = "COLAPSO OPERACIONAL: Pontuacao critica atingida por decisoes destrutivas."
        Audio.playSfx("alert_p1")
    end
end

function State.update(dt)
    if State.gameStatus ~= "playing" then return end
    State.stats.totalTime = State.stats.totalTime + dt
end

function State.exportSnapshot()
    local eventsCopy = {}
    for i, ev in ipairs(State.recentEvents) do
        eventsCopy[i] = { label = ev.label, status = ev.status }
    end

    local statsCopy = {}
    for k, v in pairs(State.stats) do
        statsCopy[k] = v
    end

    return {
        health = State.health,
        score = State.score,
        currentPhaseIndex = State.currentPhaseIndex,
        selectedPhaseIndex = State.selectedPhaseIndex,
        singlePhaseMode = State.singlePhaseMode,
        totalPhases = State.totalPhases,
        gameStatus = State.gameStatus,
        defeatReason = State.defeatReason,
        recentEvents = eventsCopy,
        stats = statsCopy
    }
end

function State.importSnapshot(data)
    if type(data) ~= "table" then return false end

    State.health = data.health or Constants.GAMEPLAY.INITIAL_HEALTH
    State.score = data.score or Constants.GAMEPLAY.INITIAL_SCORE
    State.currentPhaseIndex = data.currentPhaseIndex or 1
    State.selectedPhaseIndex = data.selectedPhaseIndex or State.currentPhaseIndex
    if data.singlePhaseMode ~= nil then
        State.singlePhaseMode = data.singlePhaseMode
    else
        State.singlePhaseMode = true
    end
    State.totalPhases = data.totalPhases or 4
    State.gameStatus = data.gameStatus or "playing"
    State.defeatReason = data.defeatReason or ""

    State.recentEvents = {}
    if type(data.recentEvents) == "table" then
        for i, ev in ipairs(data.recentEvents) do
            State.recentEvents[i] = { label = ev.label, status = ev.status }
        end
    end

    local s = type(data.stats) == "table" and data.stats or {}
    State.stats = {
        jobsPassed = s.jobsPassed or 0,
        fixesApplied = s.fixesApplied or 0,
        workaroundsUsed = s.workaroundsUsed or 0,
        aggravations = s.aggravations or 0,
        phasesCompleted = s.phasesCompleted or 0,
        totalTime = s.totalTime or 0
    }
    return true
end

return State
