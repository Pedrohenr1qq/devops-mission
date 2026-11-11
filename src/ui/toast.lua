-- Sistema de Notificações Toast Flutuantes
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")

local Toast = {
    message = nil,
    icon = "[!]",
    color = nil,
    timer = 0,
    duration = 3.0,
    alpha = 0
}

function Toast.show(msg, icon, color, duration)
    Toast.message = msg
    Toast.icon = icon or "[!]"
    Toast.color = color or Constants.COLORS.CYAN
    Toast.duration = duration or 3.0
    Toast.timer = Toast.duration
    Toast.alpha = 1.0
end

function Toast.update(dt)
    if Toast.timer > 0 then
        Toast.timer = Toast.timer - dt
        if Toast.timer <= 0.4 then
            Toast.alpha = math.max(0, Toast.timer / 0.4)
        else
            Toast.alpha = 1.0
        end
    end
end

function Toast.draw()
    if Toast.timer <= 0 or not Toast.message then return end

    local lg = love.graphics
    local c = Constants.COLORS
    local text = string.format("%s %s", Toast.icon, Toast.message)
    local curFont = lg.getFont()
    local tw = curFont:getWidth(text)
    local w = tw + 32
    local h = 38
    local x = (Constants.BASE_WIDTH - w) / 2
    local y = 20

    -- Background com transparência de fade
    local bgCol = { c.BG_SURFACE[1], c.BG_SURFACE[2], c.BG_SURFACE[3], 0.95 * Toast.alpha }
    local borderCol = { Toast.color[1], Toast.color[2], Toast.color[3], Toast.alpha }

    Renderer.drawSlantedBox(x, y, w, h, 6, bgCol, borderCol, 2)

    lg.setColor(1, 1, 1, Toast.alpha)
    lg.print(text, x + 16, y + math.floor((h - curFont:getHeight()) / 2))
end

return Toast
