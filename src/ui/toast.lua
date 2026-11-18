-- Sistema de Notificações Toast Flutuantes (Light UI)
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Fonts = require("src.ui.fonts")
local Icons = require("src.ui.icons")

local Toast = {
    message = nil,
    status = "passed",
    color = nil,
    timer = 0,
    duration = 3.0,
    alpha = 0
}

function Toast.show(msg, tagOrStatus, color, duration)
    Toast.message = msg
    Toast.color = color or Constants.COLORS.PRIMARY
    Toast.duration = duration or 3.0
    Toast.timer = Toast.duration
    Toast.alpha = 1.0

    if tagOrStatus == "failed" or tagOrStatus == "[FAIL]" or tagOrStatus == "[ALERT]" then
        Toast.status = "failed"
    elseif tagOrStatus == "warning" or tagOrStatus == "[WARN]" or tagOrStatus == "[ROLLBACK]" then
        Toast.status = "warning"
    elseif tagOrStatus == "running" then
        Toast.status = "running"
    else
        Toast.status = "passed"
    end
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
    local curFont = Fonts.set(13) or lg.getFont()
    local tw = curFont:getWidth(Toast.message)
    local w = tw + 60
    local h = 40
    local x = (Constants.BASE_WIDTH - w) / 2
    local y = 16

    local bgCol = { c.BG_SURFACE[1], c.BG_SURFACE[2], c.BG_SURFACE[3], 0.98 * Toast.alpha }
    local borderCol = { Toast.color[1], Toast.color[2], Toast.color[3], Toast.alpha }

    Renderer.drawCard(x, y, w, h, 20, bgCol, borderCol, 2, true)
    Icons.drawStatus(Toast.status, x + 22, y + h / 2, 10, 0)

    lg.setColor(c.TEXT_MAIN[1], c.TEXT_MAIN[2], c.TEXT_MAIN[3], Toast.alpha)
    lg.print(Toast.message, x + 40, y + math.floor((h - curFont:getHeight()) / 2))
end

return Toast
