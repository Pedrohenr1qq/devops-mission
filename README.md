# DevOps Mission — Da Implementação à Produção

Simulador tático de gerenciamento de crises e operações contínuas (SRE / DevOps) desenvolvido em **Lua** utilizando a engine **LÖVE 2D (Love2D 11.5)**.

Inspirado no roteiro pedagógico de `pitch.pdf`, nas diretrizes acadêmicas de `esboco_jogo.txt` e fielmente adaptado da interface visual cyberpunk de `tela_do_jogo.html`.

---

## 🎮 Como Jogar

### Pré-requisitos
- **LÖVE 2D** (`love` >= 11.4 instalado no sistema).

### Inicialização
Para iniciar o jogo, execute no terminal:
```bash
./run_game.sh
# ou diretamente:
love .
```

### Controles
- **Mouse**: Clique nos botões, nós da esteira CI/CD, módulos de automação e cartões do Kanban.
- **Teclado**:
  - `[1]`: Voltar ao Menu Inicial (Title Screen)
  - `[2]`: Acessar o Dashboard de Gameplay
  - `[ESPAÇO]`: Iniciar Sprint / Deploy Imediato em Produção
  - `[F]`: Corrigir suíte de testes unitários na esteira CI/CD
  - `[R]`: Acionar Rollback Emergencial SRE
  - `[S]`: Escalar +3 Pods (Kubernetes HPA)
  - `[M]`: Abrir Manual de Sobrevivência SRE
  - `[0]`: Mutar / Desmutar áudio e efeitos sonoros
  - `[Ctrl + F]` ou `[F11]`: Alternar Tela Cheia (Fullscreen)

---

## 🛠️ Arquitetura do Projeto

O projeto adota os padrões arquiteturais modulares e boas práticas validadas em *Crônicas da Reforma* (`~/reformation-rpg`):

```
devops-mission/
├── conf.lua                 # Configuração de janela (1280x720, resizable)
├── main.lua                 # Loop LÖVE 2D com escala proporcional e letterboxing
├── run_game.sh              # Script de execução rápida
├── assets/
│   └── audio/
│       ├── sfx/             # Efeitos sonoros sintetizados (alert_p1, test_pass, rollback, etc.)
│       └── bgm/             # Trilha sonora procedural chiptune/synthwave
├── scripts/
│   └── generate_sfx.py      # Sintetizador procedural em Python puro (skill retro-audio-synth)
├── src/
│   ├── constants.lua        # Cores hexadecimais de tela_do_jogo.html e balanceamento
│   ├── audio.lua            # Gerenciador resiliente de áudio com fallback gracioso
│   ├── ui/
│   │   ├── renderer.lua     # Primitivas gráficas (caixas chanfradas Persona 5, scanlines CRT)
│   │   ├── button.lua       # Botões angulares chanfrados com efeitos de hover
│   │   └── toast.lua        # Notificações toast interativas no HUD
│   ├── game/
│   │   ├── state.lua        # Estado reativo da partida (saúde, frustração, métricas)
│   │   ├── cicd.lua         # Esteira CI/CD de 5 estágios e dilema de sexta-feira
│   │   ├── kanban.lua       # Quadro Kanban de crises e limites de WIP
│   │   ├── modules.lua      # Loja de módulos de automação (Auto-Rollback, Mock DB, etc.)
│   │   ├── incidents.lua    # Gerador de incidentes de produção e eventos P1
│   │   └── metrics.lua      # Cálculo de métricas ágeis (Lead Time, Throughput, Defeitos, Uptime)
│   └── screens/
│       ├── screen_manager.lua # Máquina de estados para transições de tela
│       ├── title_screen.lua   # Tela 1: Persona 5 Slanted Brand + Terminal SRE em tempo real
│       ├── game_screen.lua    # Tela 2: Dashboard Completo (HUD + CI/CD + Kanban + Barra SRE)
│       ├── manual_screen.lua  # Guia Educacional: Manual de Sobrevivência SRE
│       └── report_screen.lua  # Tela 3: Relatório da Sprint com avaliação de desempenho
└── tests/
    ├── mock_love.lua        # Mock do Love2D para execução headless via terminal
    ├── test_framework.lua   # Framework de assertions unitárias
    ├── test_gameplay.lua    # Bateria completa de 42 testes de regras e mecânicas
    └── run_all.lua          # Executor central de testes
```

---

## 🧪 Testes Automatizados

Para rodar a bateria de 42 testes unitários em milissegundos via CLI:
```bash
lua tests/run_all.lua
```

Para rodar o smoke test gráfico em ambiente headless:
```bash
xvfb-run -a love . --test
```

---

## 📚 Conceitos Pedagógicos Abordados
1. **Esteira CI/CD**: Linting, Testes Unitários, Docker Build, Homologação e Deploy.
2. **O Dilema de Sexta-feira**: Riscos de deploys apressados sem validação vs. uso de automação e canary.
3. **Limites de WIP (Work In Progress)**: Por que limitar tarefas no Kanban diminui o Lead Time e previne falhas.
4. **Resiliência SRE**: Rollbacks rápidos, escalonamento horizontal e purga de cache como resposta a incidentes.
5. **Métricas Ágeis**: Lead Time, Throughput, Taxa de Defeitos e Uptime monitorados em tempo real.
