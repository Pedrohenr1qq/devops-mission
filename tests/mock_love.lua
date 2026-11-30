-- Mock do ambiente Love2D para execução limpa de testes unitários em CLI pura (sem GUI)
local mockLove = {}

mockLove.timer = {
    _time = 0,
    getTime = function() return mockLove.timer._time end,
    getDelta = function() return 0.016 end,
    step = function(dt) mockLove.timer._time = mockLove.timer._time + (dt or 0.016) end
}

mockLove.audio = {
    newSource = function(path, type)
        return {
            play = function() end,
            stop = function() end,
            pause = function() end,
            isPlaying = function() return false end,
            setVolume = function() end,
            setLooping = function() end,
            seek = function() end,
            tell = function() return 0 end
        }
    end
}

local vfs = {}
mockLove.filesystem = {
    getInfo = function(path)
        if vfs[path] ~= nil then return { type = "file", size = #vfs[path] } end
        local f = io.open(path, "r")
        if f then
            f:close()
            return { type = "file", size = 100 }
        end
        return nil
    end,
    write = function(name, data)
        vfs[name] = data
        return true
    end,
    read = function(name)
        if vfs[name] then return vfs[name] end
        local f = io.open(name, "r")
        if f then
            local c = f:read("*a")
            f:close()
            return c
        end
        return nil, "File not found"
    end,
    remove = function(name)
        vfs[name] = nil
        return true
    end,
    _clearVfs = function()
        vfs = {}
    end
}

mockLove.graphics = {
    getWidth = function() return 1280 end,
    getHeight = function() return 720 end,
    setColor = function() end,
    getColor = function() return 1, 1, 1, 1 end,
    rectangle = function() end,
    polygon = function() end,
    line = function() end,
    circle = function() end,
    print = function() end,
    printf = function() end,
    newFont = function(size)
        return {
            getWidth = function(self, text) return #tostring(text) * 8 end,
            getHeight = function(self) return size or 14 end,
            getWrap = function(self, text, limit) return limit, { text } end
        }
    end,
    setFont = function() end,
    setScissor = function() end,
    push = function() end,
    pop = function() end,
    scale = function() end,
    translate = function() end
}

mockLove.keyboard = {
    isDown = function() return false end
}

mockLove.mouse = {
    getPosition = function() return 0, 0 end,
    isDown = function() return false end
}

_G.love = mockLove
return mockLove
