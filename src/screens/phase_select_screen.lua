-- Tela de Seleção de Fase (Pipelines Independentes por Dificuldade)
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Fonts = require("src.ui.fonts")
local Icons = require("src.ui.icons")
local Button = require("src.ui.button")
local Viewport = require("src.ui.viewport")
local ScreenManager = require("src.screens.screen_manager")
local State = require("src.game.state")
local Save = require("src.game.save")
local Phases = require("src.game.phases")
local Audio = require("src.audio")

local PhaseSelectScreen = {
    backBtn = nil,
    cardBoxes = {},
    hoveredCard = nil,
    progress = nil,
    time = 0
}

function PhaseSelectScreen.enter()
    PhaseSelectScreen.backBtn = Button.new({
        x = 60, y = 640, w = 220, h = 46,
        icon = "git",
        label = "Voltar ao Menu",
        onClick = function()
            ScreenManager.set("title")
        end
    })
    PhaseSelectScreen.cardBoxes = {}
    PhaseSelectScreen.hoveredCard = nil
    PhaseSelectScreen.progress = Save.loadProgress()
end

local function startPhase(index)
    Audio.playSfx("click")
    State.reset(index)
    ScreenManager.set("game")
end

function PhaseSelectScreen:update(dt)
    PhaseSelectScreen.time = PhaseSelectScreen.time + dt
    local mx, my = Viewport.getMousePosition()

    if PhaseSelectScreen.backBtn then
        PhaseSelectScreen.backBtn:update(mx, my)
    end

    PhaseSelectScreen.hoveredCard = nil
    for i, box in ipairs(PhaseSelectScreen.cardBoxes) do
        if mx >= box.x and mx <= box.x + box.w and my >= box.y and my <= box.y + box.h then
            PhaseSelectScreen.hoveredCard = i
            break
        end
    end
end

function PhaseSelectScreen:mousepressed(x, y, button)
    if button ~= 1 then return end

    if PhaseSelectScreen.backBtn and PhaseSelectScreen.backBtn:mousepressed(x, y, button) then
        return
    end

    for i, box in ipairs(PhaseSelectScreen.cardBoxes) do
        if x >= box.x and x <= box.x + box.w and y >= box.y and y <= box.y + box.h then
            startPhase(i)
            return
        end
    end
end

function PhaseSelectScreen:keypressed(key)
    if key == "escape" or key == "backspace" then
        ScreenManager.set("title")
    elseif key == "1" or key == "2" or key == "3" or key == "4" then
        local idx = tonumber(key)
        if Phases[idx] then
            startPhase(idx)
        end
    end
end

