-- Testes Unitários das Mecânicas de Pipeline CI/CD e Viewport (DevOps Mission)
local T = require("tests.test_framework")
local State = require("src.game.state")
local Phases = require("src.game.phases")
local PipelineRunner = require("src.game.pipeline_runner")
local Metrics = require("src.game.metrics")
local Save = require("src.game.save")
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

-- ========================================================
-- SUÍTE: SAVE & LOAD (PERSISTÊNCIA DE PARTIDA E PROGRESSO)
-- ========================================================
T.suite("Save & Load (Persistência)")

love.filesystem._clearVfs()
T.assertFalse(Save.hasRun(), "Nao deve existir save ativo inicialmente")

State.reset(2)
PipelineRunner.loadPhase(2)
State.applyDelta(250, -15)
State.stats.fixesApplied = 3
PipelineRunner.stages[1].jobs[1].status = "passed"
PipelineRunner.stages[1].jobs[1].rewarded = true
PipelineRunner.currentJobIdx = 2

local savedOk = Save.saveCurrentGame(State, PipelineRunner)
T.assertTrue(savedOk, "Save.saveCurrentGame deve salvar partida ativa")
T.assertTrue(Save.hasRun(), "Save.hasRun deve retornar true apos salvar")

-- Zera estado na memoria para simular reinicio do jogo
State.reset(1)
PipelineRunner.loadPhase(1)
T.assertEqual(1, State.currentPhaseIndex, "Estado resetado deve estar na Fase 1")

local loadedOk = Save.loadCurrentGame(State, PipelineRunner)
T.assertTrue(loadedOk, "Save.loadCurrentGame deve restaurar partida salva")
T.assertEqual(2, State.currentPhaseIndex, "Fase restaurada deve ser a Fase 2")
T.assertEqual(350, State.score, "Pontuacao restaurada deve ser 350 (100 inicial + 250)")
T.assertEqual(85, State.health, "Saude restaurada deve ser 85")
T.assertEqual(3, State.stats.fixesApplied, "Estatisticas restauradas devem preservar fixesApplied")
T.assertEqual("passed", PipelineRunner.stages[1].jobs[1].status, "Status do job concluido deve ser restaurado")
T.assertEqual(2, PipelineRunner.currentJobIdx, "Indice do job atual deve ser restaurado")
T.assertTrue(PipelineRunner.hasLoadedSnapshot, "Flag hasLoadedSnapshot deve ficar ativa apos load")

Save.clearRun()
T.assertFalse(Save.hasRun(), "Save.clearRun deve remover o save da partida")

-- Teste de progresso por fase (recorde e conclusao)
Save.recordPhaseResult(2, { completed = true, score = 400, health = 90, rank = "A" })
Save.recordPhaseResult(2, { completed = true, score = 200, health = 60, rank = "B" })
local prog2 = Save.getPhaseProgress(2)
T.assertNotNil(prog2, "Progresso da Fase 2 deve existir")
T.assertTrue(prog2.completed, "Fase 2 deve constar como concluida")
T.assertEqual(400, prog2.bestScore, "Recorde deve preservar a maior pontuacao (400)")
T.assertEqual("A", prog2.bestRank, "Melhor rank deve permanecer A")
T.assertEqual(2, prog2.attempts, "Numero de tentativas deve ser contabilizado")

-- Teste de resiliencia com arquivo corrompido
love.filesystem.write(Save.RUN_FILE, "codigo invalido {{{ !!!")
T.assertFalse(Save.hasRun(), "Arquivo de save corrompido deve falhar de forma segura")
T.assertFalse(Save.loadCurrentGame(State, PipelineRunner), "Load de arquivo corrompido deve retornar false")

-- ========================================================
-- SUÍTE: SAVE & LOAD MANUAL (SLOTS)
-- ========================================================
T.suite("Save & Load Manual (Slots)")

love.filesystem._clearVfs()
Save.resetLastUsedSlot()
T.assertEqual(3, Save.SLOT_COUNT, "Devem existir 3 slots manuais")
T.assertFalse(Save.hasAnySlot(), "Nao deve haver nenhum slot ocupado inicialmente")

