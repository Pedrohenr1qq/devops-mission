-- Constantes visuais e parâmetros de jogo para DevOps Mission
-- Cores sincronizadas 1:1 com tela_do_jogo.html
local Constants = {
    BASE_WIDTH = 1280,
    BASE_HEIGHT = 720,

    -- Paleta Cyberpunk SRE
    COLORS = {
        BG_DARK = { 7/255, 9/255, 14/255, 1.0 },
        BG_SURFACE = { 15/255, 19/255, 29/255, 0.95 },
        BG_CARD = { 21/255, 27/255, 41/255, 1.0 },
        BG_CARD_HOVER = { 28/255, 36/255, 56/255, 1.0 },

        CRIMSON = { 255/255, 30/255, 83/255, 1.0 },
        CRIMSON_GLOW = { 255/255, 30/255, 83/255, 0.4 },
        AMBER = { 255/255, 170/255, 0/255, 1.0 },
        AMBER_GLOW = { 255/255, 170/255, 0/255, 0.35 },
        CYAN = { 0/255, 240/255, 255/255, 1.0 },
        CYAN_GLOW = { 0/255, 240/255, 255/255, 0.35 },
        EMERALD = { 0/255, 255/255, 136/255, 1.0 },
        EMERALD_GLOW = { 0/255, 255/255, 136/255, 0.3 },
        PURPLE = { 157/255, 78/255, 221/255, 1.0 },

        TEXT_MAIN = { 240/255, 244/255, 252/255, 1.0 },
        TEXT_DIM = { 127/255, 142/255, 163/255, 1.0 },
        TEXT_MUTED = { 80/255, 95/255, 115/255, 1.0 },

        BORDER_TECH = { 0/255, 240/255, 255/255, 0.25 },
        BORDER_HOT = { 255/255, 30/255, 83/255, 0.45 },
        BORDER_CARD = { 40/255, 52/255, 75/255, 0.8 },
    },

    -- Balanceamento da Sprint (Fase 1: O Deploy de Sexta-feira)
    GAMEPLAY = {
        SPRINT_DURATION = 180, -- 3 minutos
        TARGET_DEPLOYS = 15,
        INITIAL_HEALTH = 84,
        INITIAL_RAGE = 35,
        INITIAL_DEV_POINTS = 150,
        KANBAN_WIP_LIMIT = 3,
        INCIDENT_INTERVAL = 25, -- tempo entre incidentes automáticos
    }
}

return Constants
