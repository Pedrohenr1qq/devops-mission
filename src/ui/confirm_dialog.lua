-- Diálogo Modal Reutilizável de Confirmação (Light UI)
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Fonts = require("src.ui.fonts")
local Button = require("src.ui.button")

local ConfirmDialog = {
    active = false,
    title = "",
    message = "",
    confirmLabel = "Confirmar",
    cancelLabel = "Cancelar",
    danger = false,
    onConfirm = nil,
    onCancel = nil,
    confirmBtn = nil,
    cancelBtn = nil
}

function ConfirmDialog.open(opts)
    opts = opts or {}
    ConfirmDialog.active = true
    ConfirmDialog.title = opts.title or "Confirmacao"
    ConfirmDialog.message = opts.message or ""
    ConfirmDialog.confirmLabel = opts.confirmLabel or "Confirmar"
    ConfirmDialog.cancelLabel = opts.cancelLabel or "Cancelar"
    ConfirmDialog.danger = opts.danger or false
    ConfirmDialog.onConfirm = opts.onConfirm
    ConfirmDialog.onCancel = opts.onCancel

    local mw, mh = 520, 220
    local mx = (Constants.BASE_WIDTH - mw) / 2
    local my = (Constants.BASE_HEIGHT - mh) / 2

    ConfirmDialog.cancelBtn = Button.new({
        x = mx + 40, y = my + mh - 66, w = 200, h = 44,
        label = ConfirmDialog.cancelLabel,
        onClick = function()
            local cb = ConfirmDialog.onCancel
            ConfirmDialog.close()
            if cb then cb() end
        end
    })

    ConfirmDialog.confirmBtn = Button.new({
        x = mx + mw - 240, y = my + mh - 66, w = 200, h = 44,
        label = ConfirmDialog.confirmLabel,
        primary = not ConfirmDialog.danger,
        danger = ConfirmDialog.danger,
        onClick = function()
            local cb = ConfirmDialog.onConfirm
            ConfirmDialog.close()
            if cb then cb() end
        end
    })
end

function ConfirmDialog.close()
    ConfirmDialog.active = false
    ConfirmDialog.onConfirm = nil
    ConfirmDialog.onCancel = nil
end

function ConfirmDialog.update(mx, my)
    if not ConfirmDialog.active then return end
    if ConfirmDialog.cancelBtn then ConfirmDialog.cancelBtn:update(mx, my) end
    if ConfirmDialog.confirmBtn then ConfirmDialog.confirmBtn:update(mx, my) end
end

function ConfirmDialog.mousepressed(x, y, button)
    if not ConfirmDialog.active then return false end
    if ConfirmDialog.cancelBtn and ConfirmDialog.cancelBtn:mousepressed(x, y, button) then
        return true
    end
    if ConfirmDialog.confirmBtn and ConfirmDialog.confirmBtn:mousepressed(x, y, button) then
        return true
    end
    return true -- consome cliques fora do modal enquanto aberto
end

function ConfirmDialog.keypressed(key)
    if not ConfirmDialog.active then return false end
    if key == "escape" then
        local cb = ConfirmDialog.onCancel
        ConfirmDialog.close()
        if cb then cb() end
        return true
    elseif key == "return" or key == "space" then
        local cb = ConfirmDialog.onConfirm
        ConfirmDialog.close()
        if cb then cb() end
        return true
    end
    return true
end

function ConfirmDialog.draw()
    if not ConfirmDialog.active then return end
    local lg = love.graphics
    local c = Constants.COLORS

    lg.setColor(c.MODAL_BACKDROP)
    lg.rectangle("fill", 0, 0, Constants.BASE_WIDTH, Constants.BASE_HEIGHT)

    local mw, mh = 520, 220
    local mx = (Constants.BASE_WIDTH - mw) / 2
    local my = (Constants.BASE_HEIGHT - mh) / 2

    Renderer.drawCard(mx, my, mw, mh, 16, c.BG_SURFACE, ConfirmDialog.danger and c.DANGER or c.PRIMARY, 2, true)

    Fonts.set(20)
    lg.setColor(c.TEXT_MAIN)
    lg.print(ConfirmDialog.title, mx + 28, my + 24)

    Fonts.set(14)
    lg.setColor(c.TEXT_DIM)
    lg.printf(ConfirmDialog.message, mx + 28, my + 68, mw - 56, "left")

    Fonts.set(14)
    if ConfirmDialog.cancelBtn then ConfirmDialog.cancelBtn:draw() end
    if ConfirmDialog.confirmBtn then ConfirmDialog.confirmBtn:draw() end
end

return ConfirmDialog
