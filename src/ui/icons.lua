-- Biblioteca de Ícones Vetoriais e Ilustrações DevOps (LÖVE 2D)
local Constants = require("src.constants")
local Icons = {}

-- Ícone de Status estilo GitLab / GitHub Actions
-- status: "pending" | "running" | "passed" | "failed" | "warning"
function Icons.drawStatus(status, cx, cy, r, time)
    local lg = love.graphics
    local c = Constants.COLORS
    r = r or 13
    time = time or 0

    if status == "passed" then
        lg.setColor(c.SUCCESS)
        lg.circle("fill", cx, cy, r)
        lg.setColor(1, 1, 1, 1)
        lg.setLineWidth(math.max(2, r * 0.22))
        lg.line(cx - r * 0.42, cy + r * 0.02, cx - r * 0.1, cy + r * 0.36, cx + r * 0.46, cy - r * 0.34)
        lg.setLineWidth(1)

    elseif status == "failed" then
        lg.setColor(c.DANGER)
        lg.circle("fill", cx, cy, r)
        lg.setColor(1, 1, 1, 1)
        lg.setLineWidth(math.max(2, r * 0.22))
        local d = r * 0.36
        lg.line(cx - d, cy - d, cx + d, cy + d)
        lg.line(cx + d, cy - d, cx - d, cy + d)
        lg.setLineWidth(1)

    elseif status == "running" then
        lg.setColor(c.PRIMARY_SOFT)
        lg.circle("fill", cx, cy, r)
        lg.setColor(c.BORDER_STRONG)
        lg.setLineWidth(math.max(2, r * 0.22))
        lg.circle("line", cx, cy, r * 0.65)
        -- Arco giratório
        local startAngle = (time * 5.0) % (math.pi * 2)
        lg.setColor(c.PRIMARY)
        lg.arc("line", "open", cx, cy, r * 0.65, startAngle, startAngle + math.pi * 1.2)
        lg.setLineWidth(1)

    elseif status == "warning" then
        lg.setColor(c.WARNING)
        lg.circle("fill", cx, cy, r)
        lg.setColor(1, 1, 1, 1)
        lg.setLineWidth(math.max(2, r * 0.2))
        lg.line(cx, cy - r * 0.42, cx, cy + r * 0.12)
        lg.circle("fill", cx, cy + r * 0.38, math.max(1.5, r * 0.13))
        lg.setLineWidth(1)

    else -- pending / skipped
        lg.setColor(c.BG_SUBTLE)
        lg.circle("fill", cx, cy, r)
        lg.setColor(c.BORDER_STRONG)
        lg.setLineWidth(1.5)
        lg.circle("line", cx, cy, r)
        lg.setColor(c.TEXT_MUTED)
        lg.circle("fill", cx - r * 0.32, cy, r * 0.12)
        lg.circle("fill", cx, cy, r * 0.12)
        lg.circle("fill", cx + r * 0.32, cy, r * 0.12)
        lg.setLineWidth(1)
    end
end

