-- Gerenciador de Áudio com Fallback Resiliente (Padrão Crônicas da Reforma)
local Audio = {
    muted = false,
    volume = 0.8,
    sfx = {},
    bgm = nil
}

function Audio.init()
    if not love or not love.audio or not love.filesystem then return end

    local sfxFiles = {
        click = "assets/audio/sfx/click.wav",
        alert_p1 = "assets/audio/sfx/alert_p1.wav",
        test_pass = "assets/audio/sfx/test_pass.wav",
        test_fail = "assets/audio/sfx/test_fail.wav",
        rollback = "assets/audio/sfx/rollback.wav",
        ticket_done = "assets/audio/sfx/ticket_done.wav",
    }

    for name, path in pairs(sfxFiles) do
        local info = love.filesystem.getInfo and love.filesystem.getInfo(path)
        if info then
            local success, src = pcall(love.audio.newSource, path, "static")
            if success and src then
                Audio.sfx[name] = src
            end
        end
    end

    local bgmPath = "assets/audio/bgm/bgm_ops.wav"
    local bgmInfo = love.filesystem.getInfo and love.filesystem.getInfo(bgmPath)
    if bgmInfo then
        local success, src = pcall(love.audio.newSource, bgmPath, "stream")
        if success and src then
            src:setLooping(true)
            src:setVolume(Audio.volume * 0.45)
            Audio.bgm = src
        end
    end
end

function Audio.playSfx(name)
    if Audio.muted then return end
    local src = Audio.sfx[name]
    if src and love and love.audio then
        pcall(function()
            src:stop()
            src:setVolume(Audio.volume)
            src:play()
        end)
    end
end

function Audio.playBgm()
    if Audio.muted then return end
    if Audio.bgm and love and love.audio then
        pcall(function()
            if not Audio.bgm:isPlaying() then
                Audio.bgm:play()
            end
        end)
    end
end

function Audio.stopBgm()
    if Audio.bgm and love and love.audio then
        pcall(function()
            Audio.bgm:stop()
        end)
    end
end

function Audio.toggleMute()
    Audio.muted = not Audio.muted
    if Audio.muted then
        Audio.stopBgm()
    else
        Audio.playBgm()
    end
    return Audio.muted
end

return Audio
