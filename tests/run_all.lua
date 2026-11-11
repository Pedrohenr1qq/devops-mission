-- Executor Central da Bateria de Testes Automatizados (DevOps Mission)
package.path = "./?.lua;" .. package.path

print("==================================================")
print("  DEVOPS MISSION — TESTES AUTOMATIZADOS (LUA)")
print("==================================================")

local T = require("tests.test_framework")
require("tests.test_gameplay")

local success = T.summary()
if not success then
    os.exit(1)
end