-- Ícones temáticos de Jobs e Métricas
-- kind: "git" | "lint" | "test" | "docker" | "shield" | "db" | "rocket" | "server" | "heart" | "trophy" | "alert" | "wrench"
function Icons.drawJobIcon(kind, cx, cy, size, color)
    local lg = love.graphics
    local s = (size or 20) * 0.5
    lg.setColor(color or Constants.COLORS.PRIMARY)
    lg.setLineWidth(2)

    if kind == "git" then
        lg.line(cx - s * 0.4, cy - s * 0.6, cx - s * 0.4, cy + s * 0.6)
        lg.line(cx - s * 0.4, cy + s * 0.1, cx + s * 0.4, cy - s * 0.3)
        lg.circle("fill", cx - s * 0.4, cy - s * 0.6, s * 0.22)
        lg.circle("fill", cx - s * 0.4, cy + s * 0.6, s * 0.22)
        lg.circle("fill", cx + s * 0.4, cy - s * 0.3, s * 0.22)

    elseif kind == "lint" then
        -- < / >
        lg.line(cx - s * 0.3, cy - s * 0.45, cx - s * 0.75, cy, cx - s * 0.3, cy + s * 0.45)
        lg.line(cx + s * 0.3, cy - s * 0.45, cx + s * 0.75, cy, cx + s * 0.3, cy + s * 0.45)
        lg.line(cx + s * 0.12, cy - s * 0.55, cx - s * 0.12, cy + s * 0.55)

    elseif kind == "test" then
        -- Frasco / Beaker de teste
        lg.line(cx - s * 0.25, cy - s * 0.7, cx + s * 0.25, cy - s * 0.7)
        lg.line(cx - s * 0.18, cy - s * 0.7, cx - s * 0.18, cy - s * 0.2, cx - s * 0.65, cy + s * 0.65, cx + s * 0.65, cy + s * 0.65, cx + s * 0.18, cy - s * 0.2, cx + s * 0.18, cy - s * 0.7)
        lg.line(cx - s * 0.35, cy + s * 0.3, cx + s * 0.35, cy + s * 0.3)

    elseif kind == "docker" then
        -- Container 3D / Caixas
        lg.rectangle("line", cx - s * 0.7, cy - s * 0.2, s * 1.4, s * 0.8, 2, 2)
        lg.rectangle("line", cx - s * 0.45, cy - s * 0.65, s * 0.4, s * 0.4, 1, 1)
        lg.rectangle("line", cx + s * 0.05, cy - s * 0.65, s * 0.4, s * 0.4, 1, 1)

    elseif kind == "shield" then
        -- Escudo de segurança
        lg.polygon("line",
            cx, cy - s * 0.8,
            cx + s * 0.65, cy - s * 0.45,
            cx + s * 0.55, cy + s * 0.25,
            cx, cy + s * 0.85,
            cx - s * 0.55, cy + s * 0.25,
            cx - s * 0.65, cy - s * 0.45
        )
        lg.line(cx - s * 0.22, cy, cx - s * 0.03, cy + s * 0.2, cx + s * 0.3, cy - s * 0.22)

    elseif kind == "db" then
        -- Banco de dados (cilindro)
        lg.ellipse("line", cx, cy - s * 0.45, s * 0.6, s * 0.25)
        lg.line(cx - s * 0.6, cy - s * 0.45, cx - s * 0.6, cy + s * 0.45)
        lg.line(cx + s * 0.6, cy - s * 0.45, cx + s * 0.6, cy + s * 0.45)
        lg.arc("line", "open", cx, cy + s * 0.45, s * 0.6, 0, math.pi)

    elseif kind == "rocket" then
        -- Foguete de Deploy
        lg.polygon("line",
            cx, cy - s * 0.85,
            cx + s * 0.4, cy - s * 0.1,
            cx + s * 0.28, cy + s * 0.45,
            cx - s * 0.28, cy + s * 0.45,
            cx - s * 0.4, cy - s * 0.1
        )
        lg.circle("line", cx, cy - s * 0.15, s * 0.16)
        lg.line(cx - s * 0.28, cy + s * 0.25, cx - s * 0.65, cy + s * 0.6, cx - s * 0.28, cy + s * 0.45)
        lg.line(cx + s * 0.28, cy + s * 0.25, cx + s * 0.65, cy + s * 0.6, cx + s * 0.28, cy + s * 0.45)

    elseif kind == "server" then
        -- Rack de Servidor
        lg.rectangle("line", cx - s * 0.65, cy - s * 0.65, s * 1.3, s * 0.52, 2, 2)
        lg.rectangle("line", cx - s * 0.65, cy + s * 0.1, s * 1.3, s * 0.52, 2, 2)
        lg.circle("fill", cx - s * 0.35, cy - s * 0.39, s * 0.12)
        lg.circle("fill", cx - s * 0.35, cy + s * 0.36, s * 0.12)

    elseif kind == "heart" then
        -- Pulso / Saúde do sistema
        lg.circle("line", cx, cy, s * 0.78)
        lg.line(cx - s * 0.55, cy + s * 0.05, cx - s * 0.22, cy + s * 0.05, cx - s * 0.08, cy - s * 0.38, cx + s * 0.12, cy + s * 0.38, cx + s * 0.28, cy + s * 0.05, cx + s * 0.55, cy + s * 0.05)

    elseif kind == "trophy" then
        -- Troféu / Pontos
        lg.polygon("line",
            cx - s * 0.55, cy - s * 0.65,
            cx + s * 0.55, cy - s * 0.65,
            cx + s * 0.35, cy + s * 0.1,
            cx - s * 0.35, cy + s * 0.1
        )
        lg.line(cx, cy + s * 0.1, cx, cy + s * 0.58)
        lg.line(cx - s * 0.4, cy + s * 0.6, cx + s * 0.4, cy + s * 0.6)

    elseif kind == "alert" then
        -- Triângulo de Alerta
        lg.polygon("line", cx, cy - s * 0.75, cx + s * 0.75, cy + s * 0.6, cx - s * 0.75, cy + s * 0.6)
        lg.line(cx, cy - s * 0.25, cx, cy + s * 0.2)
        lg.circle("fill", cx, cy + s * 0.4, s * 0.1)

    else -- wrench / default
        lg.circle("line", cx, cy, s * 0.65)
        lg.circle("fill", cx, cy, s * 0.22)
    end

    lg.setLineWidth(1)
