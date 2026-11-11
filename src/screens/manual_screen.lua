-- Tela de Manual de Sobrevivência SRE (Conteúdo Educacional e Conceitual)
local Constants = require("src.constants")
local Renderer = require("src.ui.renderer")
local Button = require("src.ui.button")
local ScreenManager = require("src.screens.screen_manager")

local ManualScreen = {
    backBtn = nil
}

function ManualScreen.enter()
    ManualScreen.backBtn = Button.new({
        x = 50, y = 645, w = 220, h = 42,
        label = "<- Voltar ao Menu", primary = true,
        onClick = function()
            ScreenManager.set("title")
        end
    })
end

function ManualScreen:update(dt)
    local mx, my = love.mouse.getPosition()
    if ManualScreen.backBtn then
        ManualScreen.backBtn:update(mx, my)
    end
end

function ManualScreen:mousepressed(x, y, button)
    if ManualScreen.backBtn and ManualScreen.backBtn:mousepressed(x, y, button) then
        return
    end
end

function ManualScreen:keypressed(key)
    if key == "escape" or key == "backspace" or key == "space" or key == "1" then
        ScreenManager.set("title")
    end
end

function ManualScreen:draw()
    local lg = love.graphics
    local c = Constants.COLORS

    -- Header
    lg.setFont(love.graphics.newFont(22))
    lg.setColor(c.TEXT_MAIN)
    lg.print("MANUAL DE SOBREVIVÊNCIA SRE // GUIA EDUCACIONAL DEVOPS", 50, 30)

    lg.setFont(love.graphics.newFont(12))
    lg.setColor(c.CYAN)
    lg.print("Conceitos Essenciais de Engenharia de Software e Operações Contínuas", 50, 62)

    lg.setColor(c.BORDER_TECH)
    lg.line(50, 85, 1230, 85)

    -- 4 Blocos Conceituais em Grid 2x2
    local sections = {
        {
            title = "01. A Esteira de CI/CD (Pipeline Factory)",
            color = c.CYAN,
            text = "A Integracao e Entrega Continuas garantem que cada alteracao passe por portoes de qualidade automatizados:\n\n- Lint: Analise estatica que padroniza o codigo e detecta erros sintaticos antes do build.\n- Testes Unitarios: Garantem que funcoes criticas nao quebrem com novos commits.\n- Docker Build & Staging: Isola dependencias e valida em ambiente identico a producao.\n- Deploy Automatizado: Reduz a intervencao manual, fonte de mais de 70% dos incidentes."
        },
        {
            title = "02. Limites de WIP no Kanban de Crises",
            color = c.EMERALD,
            text = "Trabalho em Progresso (WIP - Work In Progress) em excesso gera gargalos, atrasos e cansaco na equipe:\n\n- Puxar muitas tarefas simultaneas aumenta drasticamente o Lead Time das entregas.\n- O jogo impoe o WIP Limit de 3 cards em execucao: conclua ou resolva incidentes antes de assumir novos desafios.\n- A Lei de Little prova matematicamente que limitar o WIP estabiliza a velocidade de entrega."
        },
        {
            title = "03. O Dilema do Deploy de Sexta-feira",
            color = c.AMBER,
            text = "As 18h de sexta-feira, os desenvolvedores pressionam para publicar funcionalidades urgentes:\n\n- Deploy Imediato sem Testes: Rapido, mas com altissimo risco de queda do banco ou erro 500.\n- Deploy Gradual (Canary): Publica para 10% dos usuarios e monitora a taxa de erros.\n- Auto-Rollback: A automacao inteligente reverte a versao antes dos clientes se revoltarem caso a saude do servidor caia abaixo do aceitavel."
        },
        {
            title = "04. Metricas e Observabilidade SRE",
            color = c.PURPLE,
            text = "Operacoes modernas sao orientadas a dados e indicadores objetivos de qualidade:\n\n- Lead Time: Tempo decorrido desde o card no backlog ate a entrega em producao.\n- Taxa de Defeitos: Percentual de deploys que exigiram hotfix ou causaram incidentes.\n- Throughput: Volume de valor e tarefas entregues por unidade de tempo.\n- Uptime Saudavel: Disponibilidade dos microsservicos sem degradacao de latencia."
        }
    }

    local cardW = 570
    local cardH = 240
    local positions = {
        { x = 50, y = 105 },
        { x = 660, y = 105 },
        { x = 50, y = 375 },
        { x = 660, y = 375 }
    }

    for i, sec in ipairs(sections) do
        local pos = positions[i]
        Renderer.drawSlantedBox(pos.x, pos.y, cardW, cardH, 6, c.BG_SURFACE, sec.color, 1)

        -- Título da seção
        lg.setFont(love.graphics.newFont(14))
        lg.setColor(sec.color)
        lg.print(sec.title, pos.x + 18, pos.y + 14)

        -- Conteúdo explicativo
        lg.setFont(love.graphics.newFont(12))
        lg.setColor(c.TEXT_MAIN)
        lg.printf(sec.text, pos.x + 18, pos.y + 45, cardW - 36, "left")
    end

    -- Botão Voltar
    if ManualScreen.backBtn then
        ManualScreen.backBtn:draw()
    end

    lg.setFont(love.graphics.newFont(12))
    lg.setColor(c.TEXT_DIM)
    lg.print("Pressione [ESC] ou [ESPAÇO] para retornar ao menu principal", 300, 658)
end

return ManualScreen