-- 1. Salvar no slot 1 no meio de uma fase e carregar restaura score, health, estagio e job
State.reset(2)
PipelineRunner.loadPhase(2)
State.applyDelta(140, -20)
PipelineRunner.stages[1].jobs[1].status = "passed"
PipelineRunner.currentStageIdx = 1
PipelineRunner.currentJobIdx = 2

local okSave1 = Save.saveToSlot(1)
T.assertTrue(okSave1, "Save.saveToSlot(1) deve salvar com sucesso")
T.assertEqual(1, Save.getLastUsedSlot(), "getLastUsedSlot deve retornar 1")
T.assertTrue(Save.hasAnySlot(), "hasAnySlot deve retornar true apos salvar no slot 1")

State.reset(1)
PipelineRunner.loadPhase(1)
local okLoad1 = Save.loadFromSlot(1)
T.assertTrue(okLoad1, "Save.loadFromSlot(1) deve carregar com sucesso")
T.assertEqual(2, State.currentPhaseIndex, "Fase restaurada do slot 1 deve ser 2")
T.assertEqual(240, State.score, "Score restaurado do slot 1 deve ser 240")
T.assertEqual(80, State.health, "Saude restaurada do slot 1 deve ser 80")
T.assertEqual(1, PipelineRunner.currentStageIdx, "Estagio restaurado do slot 1 deve ser 1")
T.assertEqual(2, PipelineRunner.currentJobIdx, "Job restaurado do slot 1 deve ser 2")

-- 2. Salvar com pop-up de falha aberto e carregar reabre o mesmo pop-up com triedWrongOptions preservado
State.reset(1)
PipelineRunner.loadPhase(1)
local failJob = PipelineRunner.stages[1].jobs[1]
failJob.triedWrongOptions = { [1] = true }
PipelineRunner.openFailurePopup(failJob)
T.assertTrue(Save.saveToSlot(2), "Deve permitir salvar no slot 2 com pop-up aberto")
local info2 = Save.getSlotInfo(2)
T.assertNotNil(info2, "Meta do slot 2 deve existir")
T.assertTrue(info2.hasIncident, "Meta do slot 2 deve indicar incidente aberto")

State.reset(3)
PipelineRunner.loadPhase(3)
T.assertTrue(Save.loadFromSlot(2), "Carregar slot 2 deve restaurar pop-up")
T.assertNotNil(PipelineRunner.activePopup, "Pop-up de falha deve reabrir apos load")
T.assertTrue(PipelineRunner.activePopup.job.triedWrongOptions[1], "triedWrongOptions deve ser preservado")

-- 3. Slots 1, 2 e 3 sao independentes
State.reset(4)
PipelineRunner.loadPhase(4)
State.applyDelta(500, 0)
T.assertTrue(Save.saveToSlot(3), "Deve salvar Fase 4 no slot 3")
local meta1 = Save.getSlotInfo(1)
local meta3 = Save.getSlotInfo(3)
T.assertEqual(2, meta1.phaseIndex, "Slot 1 deve continuar na Fase 2")
T.assertEqual(4, meta3.phaseIndex, "Slot 3 deve estar na Fase 4")

-- 4. Sobrescrever slot substitui o conteudo e atualiza savedAt
local oldScore = meta1.score
State.reset(3)
PipelineRunner.loadPhase(3)
State.applyDelta(900, 0)
T.assertTrue(Save.saveToSlot(1), "Sobrescrever slot 1 deve funcionar")
local newMeta1 = Save.getSlotInfo(1)
T.assertEqual(3, newMeta1.phaseIndex, "Slot 1 sobrescrito deve apontar para Fase 3")
T.assertTrue(newMeta1.score ~= oldScore, "Score do slot 1 deve ser atualizado")
T.assertNotNil(newMeta1.savedAt, "savedAt deve estar preenchido")

-- 5. deleteSlot remove o arquivo e getSlotInfo retorna nil
T.assertTrue(Save.deleteSlot(1), "deleteSlot(1) deve remover slot 1")
T.assertEqual(nil, Save.getSlotInfo(1), "getSlotInfo(1) deve retornar nil apos apagar")

