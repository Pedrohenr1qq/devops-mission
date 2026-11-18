-- Cache de Fontes para evitar criação por frame no love.draw()
local Fonts = {
    cache = {}
}

function Fonts.get(size)
    size = size or 14
    if not Fonts.cache[size] then
        if love and love.graphics and love.graphics.newFont then
            Fonts.cache[size] = love.graphics.newFont(size)
        end
    end
    return Fonts.cache[size]
end

function Fonts.set(size)
    if love and love.graphics then
        local f = Fonts.get(size)
        if f then
            love.graphics.setFont(f)
        end
        return f
    end
    return nil
end

return Fonts
