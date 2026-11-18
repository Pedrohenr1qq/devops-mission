-- Testes Unitários das Mecânicas de Pipeline CI/CD e Viewport (DevOps Mission)
local T = require("tests.test_framework")
local State = require("src.game.state")
local Phases = require("src.game.phases")
local PipelineRunner = require("src.game.pipeline_runner")
local Metrics = require("src.game.metrics")
local Viewport = require("src.ui.viewport")

-- ========================================================
-- SUÍTE: CONVERSÃO DE VIEWPORT (BUG DE MAXIMIZAÇÃO)
-- ========================================================
T.suite("Viewport & Coordenadas Virtuais")

Viewport.update(1920, 1080)
T.assertEqual(1.5, Viewport.scale, "Escala em 1920x1080 deve ser 1.5")
local vx, vy = Viewport.toVirtual(960, 540)
T.assertEqual(640, vx, "Centro físico X (960) deve mapear para centro virtual (640)")
T.assertEqual(360, vy, "Centro físico Y (540) deve mapear para centro virtual (360)")

-- ========================================================
-- SUÍTE: FASES DA PIPELINE E EXECUÇÃO DOS JOBS
-- ========================================================
T.suite("Pipeline Runner & Fases CI/CD")

State.reset()
PipelineRunner.loadPhase(1)
T.assertEqual(4, #Phases, "Jogo deve possuir 4 fases de pipeline")
T.assertEqual("running", PipelineRunner.stages[1].jobs[1].status, "Primeiro job deve iniciar em execucao")

-- Avança tempo para job eslint (stages[1].jobs[1]) falhar e abrir pop-up
PipelineRunner.update(1.0)
T.assertEqual("failed", PipelineRunner.stages[1].jobs[1].status, "Job eslint deve falhar com X vermelho")
PipelineRunner.update(0.6)
T.assertTrue(PipelineRunner.activePopup ~= nil, "Pop-up de falha deve abrir apos delay curto")

-- Verifica que toda falha possui 4 alternativas
for _, ph in ipairs(Phases) do
    for _, st in ipairs(ph.stages) do
        for _, jb in ipairs(st.jobs) do
            if jb.failure then
                T.assertEqual(4, #jb.failure.options, "Falha em " .. jb.name .. " deve ter 4 alternativas")
            end
        end
    end
end

-- Testa minimizar e restaurar pop-up
T.assertFalse(PipelineRunner.activePopup.minimized, "Pop-up deve abrir expandido")
PipelineRunner.togglePopupMinimized()
T.assertTrue(PipelineRunner.activePopup.minimized, "Pop-up deve minimizar ao alternar")
PipelineRunner.togglePopupMinimized()
T.assertFalse(PipelineRunner.activePopup.minimized, "Pop-up deve restaurar ao alternar novamente")

-- Escolhe uma opcao errada (aggravate = opcao 3 na Fase 1 / eslint) -> pipe reinicia do comeco
local scoreBeforeWrong = State.score
PipelineRunner.selectOption(3)
T.assertTrue(State.score < scoreBeforeWrong, "Opcao errada deve descontar pontos")
T.assertTrue(PipelineRunner.activePopup == nil, "Pop-up deve fechar para mostrar a pipe rodando novamente")
T.assertEqual("running", PipelineRunner.stages[1].jobs[1].status, "Primeiro job (eslint) deve reiniciar do comeco")
T.assertEqual("pending", PipelineRunner.stages[1].jobs[2].status, "Segundo job (unit-tests) deve aguardar na fila")

-- Avança tempo: eslint volta a falhar e reabre o pop-up
PipelineRunner.update(1.0)
T.assertEqual("failed", PipelineRunner.stages[1].jobs[1].status, "Job eslint deve falhar novamente apos rodar de novo")
PipelineRunner.update(0.6)
T.assertTrue(PipelineRunner.activePopup ~= nil, "Pop-up deve reabrir apos falhar novamente")

-- Tentar clicar novamente na opcao errada ja marcada (3) deve ser bloqueado
local scoreAfterReopen = State.score
PipelineRunner.selectOption(3)
T.assertEqual(scoreAfterReopen, State.score, "Opcao errada ja marcada nao deve descontar pontos novamente")
T.assertTrue(PipelineRunner.activePopup ~= nil, "Pop-up deve permanecer aberto ao clicar em opcao desabilitada")

-- Escolhe a opção de correção (opção 1 na Fase 1 / eslint)
local scoreBefore = State.score
PipelineRunner.selectOption(1)
T.assertTrue(PipelineRunner.activePopup == nil, "Pop-up deve fechar apos correcao")
T.assertTrue(State.score > scoreBefore, "Correcao real deve somar pontos")

-- Avança tempo: eslint passa e unit-tests inicia e falha
PipelineRunner.update(1.0)
T.assertEqual("passed", PipelineRunner.stages[1].jobs[1].status, "Job eslint deve passar com V verde")
T.assertEqual("running", PipelineRunner.stages[1].jobs[2].status, "Job unit-tests deve iniciar")

-- Verifica resumo completo de todas as 4 fases
local summary = PipelineRunner.getAllPhasesSummary()
T.assertEqual(4, #summary, "Resumo final deve conter todas as 4 fases")
T.assertEqual("passed", summary[1].stages[1].jobs[1].status, "Job eslint da Fase 1 deve aparecer como aprovado")

-- Testa seleção direta de fase (não sequencial)
State.reset(3)
PipelineRunner.loadPhase(State.selectedPhaseIndex)
T.assertEqual(3, State.currentPhaseIndex, "Deve iniciar diretamente na Fase 3 selecionada")
T.assertEqual("Fase 3: Servico de Pedidos", PipelineRunner.phase.name, "Pipeline da Fase 3 deve estar carregada")

-- ========================================================
-- SUÍTE: AGRAVAMENTO E COLAPSO DO SISTEMA
-- ========================================================
T.suite("Agravamento e Colapso do Sistema")

State.reset()
State.applyDelta(-50, -100)
T.assertEqual(0, State.health, "Saude nao pode ficar negativa")
T.assertEqual("defeat", State.gameStatus, "Saude 0% deve acionar colapso do sistema")

State.reset()
State.applyDelta(-300, 0)
T.assertEqual("defeat", State.gameStatus, "Pontuacao critica negativa deve acionar colapso")

local m = Metrics.calculate()
T.assertEqual("Sistema em Colapso", m.rank, "Rank em derrota deve indicar colapso")