-- 6. loadFromSlot nao apaga o slot
T.assertTrue(Save.loadFromSlot(2), "loadFromSlot(2) deve funcionar")
T.assertNotNil(Save.getSlotInfo(2), "Slot 2 deve continuar existindo apos loadFromSlot")

-- 7. Slot invalido retorna erro sem lancar excecao
local okInv0, errInv0 = Save.saveToSlot(0)
T.assertFalse(okInv0, "saveToSlot(0) deve retornar false")
T.assertEqual("slot_invalido", errInv0, "Erro esperado para slot 0")
local okInv4, errInv4 = Save.loadFromSlot(4)
T.assertFalse(okInv4, "loadFromSlot(4) deve retornar false")
T.assertEqual("slot_invalido", errInv4, "Erro esperado para slot 4")
local okInvNil, errInvNil = Save.deleteSlot(nil)
T.assertFalse(okInvNil, "deleteSlot(nil) deve retornar false")
T.assertEqual("slot_invalido", errInvNil, "Erro esperado para slot nil")

-- 8. Arquivo corrompido: listSlots marca corrupted=true e loadFromSlot nao altera estado atual
love.filesystem.write("slot_1.lua", "sintaxe quebrada {{{")
local slotsList = Save.listSlots()
T.assertTrue(slotsList[1].corrupted, "listSlots deve marcar slot 1 como corrompido")
State.reset(2)
PipelineRunner.loadPhase(2)
State.score = 777
local okCorr, errCorr = Save.loadFromSlot(1)
T.assertFalse(okCorr, "loadFromSlot em slot corrompido deve falhar")
T.assertEqual("corrupted", errCorr, "Erro de slot corrompido deve ser 'corrupted'")
T.assertEqual(777, State.score, "Estado atual nao deve ser alterado quando load falha")

-- 9. Versao desconhecida eh tratada como corrompida
love.filesystem.write("slot_1.lua", "return { version = 999, meta = {}, state = {}, pipeline = {} }")
local _, errVer = Save.getSlotInfo(1)
T.assertEqual("corrupted", errVer, "Versao desconhecida deve ser tratada como corrompida")
Save.deleteSlot(1)

-- 10 & 11. Save.clearRun() nao toca nos slots manuais e autosave funciona em paralelo
State.reset(1)
PipelineRunner.loadPhase(1)
Save.saveCurrentGame(State, PipelineRunner)
T.assertTrue(Save.hasRun(), "Autosave deve existir")
Save.clearRun()
T.assertFalse(Save.hasRun(), "clearRun deve limpar apenas o autosave")
T.assertNotNil(Save.getSlotInfo(2), "Slot manual 2 nao deve ser apagado por clearRun")
T.assertNotNil(Save.getSlotInfo(3), "Slot manual 3 nao deve ser apagado por clearRun")

-- 12. hasAnySlot reflete slots manuais e autosave
Save.deleteSlot(2)
Save.deleteSlot(3)
T.assertFalse(Save.hasAnySlot(), "hasAnySlot deve ser false quando tudo estiver vazio")
Save.saveCurrentGame(State, PipelineRunner)
T.assertTrue(Save.hasAnySlot(), "hasAnySlot deve ser true quando apenas autosave existir")

-- 13. Menu de pausa congela PipelineRunner.update enquanto aberto
local GameScreen = require("src.screens.game_screen")
State.reset(1)
PipelineRunner.loadPhase(1)
GameScreen.enter()
local timerBeforePause = PipelineRunner.jobTimer
GameScreen.openPause()
GameScreen:update(0.5)
T.assertEqual(timerBeforePause, PipelineRunner.jobTimer, "PipelineRunner.jobTimer nao deve avancar enquanto pausado")
GameScreen.closePause()
GameScreen:update(0.2)
T.assertTrue(PipelineRunner.jobTimer > timerBeforePause, "PipelineRunner.jobTimer deve voltar a avancar apos despausar")
