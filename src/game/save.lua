-- Persistência de Progresso, Autosave e Slots Manuais (love.filesystem)
local Constants = require("src.constants")
local Phases = require("src.game.phases")

local Save = {
    VERSION = 2,
    LEGACY_RUN_VERSION = 1,
    SLOT_COUNT = Constants.SAVE_SLOT_COUNT or 3,
    RUN_FILE = "run_save.lua",
    PROGRESS_FILE = "progress.lua",
    _lastUsedSlot = nil
}

local function canUseFilesystem()
    return love ~= nil
        and love.filesystem ~= nil
        and type(love.filesystem.read) == "function"
        and type(love.filesystem.write) == "function"
end

local function isIdentifier(str)
    return type(str) == "string" and str:match("^[%a_][%w_]*$") ~= nil
end

local function serializeValue(val, indent)
    indent = indent or ""
    local t = type(val)
    if t == "nil" then
        return "nil"
    elseif t == "boolean" then
        return val and "true" or "false"
    elseif t == "number" then
        if val ~= val then return "0" end
        if val == math.huge or val == -math.huge then return "0" end
        return tostring(val)
    elseif t == "string" then
        return string.format("%q", val)
    elseif t == "table" then
        local nextIndent = indent .. "  "
        local lines = { "{" }
        local handled = {}

        for i, v in ipairs(val) do
            handled[i] = true
            table.insert(lines, nextIndent .. serializeValue(v, nextIndent) .. ",")
        end

        local keys = {}
        for k in pairs(val) do
            if not handled[k] then
                table.insert(keys, k)
            end
        end
        table.sort(keys, function(a, b)
            return tostring(a) < tostring(b)
        end)

        for _, k in ipairs(keys) do
            local v = val[k]
            if v ~= nil and type(v) ~= "function" and type(v) ~= "userdata" and type(v) ~= "thread" then
                local keyStr
                if isIdentifier(k) then
                    keyStr = k
                elseif type(k) == "number" then
                    keyStr = "[" .. tostring(k) .. "]"
                else
                    keyStr = "[" .. string.format("%q", tostring(k)) .. "]"
                end
                table.insert(lines, nextIndent .. keyStr .. " = " .. serializeValue(v, nextIndent) .. ",")
            end
        end

        table.insert(lines, indent .. "}")
        return table.concat(lines, "\n")
    end
    return "nil"
end

local function deserializeTable(content)
    if type(content) ~= "string" or content == "" then
        return nil
    end

    local chunk, err
    if _VERSION == "Lua 5.1" and loadstring and setfenv then
        chunk, err = loadstring(content, "save")
        if chunk then
            setfenv(chunk, {})
        end
    else
        chunk, err = load(content, "save", "t", {})
    end

    if not chunk then
        return nil, err
    end

    local ok, result = pcall(chunk)
    if not ok or type(result) ~= "table" then
        return nil
    end
    return result
end

local function fileExists(filename)
    if not canUseFilesystem() then return false end
    if love.filesystem.getInfo then
        return love.filesystem.getInfo(filename) ~= nil
    end
    local content = love.filesystem.read(filename)
    return content ~= nil and content ~= ""
end

local function readRawTable(filename)
    if not canUseFilesystem() then return nil, "no_fs" end
    if not fileExists(filename) then
        return nil, "not_found"
    end
    local content = love.filesystem.read(filename)
    if not content or content == "" then
        return nil, "not_found"
    end
    local data = deserializeTable(content)
    if not data then
        return nil, "corrupted"
    end
    return data, nil
end

local function writeTableAtomic(filename, data)
    if not canUseFilesystem() then return false, "no_fs" end
    local okSer, payload = pcall(function()
        return "return " .. serializeValue(data, "") .. "\n"
    end)
    if not okSer or type(payload) ~= "string" then
        return false, "serialize_error"
    end

    local tmpFile = filename .. ".tmp"
    local okTmp = love.filesystem.write(tmpFile, payload)
    if not okTmp then
        return false, "write_error"
    end

    local okFinal = love.filesystem.write(filename, payload)
    if love.filesystem.remove then
        love.filesystem.remove(tmpFile)
    end
    if not okFinal then
        return false, "write_error"
    end
    return true
end

local function removeFile(filename)
    if not canUseFilesystem() then return false end
    if love.filesystem.remove then
        return love.filesystem.remove(filename) == true
    end
    return love.filesystem.write(filename, "") == true
end

local function isValidManualSlot(slot)
    return type(slot) == "number" and slot >= 1 and slot <= Save.SLOT_COUNT and math.floor(slot) == slot
end

local function getSlotFilename(slot)
    if slot == "auto" then
        return Save.RUN_FILE
    end
    if isValidManualSlot(slot) then
        return string.format("slot_%d.lua", slot)
    end
    return nil