end

-- Ilustração animada de Pipeline na Tela Inicial (substitui parede de texto)
function Icons.drawHeroPipelineIllustration(x, y, w, h, time)
    local lg = love.graphics
    local c = Constants.COLORS
    time = time or 0

    -- Card de fundo
    lg.setColor(c.SHADOW)
    lg.rectangle("fill", x, y + 4, w, h, 14, 14)
    lg.setColor(c.BG_SURFACE)
    lg.rectangle("fill", x, y, w, h, 14, 14)
    lg.setColor(c.BORDER)
    lg.setLineWidth(1)
    lg.rectangle("line", x, y, w, h, 14, 14)

    -- Barra superior estilo janela GitLab
    lg.setColor(c.BG_SUBTLE)
    lg.rectangle("fill", x + 1, y + 1, w - 2, 42, 13, 13)
    lg.rectangle("fill", x + 1, y + 25, w - 2, 18)

    -- Bolinhas da janela
    lg.setColor(c.DANGER)
    lg.circle("fill", x + 22, y + 22, 5)
    lg.setColor(c.WARNING)
    lg.circle("fill", x + 40, y + 22, 5)
    lg.setColor(c.SUCCESS)
    lg.circle("fill", x + 58, y + 22, 5)

    -- Nuvem / Servidor no topo direito da ilustração
    local cy = y + 165
    local cycle = time % 6.0
    local nodes = {
        { label = "Code",   kind = "git",    nx = x + 85,  ny = cy - 45 },
        { label = "Tests",  kind = "test",   nx = x + 235, ny = cy - 45 },
        { label = "Build",  kind = "docker", nx = x + 235, ny = cy + 55 },
        { label = "Audit",  kind = "shield", nx = x + 385, ny = cy + 5 },
        { label = "Deploy", kind = "rocket", nx = x + 525, ny = cy + 5 },
    }

    -- Conectores animados
    lg.setLineWidth(3)
    lg.setColor(c.SUCCESS)
    lg.line(nodes[1].nx + 42, nodes[1].ny, nodes[2].nx - 42, nodes[2].ny)
    lg.line(nodes[1].nx + 28, nodes[1].ny + 20, nodes[3].nx - 42, nodes[3].ny)
    lg.setColor(cycle > 2.5 and c.PRIMARY or c.BORDER_STRONG)
    lg.line(nodes[2].nx + 42, nodes[2].ny, nodes[4].nx - 42, nodes[4].ny - 10)
    lg.line(nodes[3].nx + 42, nodes[3].ny, nodes[4].nx - 42, nodes[4].ny + 10)
    lg.setColor(cycle > 4.2 and c.SUCCESS or c.BORDER_STRONG)
    lg.line(nodes[4].nx + 42, nodes[4].ny, nodes[5].nx - 42, nodes[5].ny)
    lg.setLineWidth(1)

    -- Nós de exemplo animados
    for i, n in ipairs(nodes) do
        local st = "pending"
        if i == 1 then
            st = "passed"
        elseif i == 2 then
            st = (cycle < 2.2) and "failed" or "passed"
        elseif i == 3 then
            st = (cycle < 1.5) and "running" or "passed"
        elseif i == 4 then
            st = (cycle < 3.0) and "pending" or ((cycle < 4.2) and "running" or "passed")
        elseif i == 5 then
            st = (cycle < 4.5) and "pending" or "passed"
        end

        local nw, nh = 104, 58
        local bx, by = n.nx - nw / 2, n.ny - nh / 2
        local borderCol = c.BORDER_STRONG
        if st == "passed" then borderCol = c.SUCCESS
        elseif st == "failed" then borderCol = c.DANGER
        elseif st == "running" then borderCol = c.PRIMARY end

        lg.setColor(c.BG_SURFACE)
        lg.rectangle("fill", bx, by, nw, nh, 10, 10)
        lg.setColor(borderCol)
        lg.setLineWidth(2)
        lg.rectangle("line", bx, by, nw, nh, 10, 10)
        lg.setLineWidth(1)

        Icons.drawStatus(st, bx + 22, n.ny, 11, time)
        Icons.drawJobIcon(n.kind, bx + nw - 22, n.ny - 6, 18, borderCol)

        lg.setColor(c.TEXT_MAIN)
        lg.print(n.label, bx + 42, n.ny + 8)
    end

    -- Mini cards visuais na parte inferior da ilustração
    local cardY = y + 295
    local miniCards = {
        { title = "4 Fases", sub = "Pipelines Reais", icon = "git", col = c.PRIMARY, bg = c.PRIMARY_SOFT },
        { title = "Jobs Vivos", sub = "Passou / Falhou", icon = "test", col = c.SUCCESS, bg = c.SUCCESS_SOFT },
        { title = "Decisões", sub = "Evite o Colapso", icon = "shield", col = c.WARNING, bg = c.WARNING_SOFT },
    }
    for i, mc in ipairs(miniCards) do
        local cx = x + 24 + (i - 1) * 192
        lg.setColor(c.BG_APP)
        lg.rectangle("fill", cx, cardY, 176, 92, 10, 10)
        lg.setColor(c.BORDER)
        lg.rectangle("line", cx, cardY, 176, 92, 10, 10)

        lg.setColor(mc.bg)
        lg.circle("fill", cx + 32, cardY + 34, 18)
        Icons.drawJobIcon(mc.icon, cx + 32, cardY + 34, 18, mc.col)

        lg.setColor(c.TEXT_MAIN)
        lg.print(mc.title, cx + 60, cardY + 22)
        lg.setColor(c.TEXT_DIM)
        lg.print(mc.sub, cx + 20, cardY + 62)
    end
