-- Componente de Botão Interativo Moderno (Light UI com suporte a Ícones)
local Constants = require("src.constants")
local Icons = require("src.ui.icons")
local Audio = require("src.audio")

local Button = {}
Button.__index = Button

function Button.new(opts)
    local self = setmetatable({}, Button)
    self.x = opts.x or 0
    self.y = opts.y or 0
    self.w = opts.w or 200
    self.h = opts.h or 45
    self.num = opts.num
    self.icon = opts.icon
    self.label = opts.label or "Action"
    self.primary = opts.primary or false
    self.danger = opts.danger or false
    self.success = opts.success or false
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
    -- Verifica coordenadas diretamente também para máxima confiabilidade
    local inside = (mx >= self.x and mx <= self.x + self.w and my >= self.y and my <= self.y + self.h)
    if button == 1 and (self.hovered or inside) and not self.disabled then
        Audio.playSfx("click")
        self.onClick()
        return true
    end
    return false
end

function Button:draw()
    local lg = love.graphics
    local c = Constants.COLORS

    local fillColor = c.BG_SURFACE
    local borderColor = c.BORDER_STRONG
    local textColor = c.TEXT_MAIN
    local iconColor = c.PRIMARY

    if self.disabled then
        fillColor = c.BG_SUBTLE
        borderColor = c.BORDER
        textColor = c.TEXT_MUTED
        iconColor = c.TEXT_MUTED
    elseif self.danger then
        fillColor = self.hovered and c.DANGER or c.DANGER_SOFT
        borderColor = c.DANGER
        textColor = self.hovered and c.TEXT_ON_DARK or c.DANGER
        iconColor = textColor
    elseif self.success then
        fillColor = self.hovered and { 21/255, 128/255, 61/255, 1.0 } or c.SUCCESS
        borderColor = c.SUCCESS
        textColor = c.TEXT_ON_DARK
        iconColor = c.TEXT_ON_DARK
    elseif self.primary then
        fillColor = self.hovered and c.PRIMARY_DARK or c.PRIMARY
        borderColor = fillColor
        textColor = c.TEXT_ON_DARK
        iconColor = c.TEXT_ON_DARK
    else
        if self.hovered then
            fillColor = c.BG_CARD_HOVER
            borderColor = c.PRIMARY
            textColor = c.PRIMARY
        end
    end

    local radius = 10
    if not self.disabled then
        lg.setColor(c.SHADOW)
        lg.rectangle("fill", self.x, self.y + 2, self.w, self.h, radius, radius)
    end

    lg.setColor(fillColor)
    lg.rectangle("fill", self.x, self.y, self.w, self.h, radius, radius)

    lg.setColor(borderColor)
    lg.setLineWidth(self.hovered and 1.5 or 1)
    lg.rectangle("line", self.x, self.y, self.w, self.h, radius, radius)
    lg.setLineWidth(1)

    local curFont = lg.getFont()
    local textY = self.y + math.floor((self.h - curFont:getHeight()) / 2)

    if self.icon then
        Icons.drawJobIcon(self.icon, self.x + 24, self.y + self.h / 2, 18, iconColor)
        lg.setColor(textColor)
        lg.print(self.label, self.x + 44, textY)
    elseif self.num then
        lg.setColor(iconColor)
        lg.print(self.num, self.x + 14, textY)
        lg.setColor(textColor)
        lg.print(self.label, self.x + 42, textY)
    else
        lg.setColor(textColor)
        local tw = curFont:getWidth(self.label)
        lg.print(self.label, self.x + math.floor((self.w - tw) / 2), textY)
    end
end

return Button
