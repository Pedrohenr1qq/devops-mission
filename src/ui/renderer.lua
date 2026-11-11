-- Primitivas de renderização estética Cyberpunk / Persona 5
local Constants = require("src.constants")
local Renderer = {}

-- Desenha retângulo chanfrado estilo Persona 5 / Cyberpunk HUD
function Renderer.drawSlantedBox(x, y, w, h, slant, fillColor, borderColor, borderWidth)
    slant = slant or 8
    local lg = love.graphics

    -- Vértices: top-left chanfrado, top-right reto, bottom-right chanfrado, bottom-left reto
    local vertices = {
        x + slant, y,
        x + w, y,
        x + w, y + h - slant,
        x + w - slant, y + h,
        x, y + h,
        x, y + slant
    }

    if fillColor then
        lg.setColor(fillColor)
        lg.polygon("fill", vertices)
    end

    if borderColor then
        lg.setColor(borderColor)
        lg.setLineWidth(borderWidth or 1)
        lg.polygon("line", vertices)
    end
end

-- Barra de progresso com preenchimento colorido
function Renderer.drawProgressBar(x, y, w, h, percent, fillColor, bgColor, borderColor)
    local lg = love.graphics
    percent = math.max(0, math.min(100, percent)) / 100.0

    -- Fundo do track
    lg.setColor(bgColor or Constants.COLORS.BG_CARD)
    lg.rectangle("fill", x, y, w, h, 2, 2)

    -- Preenchimento
    if percent > 0 then
        lg.setColor(fillColor)
        lg.rectangle("fill", x + 1, y + 1, math.max(2, (w - 2) * percent), h - 2, 1, 1)
    end

    -- Borda
    lg.setColor(borderColor or Constants.COLORS.BORDER_TECH)
    lg.setLineWidth(1)
    lg.rectangle("line", x, y, w, h, 2, 2)
end

-- Moldura técnica com cantoneiras de mira (Tech Reticle / HUD)
function Renderer.drawTechBorder(x, y, w, h, color, corner)
    local lg = love.graphics
    corner = corner or 8
    lg.setColor(color or Constants.COLORS.BORDER_TECH)
    lg.setLineWidth(1)

    -- Caixa base
    lg.rectangle("line", x, y, w, h)

    -- Cantoneiras destacadas
    lg.setLineWidth(2)
    -- Top-Left
    lg.line(x, y + corner, x, y, x + corner, y)
    -- Top-Right
    lg.line(x + w - corner, y, x + w, y, x + w, y + corner)
    -- Bottom-Left
    lg.line(x, y + h - corner, x, y + h, x + corner, y + h)
    -- Bottom-Right
    lg.line(x + w - corner, y + h, x + w, y + h, x + w, y + h - corner)
    lg.setLineWidth(1)
end

-- Linhas de varredura CRT (Scanlines) sutis
function Renderer.drawScanlines(w, h, alpha)
    local lg = love.graphics
    lg.setColor(0, 0, 0, alpha or 0.15)
    local step = 4
    for y = 0, h, step do
        lg.line(0, y, w, y)
    end
end

-- Badge / Tag estilizada com texto
function Renderer.drawBadge(x, y, text, fgColor, bgColor, font)
    local lg = love.graphics
    local curFont = font or lg.getFont()
    local tw = curFont:getWidth(text)
    local th = curFont:getHeight()
    local padX = 6
    local padY = 2

    lg.setColor(bgColor or { 0.1, 0.1, 0.15, 0.9 })
    lg.rectangle("fill", x, y, tw + padX * 2, th + padY * 2, 2, 2)

    lg.setColor(fgColor or Constants.COLORS.CYAN)
    lg.setLineWidth(1)
    lg.rectangle("line", x, y, tw + padX * 2, th + padY * 2, 2, 2)

    lg.print(text, x + padX, y + padY)
    return tw + padX * 2
end

return Renderer
