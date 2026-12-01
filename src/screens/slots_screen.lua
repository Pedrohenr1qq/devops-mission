-- Tela de Gerenciamento de Slots de Save / Load (Manual + Autosave)
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Fonts = require("src.ui.fonts")
local Icons = require("src.ui.icons")
local Button = require("src.ui.button")
local Viewport = require("src.ui.viewport")
local Toast = require("src.ui.toast")
local ConfirmDialog = require("src.ui.confirm_dialog")
local ScreenManager = require("src.screens.screen_manager")
local Save = require("src.game.save")
local PipelineRunner = require("src.game.pipeline_runner")

local SlotsScreen = {
    mode = "load",      -- "save" | "load"
    returnTo = "title", -- "title" | "game"
    items = {},
    selectedIdx = 1,
    cardBoxes = {},
    deleteButtons = {},
    backBtn = nil
}

local function formatSlotName(slotId)
    if slotId == "auto" then
        return "Auto"
    end
    return "Slot " .. tostring(slotId)
end

local function formatTimestamp(ts)
    if type(ts) ~= "number" or ts <= 0 then
        return "--/--/---- --:--"
    end
    return os.date("%d/%m/%Y %H:%M", ts)
end

local requestDelete

local function refreshItems()
    local slots = Save.listSlots()
    SlotsScreen.items = {}
    SlotsScreen.deleteButtons = {}

    if SlotsScreen.mode == "load" and slots.auto and slots.auto.exists then
        table.insert(SlotsScreen.items, slots.auto)
    end
    for i = 1, Save.SLOT_COUNT do
        table.insert(SlotsScreen.items, slots[i])
    end

    if SlotsScreen.selectedIdx > #SlotsScreen.items then
        SlotsScreen.selectedIdx = math.max(1, #SlotsScreen.items)
    end

    local startX, startY = 60, 118
    local cardW = 1160
    local cardH = (#SlotsScreen.items >= 4) and 110 or 126
    local gapY = 14

    for i, item in ipairs(SlotsScreen.items) do
        if item.slot ~= "auto" and item.exists then
            local cy = startY + (i - 1) * (cardH + gapY)
            local delBtn = Button.new({
                x = startX + cardW - 130,
                y = cy + (cardH - 38) / 2,
                w = 106,
                h = 38,
                label = "Apagar",
                danger = true,
                onClick = function()
                    requestDelete(item)
                end
            })
            table.insert(SlotsScreen.deleteButtons, { slot = item.slot, btn = delBtn })
        end
    end
end

local function returnToOrigin()
    if SlotsScreen.returnTo == "game" then
        PipelineRunner.hasLoadedSnapshot = true
        ScreenManager.set("game", { preserveRun = true })
    else
        ScreenManager.set("title")
    end
end

local function performSave(slotId)
    local ok, err = Save.saveToSlot(slotId)
    if ok then
        Toast.show("Jogo salvo no Slot " .. tostring(slotId) .. "!", "passed", Constants.COLORS.SUCCESS)
        refreshItems()
    else
        Toast.show("Erro ao salvar (" .. tostring(err) .. ").", "failed", Constants.COLORS.DANGER)
    end
end

local function performLoad(slotId)
    local ok = Save.loadFromSlot(slotId)
    if ok then
        PipelineRunner.hasLoadedSnapshot = true
        Toast.show(formatSlotName(slotId) .. " carregado!", "passed", Constants.COLORS.PRIMARY)
        ScreenManager.set("game", { preserveRun = true })
    else
        Toast.show("Falha ao carregar " .. formatSlotName(slotId) .. ".", "failed", Constants.COLORS.DANGER)
        refreshItems()
    end
end

local function performDelete(slotId)
    local ok = Save.deleteSlot(slotId)
    if ok then
        Toast.show("Slot " .. tostring(slotId) .. " apagado.", "warning", Constants.COLORS.WARNING)
    else
        Toast.show("Nao foi possivel apagar o slot.", "failed", Constants.COLORS.DANGER)
    end
    refreshItems()
end

local function activateItem(item)
    if not item then return end

    if SlotsScreen.mode == "save" then
        if item.slot == "auto" then return end
        if item.exists then
            ConfirmDialog.open({
                title = "Sobrescrever Slot",
                message = string.format("Sobrescrever Slot %d? O save anterior sera substituido.", item.slot),
                confirmLabel = "Sobrescrever",
                danger = true,
                onConfirm = function()
                    performSave(item.slot)
                end
            })
        else
            performSave(item.slot)
        end
    else -- mode == "load"
        if not item.exists or item.corrupted then
            return
        end
        if SlotsScreen.returnTo == "game" then
            ConfirmDialog.open({
                title = "Carregar Jogo",
                message = string.format("Carregar %s? O progresso nao salvo da partida atual sera perdido.", formatSlotName(item.slot)),
                confirmLabel = "Carregar",
                danger = true,
                onConfirm = function()
                    performLoad(item.slot)
                end
            })
        else
            performLoad(item.slot)
        end
    end
end

requestDelete = function(item)
    if not item or item.slot == "auto" or not item.exists then return end
    ConfirmDialog.open({
        title = "Apagar Slot",
        message = string.format("Apagar Slot %d? Esta acao nao pode ser desfeita.", item.slot),
        confirmLabel = "Apagar",
        danger = true,
        onConfirm = function()
            performDelete(item.slot)
        end
    })
end

function SlotsScreen:enter(params)
    params = params or {}
    SlotsScreen.mode = params.mode or "load"
    SlotsScreen.returnTo = params.returnTo or "title"
    SlotsScreen.selectedIdx = 1
    SlotsScreen.cardBoxes = {}
    ConfirmDialog.close()

    SlotsScreen.backBtn = Button.new({
        x = 60, y = 640, w = 220, h = 46,
        icon = "git",
        label = "Voltar",
        onClick = returnToOrigin
    })

    refreshItems()
end

function SlotsScreen:update(dt)
    local mx, my = Viewport.getMousePosition()
    if ConfirmDialog.active then
        ConfirmDialog.update(mx, my)
        return
    end

    if SlotsScreen.backBtn then
        SlotsScreen.backBtn:update(mx, my)
    end

    for _, db in ipairs(SlotsScreen.deleteButtons) do
        if db.btn then
            db.btn:update(mx, my)
        end
    end

    for i, box in ipairs(SlotsScreen.cardBoxes) do
        if mx >= box.x and mx <= box.x + box.w and my >= box.y and my <= box.y + box.h then
            SlotsScreen.selectedIdx = i
            break
        end
    end
end

function SlotsScreen:mousepressed(x, y, button)
    if button ~= 1 then return end
    if ConfirmDialog.active then
        ConfirmDialog.mousepressed(x, y, button)
        return
    end

    if SlotsScreen.backBtn and SlotsScreen.backBtn:mousepressed(x, y, button) then
        return
    end

    for _, db in ipairs(SlotsScreen.deleteButtons) do
        if db.btn and db.btn:mousepressed(x, y, button) then
            return
        end
    end

    for i, box in ipairs(SlotsScreen.cardBoxes) do
        if x >= box.x and x <= box.x + box.w and y >= box.y and y <= box.y + box.h then
            SlotsScreen.selectedIdx = i
            activateItem(SlotsScreen.items[i])
            return
        end
    end
end

function SlotsScreen:keypressed(key)
    if ConfirmDialog.active then
        ConfirmDialog.keypressed(key)
        return
    end

    if key == "escape" or key == "backspace" then
        returnToOrigin()
    elseif key == "up" then
        SlotsScreen.selectedIdx = math.max(1, SlotsScreen.selectedIdx - 1)
    elseif key == "down" then
        SlotsScreen.selectedIdx = math.min(#SlotsScreen.items, SlotsScreen.selectedIdx + 1)
    elseif key == "return" or key == "space" then
        activateItem(SlotsScreen.items[SlotsScreen.selectedIdx])
    elseif key == "delete" then
        requestDelete(SlotsScreen.items[SlotsScreen.selectedIdx])
    end
end

function SlotsScreen:draw()
    local lg = love.graphics
    local c = Constants.COLORS

    Renderer.drawSubtleGrid(Constants.BASE_WIDTH, Constants.BASE_HEIGHT, 48)

    Fonts.set(28)
    lg.setColor(c.TEXT_MAIN)
    local titleText = (SlotsScreen.mode == "save") and "Salvar Jogo" or "Carregar Jogo"
    lg.print(titleText, 60, 36)

    Fonts.set(14)
    lg.setColor(c.TEXT_DIM)
    local subText = (SlotsScreen.mode == "save")
        and "Escolha um slot para gravar o estado atual da sua pipeline."
        or "Selecione um slot salvo para retomar exatamente do ponto gravado."
    lg.print(subText, 60, 74)

    SlotsScreen.cardBoxes = {}

    local startX, startY = 60, 118
    local cardW = 1160
    local cardH = (#SlotsScreen.items >= 4) and 110 or 126
    local gapY = 14

    for i, item in ipairs(SlotsScreen.items) do
        local cy = startY + (i - 1) * (cardH + gapY)
        SlotsScreen.cardBoxes[i] = { x = startX, y = cy, w = cardW, h = cardH }

        local isSelected = (SlotsScreen.selectedIdx == i)
        local isEmpty = (not item.exists)
        local isDisabledLoad = (SlotsScreen.mode == "load") and (isEmpty or item.corrupted)
        local borderCol = isSelected and (item.corrupted and c.DANGER or c.PRIMARY) or c.BORDER_STRONG
        local bgCol = isSelected and c.BG_CARD_HOVER or c.BG_SURFACE

        Renderer.drawCard(startX, cy, cardW, cardH, 14, bgCol, borderCol, isSelected and 2 or 1, true)

        -- Badge do Slot
        local slotLabel = formatSlotName(item.slot)
        local badgeFg = (item.slot == "auto") and c.PURPLE or c.PRIMARY
        local badgeBg = (item.slot == "auto") and c.PURPLE_SOFT or c.PRIMARY_SOFT
        Renderer.drawBadge(startX + 24, cy + 18, slotLabel, badgeFg, badgeBg, Fonts.get(12))

        if item.corrupted then
            Renderer.drawBadge(startX + 120, cy + 18, "Corrompido", c.DANGER, c.DANGER_SOFT, Fonts.get(12))
            Fonts.set(14)
            lg.setColor(c.DANGER)
            lg.print("Arquivo de save invalido ou incompativel. Voce pode apaga-lo com seguranca.", startX + 24, cy + 56)
        elseif isEmpty then
            Fonts.set(18)
            lg.setColor(c.TEXT_MUTED)
            lg.print("-- Vazio --", startX + 24, cy + 54)
            if SlotsScreen.mode == "save" then
                Fonts.set(12)
                lg.setColor(c.PRIMARY)
                lg.print("Clique ou pressione [ENTER] para salvar aqui", startX + 24, cy + cardH - 28)
            end
        else
            local meta = item.meta
            Fonts.set(18)
            lg.setColor(c.TEXT_MAIN)
            lg.print(string.format("Fase %d: %s", meta.phaseIndex or 1, meta.phaseName or ""), startX + 120, cy + 16)

            if meta.hasIncident then
                Renderer.drawBadge(startX + 660, cy + 16, "! Incidente aberto", c.WARNING, c.WARNING_SOFT, Fonts.get(11))
            end

            Fonts.set(13)
            lg.setColor(c.TEXT_DIM)
            lg.print(string.format("Estagio: %s  |  Job: %s", meta.stageName or "-", meta.jobName or "-"), startX + 24, cy + 52)
            lg.print(string.format("Pontuacao: %d pts  |  Saude: %d%%  |  Salvo em: %s",
                meta.score or 0, meta.health or 0, formatTimestamp(meta.savedAt)), startX + 24, cy + 74)

            if not isDisabledLoad then
                Fonts.set(12)
                lg.setColor(isSelected and c.PRIMARY or c.TEXT_MUTED)
                local actionText = (SlotsScreen.mode == "save") and "Clique para sobrescrever" or "Clique para carregar"
                lg.print(actionText, startX + cardW - 310, cy + 20)
            end
        end

        -- Botão Apagar pré-criado em refreshItems()
    end

    for _, db in ipairs(SlotsScreen.deleteButtons) do
        if db.btn then
            Fonts.set(13)
            db.btn:draw()
        end
    end

    if SlotsScreen.backBtn then
        Fonts.set(14)
        SlotsScreen.backBtn:draw()
    end

    Fonts.set(12)
    lg.setColor(c.TEXT_MUTED)
    lg.print("[CIMA/BAIXO] Selecionar   |   [ENTER] Confirmar   |   [DEL] Apagar   |   [ESC] Voltar", 310, 656)

    ConfirmDialog.draw()
end

return SlotsScreen
