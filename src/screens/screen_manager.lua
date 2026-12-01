-- Gerenciador de Telas e Transições de Estado
local ScreenManager = {
    current = "title",
    screens = {}
}

function ScreenManager.register(name, screenObj)
    ScreenManager.screens[name] = screenObj
end

function ScreenManager.set(name, params)
    if ScreenManager.screens[name] then
        ScreenManager.current = name
        if ScreenManager.screens[name].enter then
            ScreenManager.screens[name]:enter(params)
        end
    end
end

function ScreenManager.update(dt)
    local screen = ScreenManager.screens[ScreenManager.current]
    if screen and screen.update then
        screen:update(dt)
    end
end

function ScreenManager.draw()
    local screen = ScreenManager.screens[ScreenManager.current]
    if screen and screen.draw then
        screen:draw()
    end
end

function ScreenManager.mousepressed(x, y, button)
    local screen = ScreenManager.screens[ScreenManager.current]
    if screen and screen.mousepressed then
        screen:mousepressed(x, y, button)
    end
end

function ScreenManager.mousemoved(x, y, dx, dy)
    local screen = ScreenManager.screens[ScreenManager.current]
    if screen and screen.mousemoved then
        screen:mousemoved(x, y, dx, dy)
    end
end

function ScreenManager.keypressed(key)
    local screen = ScreenManager.screens[ScreenManager.current]
    if screen and screen.keypressed then
        screen:keypressed(key)
    end
end

return ScreenManager
