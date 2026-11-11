-- Componente de Botão Interativo com Estilo Chanfrado e Hover
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Audio = require("src.audio")

local Button = {}
Button.__index = Button

function Button.new(opts)
    local self = setmetatable({}, Button)
    self.x = opts.x or 0
    self.y = opts.y or 0
    self.w = opts.w or 200
    self.h = opts.h or 45
    self.num = opts.num -- opcional (ex: "01", "02")
    self.label = opts.label or "Action"
    self.sublabel = opts.sublabel
    self.slanted = opts.slanted ~= false
    self.primary = opts.primary or false
    self.danger = opts.danger or false
    self.warning = opts.warning or false
    self.disabled = opts.disabled or false
    self.onClick = opts.onClick or function() end

    self.hovered = false
    self.wasHovered = false
    return self
end

function Button:update(mx, my)
    if self.disabled then
        self.hovered = false
        return
    end

    self.hovered = (mx >= self.x and mx <= self.x + self.w and my >= self.y and my <= self.y + self.h)
    if self.hovered and not self.wasHovered then
        Audio.playSfx("click")
    end
    self.wasHovered = self.hovered
end

function Button:mousepressed(mx, my, button)
    if button == 1 and self.hovered and not self.disabled then
        Audio.playSfx("click")
        self.onClick()
        return true
    end
    return false
end

function Button:draw()
    local lg = love.graphics
    local c = Constants.COLORS

    local fillColor = c.BG_CARD
    local borderColor = c.BORDER_TECH
    local textColor = c.TEXT_MAIN
    local numColor = c.CYAN

    if self.disabled then
        fillColor = { 0.05, 0.07, 0.1, 0.6 }
        borderColor = { 0.2, 0.25, 0.3, 0.4 }
        textColor = c.TEXT_MUTED
        numColor = c.TEXT_MUTED
    elseif self.danger then
        borderColor = c.CRIMSON
        numColor = c.CRIMSON
        fillColor = self.hovered and { 0.4, 0.05, 0.1, 0.9 } or { 0.15, 0.03, 0.06, 0.8 }
    elseif self.primary then
        borderColor = c.CYAN
        if self.hovered then
            fillColor = { 0.0, 0.35, 0.45, 0.95 }
            textColor = { 1, 1, 1, 1 }
        else
            fillColor = { 0.02, 0.15, 0.22, 0.85 }
        end
    else
        if self.hovered then
            fillColor = c.BG_CARD_HOVER
            borderColor = c.CYAN
            textColor = { 1, 1, 1, 1 }
        end
    end

    local slant = self.slanted and 8 or 4
    Renderer.drawSlantedBox(self.x, self.y, self.w, self.h, slant, fillColor, borderColor, self.hovered and 2 or 1)

    -- Conteúdo textual
    local curFont = lg.getFont()
    local textY = self.y + math.floor((self.h - curFont:getHeight()) / 2)

    if self.num then
        lg.setColor(numColor)
        lg.print(self.num, self.x + 12, textY)
        lg.setColor(textColor)
        lg.print(self.label, self.x + 42, textY)
    else
        lg.setColor(textColor)
        local tw = curFont:getWidth(self.label)
        lg.print(self.label, self.x + math.floor((self.w - tw) / 2), textY)
    end

    -- Pequeno indicador de hover na direita
    if self.hovered and not self.disabled then
        lg.setColor(self.danger and c.CRIMSON or c.CYAN)
        lg.rectangle("fill", self.x + self.w - 8, self.y + 6, 3, self.h - 12)
    end
end

return Button
