-- Primitivas de renderização limpa e moderna (Light UI / GitLab-inspired)
local Constants = require("src.constants")
local Fonts = require("src.ui.fonts")
local Renderer = {}

-- Card arredondado com sombra sutil
function Renderer.drawCard(x, y, w, h, radius, fillColor, borderColor, borderWidth, withShadow)
    local lg = love.graphics
    local c = Constants.COLORS
    radius = radius or 10

    if withShadow ~= false then
        lg.setColor(c.SHADOW)
        lg.rectangle("fill", x, y + 3, w, h, radius, radius)
    end

    if fillColor then
        lg.setColor(fillColor)
        lg.rectangle("fill", x, y, w, h, radius, radius)
    end

    if borderColor then
        lg.setColor(borderColor)
        lg.setLineWidth(borderWidth or 1)
        lg.rectangle("line", x, y, w, h, radius, radius)
        lg.setLineWidth(1)
    end
end

-- Alias de compatibilidade (sem chanfros cyberpunk)
function Renderer.drawSlantedBox(x, y, w, h, radius, fillColor, borderColor, borderWidth)
    Renderer.drawCard(x, y, w, h, math.min(12, radius or 8), fillColor, borderColor, borderWidth, true)
end

-- Barra de progresso arredondada
function Renderer.drawProgressBar(x, y, w, h, percent, fillColor, bgColor, borderColor)
    local lg = love.graphics
    local c = Constants.COLORS
    percent = math.max(0, math.min(100, percent)) / 100.0
    local r = math.min(h / 2, 6)

    lg.setColor(bgColor or c.BG_SUBTLE)
    lg.rectangle("fill", x, y, w, h, r, r)

    if percent > 0 then
        lg.setColor(fillColor or c.PRIMARY)
        local fillW = math.max(h, w * percent)
        fillW = math.min(w, fillW)
        lg.rectangle("fill", x, y, fillW, h, r, r)
    end

    if borderColor then
        lg.setColor(borderColor)
        lg.setLineWidth(1)
        lg.rectangle("line", x, y, w, h, r, r)
    end
end

-- Pill / Tag arredondada com texto
function Renderer.drawBadge(x, y, text, fgColor, bgColor, font)
    local lg = love.graphics
    local c = Constants.COLORS
    local curFont = font or lg.getFont()
    if font then lg.setFont(font) end

    local tw = curFont:getWidth(text)
    local th = curFont:getHeight()
    local padX = 10
    local padY = 4
    local w = tw + padX * 2
    local h = th + padY * 2

    lg.setColor(bgColor or c.PRIMARY_SOFT)
    lg.rectangle("fill", x, y, w, h, h / 2, h / 2)

    lg.setColor(fgColor or c.PRIMARY)
    lg.print(text, x + padX, y + padY)
    return w, h
end

-- Conector suave estilo GitLab Pipeline entre dois nós
function Renderer.drawPipelineConnector(x1, y1, x2, y2, color, width, dashed)
    local lg = love.graphics
    lg.setColor(color or Constants.COLORS.BORDER_STRONG)
    lg.setLineWidth(width or 2)

    local midX = (x1 + x2) / 2
    if math.abs(y1 - y2) < 2 then
        lg.line(x1, y1, x2, y2)
    else
        local curve = love.math.newBezierCurve(
            x1, y1,
            midX, y1,
            midX, y2,
            x2, y2
        )
        lg.line(curve:render(12))
    end
    lg.setLineWidth(1)
end

-- Grade sutil de fundo (estilo blueprint claro)
function Renderer.drawSubtleGrid(w, h, step)
    local lg = love.graphics
    step = step or 40
    lg.setColor(226/255, 232/255, 240/255, 0.45)
    lg.setLineWidth(1)
    for x = 0, w, step do
        lg.line(x, 0, x, h)
    end
    for y = 0, h, step do
        lg.line(0, y, w, y)
    end
end

function Renderer.getFont(size)
    return Fonts.get(size)
end

return Renderer
