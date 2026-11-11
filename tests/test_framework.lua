-- Framework de testes unitários para DevOps Mission (padrão Crônicas da Reforma)
require("tests.mock_love")

local Framework = {
    passedTests = 0,
    failedTests = 0,
    currentSuite = "Default"
}

function Framework.suite(name)
    Framework.currentSuite = name
    print(string.format("\n=== SUÍTE: %s ===", name))
end

function Framework.assertEqual(expected, actual, testName)
    if expected == actual then
        Framework.passedTests = Framework.passedTests + 1
        print(string.format("  [OK] %s", testName))
        return true
    else
        Framework.failedTests = Framework.failedTests + 1
        print(string.format("  [FALHA] %s: Esperado [%s], obtido [%s]", testName, tostring(expected), tostring(actual)))
        return false
    end
end

function Framework.assertTrue(condition, testName)
    if condition then
        Framework.passedTests = Framework.passedTests + 1
        print(string.format("  [OK] %s", testName))
        return true
    else
        Framework.failedTests = Framework.failedTests + 1
        print(string.format("  [FALHA] %s: Condição esperada verdadeira, mas é falsa", testName))
        return false
    end
end

function Framework.assertFalse(condition, testName)
    return Framework.assertTrue(not condition, testName)
end

function Framework.assertNotNil(val, testName)
    return Framework.assertTrue(val ~= nil, testName)
end

function Framework.summary()
    print("\n--------------------------------------------------")
    print(string.format("RESULTADO: %d testes executados | %d PASSARAM | %d FALHARAM",
        Framework.passedTests + Framework.failedTests, Framework.passedTests, Framework.failedTests))
    print("--------------------------------------------------")
    return Framework.failedTests == 0
end

return Framework