end

local function getGameModules(stateMod, runnerMod)
    local State = stateMod or require("src.game.state")
    local PipelineRunner = runnerMod or require("src.game.pipeline_runner")
    return State, PipelineRunner
end

local function buildMeta(stateData, runnerData)
    local phaseIdx = stateData.currentPhaseIndex or runnerData.phaseIndex or 1
    local phaseDef = Phases[phaseIdx]
    local phaseName = phaseDef and phaseDef.name or ("Fase " .. tostring(phaseIdx))

    local stageIdx = runnerData.currentStageIdx or 1
    local jobIdx = runnerData.currentJobIdx or 1
    local stageDef = phaseDef and phaseDef.stages and phaseDef.stages[stageIdx]
    local jobDef = stageDef and stageDef.jobs and stageDef.jobs[jobIdx]

    local stageName = stageDef and stageDef.name or "Concluido"
    local jobName = jobDef and jobDef.name or "-"

    return {
        savedAt = os.time(),
        phaseIndex = phaseIdx,
        phaseName = phaseName,
        stageName = stageName,
        jobName = jobName,
        score = stateData.score or 0,
        health = stateData.health or 0,
        hasIncident = (runnerData.activePopup ~= nil)
    }
end

local function validateManualSlotData(data)
    if type(data) ~= "table" or data.version ~= Save.VERSION then
        return false, "corrupted"
    end
    if type(data.meta) ~= "table" or type(data.state) ~= "table" or type(data.pipeline) ~= "table" then
        return false, "corrupted"
    end
    local phIdx = data.state.currentPhaseIndex or data.pipeline.phaseIndex
    if type(phIdx) ~= "number" or not Phases[phIdx] then
        return false, "corrupted"
    end
    if data.state.gameStatus ~= "playing" then
        return false, "corrupted"
    end
    return true
end

local function validateAutosaveData(data)
    if type(data) ~= "table" then
        return false, "corrupted"
    end
    if data.version ~= Save.LEGACY_RUN_VERSION and data.version ~= Save.VERSION then
        return false, "corrupted"
    end
    local runnerData = data.pipeline or data.runner
    if type(data.state) ~= "table" or type(runnerData) ~= "table" then
        return false, "corrupted"
    end
    local phIdx = data.state.currentPhaseIndex or runnerData.phaseIndex
    if type(phIdx) ~= "number" or not Phases[phIdx] then
        return false, "corrupted"
    end
    if data.state.gameStatus ~= "playing" then
        return false, "corrupted"
    end
    return true
end

-- ========================================================
-- API DE SLOTS MANUAIS + AUTOSAVE
-- ========================================================

function Save.getSlotInfo(slot)
    if slot ~= "auto" and not isValidManualSlot(slot) then
        return nil, "slot_invalido"
    end

    local filename = getSlotFilename(slot)
    local data, readErr = readRawTable(filename)
    if not data then
        if readErr == "corrupted" then
            return nil, "corrupted"
        end
        return nil
    end

    if slot == "auto" then
        local ok = validateAutosaveData(data)
        if not ok then return nil, "corrupted" end
        local runnerData = data.pipeline or data.runner
        local meta = data.meta or buildMeta(data.state, runnerData)
        return meta
    else
        local ok = validateManualSlotData(data)
        if not ok then return nil, "corrupted" end
        return data.meta
    end
end

function Save.listSlots()
    local result = {}
    for i = 1, Save.SLOT_COUNT do
        local meta, err = Save.getSlotInfo(i)
        result[i] = {
            slot = i,
            exists = (meta ~= nil) or (err == "corrupted"),
            corrupted = (err == "corrupted"),
            meta = meta
        }
    end

    local autoMeta, autoErr = Save.getSlotInfo("auto")
    result.auto = {
        slot = "auto",
        exists = (autoMeta ~= nil) or (autoErr == "corrupted"),
        corrupted = (autoErr == "corrupted"),
        meta = autoMeta
    }
    return result
end

function Save.saveToSlot(slot, stateMod, runnerMod)
    if not isValidManualSlot(slot) then
        return false, "slot_invalido"
    end

    local State, PipelineRunner = getGameModules(stateMod, runnerMod)
    if State.gameStatus ~= "playing" then
        return false, "fora_de_partida"
    end

    local stateSnap = State.exportSnapshot()
    local runnerSnap = PipelineRunner.exportSnapshot()
    local payload = {
        version = Save.VERSION,
        meta = buildMeta(stateSnap, runnerSnap),
        state = stateSnap,
        pipeline = runnerSnap
    }

    local ok, err = writeTableAtomic(getSlotFilename(slot), payload)
    if ok then
        Save._lastUsedSlot = slot
    end
    return ok, err
