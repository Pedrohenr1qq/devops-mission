-- Constantes visuais e parâmetros de jogo para DevOps Mission
-- Tema Light amigável aos olhos (inspirado em GitLab / GitHub Actions)
local Constants = {
    BASE_WIDTH = 1280,
    BASE_HEIGHT = 720,
    SAVE_SLOT_COUNT = 3,

    COLORS = {
        -- Superfícies Light
        BG_APP = { 244/255, 246/255, 250/255, 1.0 },
        BG_DARK = { 244/255, 246/255, 250/255, 1.0 }, -- alias para fundo principal
        BG_SURFACE = { 1.0, 1.0, 1.0, 1.0 },
        BG_SUBTLE = { 236/255, 240/255, 247/255, 1.0 },
        BG_CARD = { 1.0, 1.0, 1.0, 1.0 },
        BG_CARD_HOVER = { 248/255, 250/255, 253/255, 1.0 },
        SHADOW = { 15/255, 23/255, 42/255, 0.08 },
        MODAL_BACKDROP = { 15/255, 23/255, 42/255, 0.45 },

        -- Cores Semânticas Amigáveis
        PRIMARY = { 37/255, 99/255, 235/255, 1.0 },        -- Azul Índigo
        PRIMARY_SOFT = { 219/255, 234/255, 254/255, 1.0 },
        PRIMARY_DARK = { 29/255, 78/255, 216/255, 1.0 },

        SUCCESS = { 22/255, 163/255, 74/255, 1.0 },        -- Verde GitLab Pass
        SUCCESS_SOFT = { 220/255, 252/255, 231/255, 1.0 },

        WARNING = { 217/255, 119/255, 6/255, 1.0 },        -- Âmbar
        WARNING_SOFT = { 254/255, 243/255, 199/255, 1.0 },

        DANGER = { 220/255, 38/255, 38/255, 1.0 },         -- Vermelho GitLab Fail
        DANGER_SOFT = { 254/255, 226/255, 226/255, 1.0 },

        PURPLE = { 124/255, 58/255, 237/255, 1.0 },
        PURPLE_SOFT = { 237/255, 233/255, 254/255, 1.0 },

        -- Aliases legados para compatibilidade
        CYAN = { 37/255, 99/255, 235/255, 1.0 },
        EMERALD = { 22/255, 163/255, 74/255, 1.0 },
        AMBER = { 217/255, 119/255, 6/255, 1.0 },
        CRIMSON = { 220/255, 38/255, 38/255, 1.0 },

        -- Tipografia
        TEXT_MAIN = { 30/255, 41/255, 59/255, 1.0 },       -- Slate 800
        TEXT_DIM = { 100/255, 116/255, 139/255, 1.0 },     -- Slate 500
        TEXT_MUTED = { 148/255, 163/255, 184/255, 1.0 },   -- Slate 400
        TEXT_ON_DARK = { 1.0, 1.0, 1.0, 1.0 },

        -- Bordas
        BORDER = { 226/255, 232/255, 240/255, 1.0 },
        BORDER_STRONG = { 203/255, 213/255, 225/255, 1.0 },
        BORDER_TECH = { 203/255, 213/255, 225/255, 1.0 },
        BORDER_CARD = { 226/255, 232/255, 240/255, 1.0 },
    },

    GAMEPLAY = {
        INITIAL_HEALTH = 100,
        INITIAL_SCORE = 100,
        COLLAPSE_SCORE_LIMIT = -150,
        JOB_STEP_DELAY = 0.75, -- delay simulando execução real do job na pipeline
    }
}

return Constants
