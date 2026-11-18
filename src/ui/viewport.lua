-- Gerenciador de Viewport e Conversão de Coordenadas Virtuais (1280x720)
-- Corrige o bug de maximização/redimensionamento onde love.mouse.getPosition() retornava coordenadas físicas.
local Constants = require("src.constants")

local Viewport = {
    scale = 1.0,
    offsetX = 0,
    offsetY = 0,
    winW = Constants.BASE_WIDTH,
    winH = Constants.BASE_HEIGHT
}

function Viewport.update(w, h)
    if (not w or not h) and love and love.graphics and love.graphics.getDimensions then
        local dw, dh = love.graphics.getDimensions()
        w = w or dw
        h = h or dh
    end
    w = math.max(1, w or Constants.BASE_WIDTH)
    h = math.max(1, h or Constants.BASE_HEIGHT)

    Viewport.winW = w
    Viewport.winH = h

    local scaleX = w / Constants.BASE_WIDTH
    local scaleY = h / Constants.BASE_HEIGHT
    Viewport.scale = math.min(scaleX, scaleY)
    Viewport.offsetX = math.floor((w - (Constants.BASE_WIDTH * Viewport.scale)) / 2)
    Viewport.offsetY = math.floor((h - (Constants.BASE_HEIGHT * Viewport.scale)) / 2)
end

function Viewport.toVirtual(mx, my)
    local s = Viewport.scale
    if s <= 0 then s = 1 end
    local vx = (mx - Viewport.offsetX) / s
    local vy = (my - Viewport.offsetY) / s
    return vx, vy
end

function Viewport.getMousePosition()
    if love and love.mouse then
        local mx, my = love.mouse.getPosition()
        return Viewport.toVirtual(mx, my)
    end
    return 0, 0
end

return Viewport
