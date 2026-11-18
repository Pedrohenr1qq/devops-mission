-- 4 Fases completas de Pipeline CI/CD (cada fase é uma pipeline inteira, com dificuldade crescente)
local Phases = {
    {
        id = 1,
        name = "Fase 1: Checkout Web",
        difficulty = "Facil",
        subtitle = "PR #142 • E-commerce Frontend",
        branch = "feature/checkout-v1",
        stages = {
            {
                name = "Verify",
                jobs = {
                    {
                        id = "eslint",
                        name = "eslint-check",
                        icon = "lint",
                        duration = 0.7,
                        failure = {
                            title = "Erros de Lint em checkout.js",
                            context = "O analisador estatico barrou o PR por codigo fora do padrao e variaveis mortas.",
                            log = "ERR: 4 variaveis nao usadas e sintaxe invalida na linha 42",
                            icon = "lint",
                            options = {
                                {
                                    label = "Corrigir codigo e rodar eslint --fix",
                                    hint = "Resolve a causa raiz mantendo o padrao do projeto",
                                    outcome = "fix",
                                    dScore = 120,
                                    dHealth = 5,
                                    feedback = "Lint limpo! Codigo padronizado."
                                },
                                {
                                    label = "Adicionar // eslint-disable-next-line",
                                    hint = "Silencia o alerta apenas neste arquivo",
                                    outcome = "workaround",
                                    dScore = 25,
                                    dHealth = -10,
                                    feedback = "Passou com ressalvas. Divida tecnica criada."
                                },
                                {
                                    label = "Deletar arquivo .eslintrc do repo",
                                    hint = "Remove todas as regras de qualidade do time",
                                    outcome = "aggravate",
                                    dScore = -100,
                                    dHealth = -25,
                                    feedback = "Padrao de codigo do time quebrou!"
                                },
                                {
                                    label = "Forcar commit com git push --no-verify",
                                    hint = "Burla os ganchos locais sem corrigir o erro",
                                    outcome = "aggravate",
                                    dScore = -85,
                                    dHealth = -20,
                                    feedback = "Codigo quebrado continuou falhando na pipe!"
                                }
                            }
                        }
                    },
                    {
                        id = "unit-tests",
                        name = "unit-tests",
                        icon = "test",
                        duration = 0.8,
                        failure = {
                            title = "2 Testes Unitarios Falharam",
                            context = "A funcao calcFrete() quebrou ao receber carrinho vazio ou CEP nulo.",
                            log = "FAIL calcFrete(): esperado 25.00, recebido NaN",
                            icon = "test",
                            options = {
                                {
                                    label = "Ignorar suite com --skip-tests",
                                    hint = "Forca a esteira a pular os testes unitarios",
                                    outcome = "aggravate",
                                    dScore = -110,
                                    dHealth = -28,
                                    feedback = "Bug critico avancou sem validacao!"
                                },
                                {
                                    label = "Tratar valor nulo e corrigir mock",
                                    hint = "Corrige calcFrete() e valida casos extremos",
                                    outcome = "fix",
                                    dScore = 130,
                                    dHealth = 8,
                                    feedback = "100% dos testes unitarios passaram!"
                                },
                                {
                                    label = "Alterar o assert do teste para NaN",
                                    hint = "Mascara o erro no teste unitario",
                                    outcome = "aggravate",
                                    dScore = -90,
                                    dHealth = -22,
                                    feedback = "Teste viciado! Erro real foi mascarado."
                                },
                                {
                                    label = "Retornar valor fixo de frete temporario",
                                    hint = "Hardcode provisorio para destravar o PR",
                                    outcome = "workaround",
                                    dScore = 20,
                                    dHealth = -12,
                                    feedback = "Passou, mas calculo de frete ficou impreciso."
                                }
                            }
                        }
                    }
                }
            },
            {
                name = "Build",
                jobs = {
                    { id = "docker-build", name = "docker-build", icon = "docker", duration = 0.65 }
                }
            },
            {
                name = "Staging",
                jobs = {
                    { id = "deploy-qa", name = "deploy-staging", icon = "server", duration = 0.6 }
                }
            },
            {
                name = "Prod",
                jobs = {
                    { id = "prod-rollout", name = "deploy-prod", icon = "rocket", duration = 0.65 }
                }
            }
        }
    },
    {
        id = 2,
        name = "Fase 2: API de Pagamentos",
        difficulty = "Medio",
        subtitle = "Pipeline #884 • Gateway Pix v2",
        branch = "release/pix-gateway",
        stages = {
            {
                name = "Verify",
                jobs = {
                    { id = "unit-tests", name = "unit-tests", icon = "test", duration = 0.55 }
                }
            },
            {
                name = "Build & Sec",
                jobs = {
                    {
                        id = "docker-build",
                        name = "docker-build",
                        icon = "docker",
                        duration = 0.8,
                        failure = {
                            title = "Timeout no Build Docker (2.4 GB)",
                            context = "A imagem ficou gigante ao copiar node_modules e arquivos temporarios para o container.",
                            log = "ERR: Contexto excedeu limite; node_modules e logs copiados",
                            icon = "docker",
                            options = {
                                {
                                    label = "Criar .dockerignore + Multi-Stage Build",
                                    hint = "Separa build de runtime e enxuga a imagem",
                                    outcome = "fix",
                                    dScore = 150,
                                    dHealth = 8,
                                    feedback = "Imagem reduzida para 140MB com build rapido!"
                                },
                                {
                                    label = "Aumentar timeout do runner para 2 horas",
                                    hint = "Evita o erro de tempo, mas mantem imagem gigante",
                                    outcome = "workaround",
                                    dScore = 15,
                                    dHealth = -14,
                                    feedback = "Build lento consumiu memoria do runner."
                                },
                                {
                                    label = "Usar cache --no-cache com imagem ubuntu:latest",
                                    hint = "Reinstala tudo do zero em base pesada",
                                    outcome = "aggravate",
                                    dScore = -115,
                                    dHealth = -28,
                                    feedback = "Tempo de build triplicou e estourou disco!"
                                },
                                {
                                    label = "Publicar imagem parcial com || true",
                                    hint = "Ignora codigo de erro do Docker no script CI",
                                    outcome = "aggravate",
                                    dScore = -130,
                                    dHealth = -34,
                                    feedback = "Container corrompido travou o registry!"
                                }
                            }
                        }
                    },
                    {
                        id = "secret-scan",
                        name = "secret-scan",
                        icon = "shield",
                        duration = 0.8,
                        failure = {
                            title = "Chave Privada Exposta no Commit",
                            context = "O scanner de seguranca encontrou uma credencial real de producao versionada no Git.",
                            log = "ALERT: PIX_WEBHOOK_SECRET encontrada em config/.env",
                            icon = "shield",
                            options = {
                                {
                                    label = "Mover para .gitignore sem revogar chave",
                                    hint = "Esconde futuros commits, mas chave antiga ja vazou",
                                    outcome = "aggravate",
                                    dScore = -125,
                                    dHealth = -30,
                                    feedback = "Credencial antiga continua exposta no historico!"
                                },
                                {
                                    label = "Revogar chave, limpar historico e usar Vault",
                                    hint = "Rotaciona o segredo e injeta via CI Secrets",
                                    outcome = "fix",
                                    dScore = 165,
                                    dHealth = 10,
                                    feedback = "Segredo rotacionado e protegido no cofre!"
                                },
                                {
                                    label = "Criptografar .env em Base64 no repositorio",
                                    hint = "Ofuscacao simples que qualquer um decodifica",
                                    outcome = "aggravate",
                                    dScore = -110,
                                    dHealth = -26,
                                    feedback = "Scanner bloqueou Base64 por inseguranca!"
                                },
                                {
                                    label = "Marcar alerta como allow_failure: true",
                                    hint = "Permite a pipeline seguir mesmo com falha",
                                    outcome = "workaround",
                                    dScore = 10,
                                    dHealth = -18,
                                    feedback = "Pipeline seguiu com risco grave de vazamento."
                                }
                            }
                        }
                    }
                }
            },
            {
                name = "Staging",
                jobs = {
                    { id = "smoke-qa", name = "smoke-qa", icon = "lint", duration = 0.6 }
                }
            },
            {
                name = "Prod",
                jobs = {
                    { id = "prod-rollout", name = "deploy-prod", icon = "rocket", duration = 0.65 }
                }
            }
        }
    },
    {
        id = 3,
        name = "Fase 3: Servico de Pedidos",
        difficulty = "Dificil",
        subtitle = "Pipeline #912 • Migracao SQL Critica",
        branch = "hotfix/orders-db",
        stages = {
            {
                name = "Verify",
                jobs = {
                    { id = "unit-tests", name = "unit-tests", icon = "test", duration = 0.55 }
                }
            },
            {
                name = "Build",
                jobs = {
                    { id = "sast-audit", name = "sast-audit", icon = "shield", duration = 0.55 }
                }
            },
            {
                name = "DB & QA",
                jobs = {
                    {
                        id = "db-migrate",
                        name = "db-migrate",
                        icon = "db",
                        duration = 0.85,
                        failure = {
                            title = "Deadlock na Tabela de Pedidos",
                            context = "A alteracao direta no banco bloqueou leituras e gravacoes enquanto clientes compravam.",
                            log = "ERR: ALTER TABLE ADD COLUMN travou escrita por 45s",
                            icon = "db",
                            options = {
                                {
                                    label = "Executar migration Expand-and-Contract",
                                    hint = "Adiciona coluna nullable e migra em lotes",
                                    outcome = "fix",
                                    dScore = 180,
                                    dHealth = 10,
                                    feedback = "Migration zero-downtime concluida!"
                                },
                                {
                                    label = "Reiniciar instancia do PostgreSQL no meio do job",
                                    hint = "Derruba locks atuais mas interrompe transacoes",
                                    outcome = "aggravate",
                                    dScore = -145,
                                    dHealth = -36,
                                    feedback = "Transacoes abortadas corromperam pedidos!"
                                },
                                {
                                    label = "Aplicar LOCK TABLE EXCLUSIVE antes do ALTER",
                                    hint = "Garante exclusividade bloqueando todo o sistema",
                                    outcome = "aggravate",
                                    dScore = -130,
                                    dHealth = -32,
                                    feedback = "Fila de conexoes estourada em todo o cluster!"
                                },
                                {
                                    label = "Encerrar queries lentas com pg_terminate_backend",
                                    hint = "Libera o lock derrubando requisicoes ativas",
                                    outcome = "workaround",
                                    dScore = 15,
                                    dHealth = -18,
                                    feedback = "Migration passou, mas gerou erros 500."
                                }
                            }
                        }
                    },
                    {
                        id = "e2e-tests",
                        name = "e2e-cypress",
                        icon = "test",
                        duration = 0.85,
                        failure = {
                            title = "Timeout Intermitente no Checkout E2E",
                            context = "O teste ponta a ponta depende de uma API externa instavel que demorou para responder.",
                            log = "ERR: Gateway externo retornou 504 apos 10000ms",
                            icon = "test",
                            options = {
                                {
                                    label = "Adicionar retry: 5 no job sem isolar rede",
                                    hint = "Mascara instabilidade gastando tempo de runner",
                                    outcome = "aggravate",
                                    dScore = -105,
                                    dHealth = -26,
                                    feedback = "Flaky test falhou de novo apos 5 tentativas!"
                                },
                                {
                                    label = "Apontar Staging para API de Producao",
                                    hint = "Usa endpoint real para evitar timeout do sandbox",
                                    outcome = "aggravate",
                                    dScore = -155,
                                    dHealth = -38,
                                    feedback = "Pedidos de teste sujaram o banco real!"
                                },
                                {
                                    label = "Usar Mock Deterministico (WireMock) no QA",
                                    hint = "Simula respostas do gateway localmente no CI",
                                    outcome = "fix",
                                    dScore = 175,
                                    dHealth = 8,
                                    feedback = "Suite E2E rapida e 100% deterministica!"
                                },
                                {
                                    label = "Pular cenario de pagamento no Cypress",
                                    hint = "Remove o teste que esta dando timeout",
                                    outcome = "workaround",
                                    dScore = 10,
                                    dHealth = -20,
                                    feedback = "Checkout ficou sem cobertura de testes."
                                }
                            }
                        }
                    }
                }
            },
            {
                name = "Prod",
                jobs = {
                    { id = "prod-rollout", name = "deploy-prod", icon = "rocket", duration = 0.65 }
                }
            }
        }
    },
    {
        id = 4,
        name = "Fase 4: Black Friday v3.0",
        difficulty = "Expert",
        subtitle = "Release #999 • Trafego Global 10x",
        branch = "main/black-friday",
        stages = {
            {
                name = "Verify",
                jobs = {
                    { id = "unit-tests", name = "unit-tests", icon = "test", duration = 0.55 }
                }
            },
            {
                name = "Security",
                jobs = {
                    {
                        id = "sast-audit",
                        name = "sast-audit",
                        icon = "shield",
                        duration = 0.85,
                        failure = {
                            title = "CVE Critica (CVSS 9.8) em Dependencia",
                            context = "A auditoria detectou uma falha grave que permite execucao remota de codigo via JSON.",
                            log = "CRITICAL: RCE detectada em fast-json-parser@1.4.0",
                            icon = "shield",
                            options = {
                                {
                                    label = "Atualizar lib com patch e rodar regression",
                                    hint = "Corrige a CVE mantendo compatibilidade da API",
                                    outcome = "fix",
                                    dScore = 190,
                                    dHealth = 10,
                                    feedback = "Dependencia corrigida e validada!"
                                },
                                {
                                    label = "Adicionar CVE na lista .trivyignore",
                                    hint = "Suprime o alerta critico sem atualizar o pacote",
                                    outcome = "aggravate",
                                    dScore = -160,
                                    dHealth = -38,
                                    feedback = "Sistema subiu vulneravel a execucao remota!"
                                },
                                {
                                    label = "Bloquear header User-Agent no WAF apenas",
                                    hint = "Mitigacao parcial que nao fecha o vetor real",
                                    outcome = "workaround",
                                    dScore = 15,
                                    dHealth = -20,
                                    feedback = "Mitigacao fragil, mas pipeline seguiu."
                                },
                                {
                                    label = "Remover parser e usar eval() nativo",
                                    hint = "Substitui a lib por interpretacao dinamica",
                                    outcome = "aggravate",
                                    dScore = -180,
                                    dHealth = -45,
                                    feedback = "Injecao de codigo critica exposta!"
                                }
                            }
                        }
                    }
                }
            },
            {
                name = "Canary",
                jobs = {
                    {
                        id = "canary-deploy",
                        name = "canary-10%",
                        icon = "rocket",
                        duration = 0.85,
                        failure = {
                            title = "Erro 502 no Canary (15% dos usuarios)",
                            context = "Os novos pods sobem, mas o balanceador nao consegue validar a rota de saude.",
                            log = "WARN: Pods v3.0 falharam no readinessProbe /health",
                            icon = "rocket",
                            options = {
                                {
                                    label = "Promover para 100% para aquecer o cache",
                                    hint = "Aposta que o erro some com mais replicas",
                                    outcome = "aggravate",
                                    dScore = -190,
                                    dHealth = -50,
                                    feedback = "APAGAO! Producao inteira caiu com 502!"
                                },
                                {
                                    label = "Desabilitar readinessProbe no Deployment",
                                    hint = "Faz o Kubernetes marcar o pod como Ready",
                                    outcome = "aggravate",
                                    dScore = -150,
                                    dHealth = -38,
                                    feedback = "Pods sem inicializar receberam trafego real!"
                                },
                                {
                                    label = "Rollback Canary + corrigir rota /health",
                                    hint = "Protege usuarios e ajusta porta do container",
                                    outcome = "fix",
                                    dScore = 200,
                                    dHealth = 10,
                                    feedback = "Canary estavel com 0% de erro 502!"
                                },
                                {
                                    label = "Reduzir canary para 1% e aumentar timeout",
                                    hint = "Contem o impacto mas mantem bug em producao",
                                    outcome = "workaround",
                                    dScore = 15,
                                    dHealth = -18,
                                    feedback = "1% dos clientes ainda sofreu erro 502."
                                }
                            }
                        }
                    }
                }
            },
            {
                name = "Prod",
                jobs = {
                    {
                        id = "ram-probe",
                        name = "health-probe",
                        icon = "heart",
                        duration = 0.85,
                        failure = {
                            title = "Memoria RAM em 96% sob Pico de Trafego",
                            context = "O excesso de acessos da Black Friday esgotou a memoria das poucas replicas ativas.",
                            log = "ALERT: OOMKilled iminente nos nos da Black Friday",
                            icon = "server",
                            options = {
                                {
                                    label = "Remover limits de memoria do Pod YAML",
                                    hint = "Deixa o container usar toda a RAM do servidor",
                                    outcome = "aggravate",
                                    dScore = -170,
                                    dHealth = -45,
                                    feedback = "Kernel Panic derrubou os nos do cluster!"
                                },
                                {
                                    label = "Ativar HPA (Auto-Scaling) + Cache Redis",
                                    hint = "Escala replicas e reduz carga repetida",
                                    outcome = "fix",
                                    dScore = 220,
                                    dHealth = 12,
                                    feedback = "Cluster escalado! Latencia caiu 60%."
                                },
                                {
                                    label = "CronJob reiniciando pods a cada 3 minutos",
                                    hint = "Limpa RAM forcando quedas periodicas",
                                    outcome = "workaround",
                                    dScore = 15,
                                    dHealth = -22,
                                    feedback = "Sistema instavel com micro-quedas."
                                },
                                {
                                    label = "Limitar conexoes no Nginx para 500/seg",
                                    hint = "Descarta clientes pagantes com erro 503",
                                    outcome = "aggravate",
                                    dScore = -140,
                                    dHealth = -35,
                                    feedback = "Clientes bloqueados na Black Friday!"
                                }
                            }
                        }
                    },
                    { id = "prod-full", name = "prod-100%", icon = "trophy", duration = 0.65 }
                }
            }
        }
    }
}

return Phases