end

function Save.loadFromSlot(slot, stateMod, runnerMod)
    if slot ~= "auto" and not isValidManualSlot(slot) then
        return false, "slot_invalido"
    end

    local filename = getSlotFilename(slot)
    local data, readErr = readRawTable(filename)
    if not data then
        return false, readErr or "not_found"
    end

    local okValid, validErr
    if slot == "auto" then
        okValid, validErr = validateAutosaveData(data)
    else
        okValid, validErr = validateManualSlotData(data)
    end
    if not okValid then
        return false, validErr or "corrupted"
    end

    local State, PipelineRunner = getGameModules(stateMod, runnerMod)
    local runnerData = data.pipeline or data.runner

    -- Valida integridade da fase antes de alterar State/PipelineRunner
    if not Phases[data.state.currentPhaseIndex or runnerData.phaseIndex] then
        return false, "corrupted"
    end

    State.importSnapshot(data.state)
    local okImport = PipelineRunner.importSnapshot(runnerData)
    if not okImport then
        return false, "corrupted"
    end

    if isValidManualSlot(slot) then
        Save._lastUsedSlot = slot
    end
    return true
end

function Save.deleteSlot(slot)
    if not isValidManualSlot(slot) then
        return false, "slot_invalido"
    end
    local ok = removeFile(getSlotFilename(slot))
    if ok and Save._lastUsedSlot == slot then
        Save._lastUsedSlot = nil
    end
    return ok
end

function Save.hasAnySlot()
    local slots = Save.listSlots()
    for i = 1, Save.SLOT_COUNT do
        if slots[i].exists and not slots[i].corrupted then
            return true
        end
    end
    if slots.auto and slots.auto.exists and not slots.auto.corrupted then
        return true
    end
    return false
end

function Save.getLastUsedSlot()
    return Save._lastUsedSlot
end

function Save.resetLastUsedSlot()
    Save._lastUsedSlot = nil
end

-- ========================================================
-- AUTOSAVE LEGADO (run_save.lua)
-- ========================================================

function Save.saveRun(snapshot)
    if type(snapshot) ~= "table" then return false end
    local runnerData = snapshot.pipeline or snapshot.runner
    if type(snapshot.state) ~= "table" or type(runnerData) ~= "table" then
        return false
    end
    local payload = {
        version = Save.LEGACY_RUN_VERSION,
        meta = buildMeta(snapshot.state, runnerData),
        state = snapshot.state,
        runner = runnerData
    }
    return writeTableAtomic(Save.RUN_FILE, payload)
end

function Save.loadRun()
    local data = readRawTable(Save.RUN_FILE)
    if not data then return nil end
    local ok = validateAutosaveData(data)
    if not ok then return nil end
    return data
end

function Save.hasRun()
    return Save.loadRun() ~= nil
end

function Save.clearRun()
    return removeFile(Save.RUN_FILE)
end

function Save.saveCurrentGame(State, PipelineRunner)
    if not State or not PipelineRunner then return false end
    if State.gameStatus ~= "playing" then return false end
    return Save.saveRun({
        state = State.exportSnapshot(),
        runner = PipelineRunner.exportSnapshot()
    })
end

function Save.loadCurrentGame(State, PipelineRunner)
    return Save.loadFromSlot("auto", State, PipelineRunner)
end

-- ========================================================
-- PROGRESSO GLOBAL POR FASE (progress.lua)
-- ========================================================

function Save.loadProgress()
    local data = readRawTable(Save.PROGRESS_FILE)
    if not data or (data.version ~= 1 and data.version ~= Save.VERSION) or type(data.phases) ~= "table" then
        return {
            version = Save.VERSION,
            phases = {}
        }
    end
    return data
end

function Save.getPhaseProgress(phaseIndex)
    local progress = Save.loadProgress()
    return progress.phases[phaseIndex]
end

function Save.recordPhaseResult(phaseIndex, result)
    if not phaseIndex or type(result) ~= "table" then return false end
    local progress = Save.loadProgress()
    local current = progress.phases[phaseIndex] or {
        completed = false,
        bestScore = nil,
        bestHealth = nil,
        bestRank = nil,
        attempts = 0
    }

    current.attempts = (current.attempts or 0) + 1
    if result.completed then
        current.completed = true
        if current.bestScore == nil or (result.score or 0) > current.bestScore then
            current.bestScore = result.score or 0
            current.bestHealth = result.health or 0
            current.bestRank = result.rank or "C"
        end
    end

    progress.phases[phaseIndex] = current
    progress.version = Save.VERSION
    return writeTableAtomic(Save.PROGRESS_FILE, progress)
end

function Save.clearProgress()
    return removeFile(Save.PROGRESS_FILE)
end

return Save