function PhaseSelectScreen:draw()
    local lg = love.graphics
    local c = Constants.COLORS

    Renderer.drawSubtleGrid(Constants.BASE_WIDTH, Constants.BASE_HEIGHT, 48)

    Fonts.set(28)
    lg.setColor(c.TEXT_MAIN)
    lg.print("Escolha a Pipeline", 60, 38)

    Fonts.set(14)
    lg.setColor(c.TEXT_DIM)
    lg.print("Selecione qualquer cenario para jogar. Cada fase possui uma pipeline completa e nivel proprio.", 60, 76)

    PhaseSelectScreen.cardBoxes = {}
    local cardW, cardH = 560, 232
    local gapX, gapY = 40, 26
    local startX, startY = 60, 122

    for i, ph in ipairs(Phases) do
        local col = (i - 1) % 2
        local row = math.floor((i - 1) / 2)
        local cx = startX + col * (cardW + gapX)
        local cy = startY + row * (cardH + gapY)
        PhaseSelectScreen.cardBoxes[i] = { x = cx, y = cy, w = cardW, h = cardH }

        local isHov = (PhaseSelectScreen.hoveredCard == i)
        local diffFg, diffBg = c.SUCCESS, c.SUCCESS_SOFT
        if ph.difficulty == "Medio" then
            diffFg, diffBg = c.PRIMARY, c.PRIMARY_SOFT
        elseif ph.difficulty == "Dificil" then
            diffFg, diffBg = c.WARNING, c.WARNING_SOFT
        elseif ph.difficulty == "Expert" then
            diffFg, diffBg = c.DANGER, c.DANGER_SOFT
        end

        local borderCol = isHov and diffFg or c.BORDER_STRONG
        Renderer.drawCard(cx, cy, cardW, cardH, 16, isHov and c.BG_CARD_HOVER or c.BG_SURFACE, borderCol, isHov and 2 or 1, true)

        -- Badges no topo do card
        Renderer.drawBadge(cx + 24, cy + 20, "FASE " .. tostring(ph.id), c.PRIMARY, c.PRIMARY_SOFT, Fonts.get(11))
        Renderer.drawBadge(cx + 96, cy + 20, "Nivel: " .. (ph.difficulty or "Normal"), diffFg, diffBg, Fonts.get(11))

        local prog = PhaseSelectScreen.progress and PhaseSelectScreen.progress.phases and PhaseSelectScreen.progress.phases[i]
        if prog and prog.completed then
            Renderer.drawBadge(cx + 230, cy + 20, "CONCLUIDA", c.SUCCESS, c.SUCCESS_SOFT, Fonts.get(11))
        end

        -- Conta quantos jobs falham nesta fase
        local failCount = 0
        local totalJobs = 0
        for _, st in ipairs(ph.stages) do
            for _, jb in ipairs(st.jobs) do
                totalJobs = totalJobs + 1
                if jb.failure then failCount = failCount + 1 end
            end
        end
        Renderer.drawBadge(cx + cardW - 122, cy + 20, string.format("%d falhas", failCount), c.DANGER, c.DANGER_SOFT, Fonts.get(11))

        -- Título e Branch
        Fonts.set(20)
        lg.setColor(c.TEXT_MAIN)
        lg.print(ph.name, cx + 24, cy + 56)

        Fonts.set(12)
        Icons.drawJobIcon("git", cx + 32, cy + 94, 14, c.TEXT_DIM)
        lg.setColor(c.TEXT_DIM)
        lg.print(ph.branch .. "   •   " .. ph.subtitle, cx + 46, cy + 87)

        -- Mini preview visual dos 4 estágios da pipeline
        local miniY = cy + 122
        local miniW = 114
        local miniGap = 18
        for sIdx, st in ipairs(ph.stages) do
            local sx = cx + 24 + (sIdx - 1) * (miniW + miniGap)
            if sIdx < #ph.stages then
                Renderer.drawPipelineConnector(sx + miniW, miniY + 22, sx + miniW + miniGap, miniY + 22, c.BORDER_STRONG, 2)
            end
            Renderer.drawCard(sx, miniY, miniW, 44, 8, c.BG_APP, c.BORDER, 1, false)
            local firstJob = st.jobs[1]
            local iconKind = firstJob and firstJob.icon or "server"
            Icons.drawJobIcon(iconKind, sx + 20, miniY + 22, 16, diffFg)
            Fonts.set(11)
            lg.setColor(c.TEXT_MAIN)
            lg.print(st.name, sx + 38, miniY + 15)
        end

        -- Rodapé do card: botão visual Jogar + melhor pontuação se houver
        Fonts.set(12)
        lg.setColor(isHov and diffFg or c.PRIMARY)
        lg.print(string.format("Clique ou pressione [%d] para iniciar ->", i), cx + 24, cy + cardH - 30)
        if prog and prog.bestScore ~= nil then
            lg.setColor(c.TEXT_DIM)
            lg.printf(string.format("Recorde: %d pts (Rank %s)", prog.bestScore, prog.bestRank or "-"), cx + 24, cy + cardH - 30, cardW - 48, "right")
        end
    end

    if PhaseSelectScreen.backBtn then
        Fonts.set(14)
        PhaseSelectScreen.backBtn:draw()
    end
end

return PhaseSelectScreen