end

-- Ilustração grande de status (Vitória / Colapso / Alerta)
function Icons.drawSystemIllustration(kind, cx, cy, size, time)
    local lg = love.graphics
    local c = Constants.COLORS
    local s = (size or 80) * 0.5
    time = time or 0

    if kind == "victory" then
        lg.setColor(c.SUCCESS_SOFT)
        lg.circle("fill", cx, cy, s * 1.15)
        lg.setColor(c.SUCCESS)
        lg.setLineWidth(3)
        lg.circle("line", cx, cy, s * 1.15)
        Icons.drawJobIcon("trophy", cx, cy, size * 0.85, c.SUCCESS)
    elseif kind == "collapse" then
        local pulse = math.sin(time * 6) * 3
        lg.setColor(c.DANGER_SOFT)
        lg.circle("fill", cx, cy, s * 1.15 + pulse)
        lg.setColor(c.DANGER)
        lg.setLineWidth(3)
        lg.circle("line", cx, cy, s * 1.15 + pulse)
        Icons.drawJobIcon("alert", cx, cy - 2, size * 0.85, c.DANGER)
    else
        lg.setColor(c.DANGER_SOFT)
        lg.circle("fill", cx, cy, s)
        lg.setColor(c.DANGER)
        lg.setLineWidth(2)
        lg.circle("line", cx, cy, s)
        Icons.drawJobIcon(kind or "alert", cx, cy, size * 0.65, c.DANGER)
    end
    lg.setLineWidth(1)
end

return Icons
