-- Testes Unitários de Mecânicas e Regras Pedagógicas de DevOps Mission
local T = require("tests.test_framework")
local State = require("src.game.state")
local CICD = require("src.game.cicd")
local Kanban = require("src.game.kanban")
local Modules = require("src.game.modules")
local Metrics = require("src.game.metrics")
local Incidents = require("src.game.incidents")

-- ========================================================
-- SUÍTE: ESTADO E TELEMETRIA SRE
-- ========================================================
T.suite("Telemetria e Estado Central")

State.reset()
T.assertEqual(84, State.health, "Saúde inicial deve ser 84%")
T.assertEqual(35, State.rage, "Frustração inicial deve ser 35%")
T.assertEqual(150, State.devPoints, "Pontos de Dev iniciais devem ser 150")
T.assertEqual("playing", State.gameStatus, "Status de jogo inicial deve ser 'playing'")

-- Teste de atualização de métricas e limites
State.updateMetrics(-30, 25, 1, 40)
T.assertEqual(54, State.health, "Saúde deve decrescer para 54%")
T.assertEqual(60, State.rage, "Frustração deve subir para 60%")
T.assertEqual(1, State.deploysDone, "Deploys deve contabilizar 1")
T.assertEqual(190, State.devPoints, "Pontos de Dev devem ser 190")

-- Clamping de valores
State.updateMetrics(-100, 200, 0, 0)
T.assertEqual(0, State.health, "Saúde não pode ser negativa (clamp em 0)")
T.assertEqual(100, State.rage, "Frustração não pode passar de 100% (clamp em 100)")
T.assertEqual("defeat", State.gameStatus, "Saúde em 0% deve acionar derrota operacional")

-- ========================================================
-- SUÍTE: ESTEIRA CI/CD E O DILEMA DE SEXTA-FEIRA
-- ========================================================
T.suite("Esteira CI/CD & Pipeline Factory")

State.reset()
CICD.reset()
Modules.reset()

T.assertEqual(5, #CICD.stages, "Pipeline deve possuir 5 estágios")
T.assertEqual("danger", CICD.stages[2].state, "Estágio de testes deve iniciar em estado de falha (3 erros)")

-- Corrigir testes unitários
CICD.fixTests()
T.assertEqual("success", CICD.stages[2].state, "Estágio de testes deve estar verde após correção")
T.assertEqual("PASSED (100%)", CICD.stages[2].status, "Status deve exibir PASSED (100%)")
T.assertEqual(1, State.stats.testsFixed, "Estatística de testes corrigidos deve ser incrementada")

-- Deploy bem-sucedido com testes verdes
local deploysBefore = State.deploysDone
CICD.deployProduction()
T.assertEqual(deploysBefore + 1, State.deploysDone, "Deploy em produção deve incrementar contador")

-- Dilema de Sexta-feira: Deploy com testes quebrados sem Auto-Rollback
CICD.breakTests("Regressão provocada")
T.assertEqual("danger", CICD.stages[2].state, "Testes quebrados novamente")
local healthBefore = State.health
CICD.deployProduction()
T.assertTrue(State.health < healthBefore, "Deploy sem testes deve causar queda drástica de saúde do servidor")

-- Dilema de Sexta-feira com Auto-Rollback instalado
Modules.buy("auto_rollback")
T.assertTrue(Modules.isInstalled("auto_rollback"), "Módulo Auto-Rollback deve estar instalado")
local healthBeforeSafe = State.health
CICD.deployProduction()
T.assertEqual(healthBeforeSafe, State.health, "Auto-Rollback deve bloquear deploy arriscado e salvar o servidor")

-- ========================================================
-- SUÍTE: QUADRO KANBAN & LIMITES DE WIP
-- ========================================================
T.suite("Quadro Kanban & Limites de WIP")

Kanban.reset()
T.assertEqual(3, #Kanban.todo, "Coluna 'A Fazer' deve iniciar com 3 cards")
T.assertEqual(2, #Kanban.doing, "Coluna 'Em Execução' deve iniciar com 2 cards")
T.assertEqual(2, #Kanban.done, "Coluna 'Deploys OK' deve iniciar com 2 cards")

-- Mover card respeitando limite de WIP (limite = 3)
local successMove = Kanban.startTask(1)
T.assertTrue(successMove, "Deve permitir mover card quando WIP < 3")
T.assertEqual(3, #Kanban.doing, "Coluna 'Em Execução' deve agora ter 3 cards (no limite)")

-- Tentativa de violação do Limite de WIP
local overflowMove = Kanban.startTask(1)
T.assertFalse(overflowMove, "Deve bloquear movimentação quando WIP atingir o limite de 3")
T.assertEqual(3, #Kanban.doing, "Coluna 'Em Execução' deve manter 3 cards sem violação")

-- Concluir card do Kanban
local pointsBefore = State.devPoints
local resolveSuccess = Kanban.resolveTask(1)
T.assertTrue(resolveSuccess, "Deve concluir card em execução com sucesso")
T.assertEqual(2, #Kanban.doing, "Coluna 'Em Execução' deve reduzir para 2 cards")
T.assertTrue(State.devPoints > pointsBefore, "Concluir card deve bonificar o jogador com Pontos de Dev")

-- ========================================================
-- SUÍTE: AÇÕES TÁTICAS SRE
-- ========================================================
T.suite("Ações Táticas SRE")

State.health = 50
State.rage = 60

State.applyRollback()
T.assertTrue(State.health > 50, "Rollback deve recuperar a saúde do servidor")
T.assertTrue(State.rage < 60, "Rollback deve diminuir a frustração do cliente")
T.assertEqual(1, State.stats.rollbacksExecuted, "Contador de rollbacks executados deve ser 1")

State.scalePods()
T.assertTrue(State.health > 60, "Escalar Pods deve aumentar a resiliência do servidor")

State.flushCache()
T.assertTrue(State.devPoints > 0, "Flush de Cache deve conceder pontos por otimização")

-- ========================================================
-- SUÍTE: MÉTRICAS ÁGEIS E RELATÓRIO PEDAGÓGICO
-- ========================================================
T.suite("Métricas Ágeis & Relatório Pedagógico SRE")

State.stats.totalGameSeconds = 120
State.stats.healthySeconds = 100
State.deploysDone = 6
State.stats.failedDeploys = 1

local m = Metrics.calculate()
T.assertNotNil(m, "Relatório de métricas deve ser gerado")
T.assertEqual(6, m.deploysDone, "Métricas devem reportar 6 deploys concluídos")
T.assertTrue(m.throughput > 0, "Throughput deve ser maior que zero")
T.assertTrue(m.uptime >= 80, "Uptime do cluster deve ser >= 80%")
T.assertTrue(m.score > 0, "Score final de performance deve ser positivo")
T.assertNotNil(m.rank, "Classificação/Rank SRE deve ser atribuído")
