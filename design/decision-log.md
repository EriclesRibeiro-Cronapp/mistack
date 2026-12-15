# Decision Log — Pacote de Skills "mistack"

> Registro vivo da entrevista de design. Cada decisão deve indicar o motivo, as alternativas descartadas e o impacto.

## Contexto

- Workspace: `mistack` (greenfield).
- Objetivo: skills pessoais `how`, `why`, `teach-me` e `investigate`, com futura skill `plan`.
- `investigate` orquestra as três primeiras e produz um Investigation Packet que alimenta `plan`.
- Restrição: evitar uso excessivo de tokens/ferramentas; cada skill deve ter orçamento e critérios de parada.

## Processo

- Entrevista com uma pergunta por vez, com recomendação e trade-offs.
- Ordem: Charter → Contrato do Packet → `how` → `why` → `teach-me` → `investigate` → Validação.
- Specs vivas em `design/`; `SKILL.md` só é gerado após aprovação da spec.
- Critério de conclusão por skill: teste de gatilho, contrato de entrada/saída, procedimento com parada, orçamento por modo, 3 cenários, falhas/fallback, dry-run medido, zero TBD.

## Decisões

| # | Data | Decisão | Motivo | Status |
|---|---|---|---|---|
| 1 | 2026-12-10 | Ponto de entrada: Charter → Contrato → `how` | Fecha decisões transversais, define o destino (Packet) e valida o contrato na skill mais concreta | Aceita |
| 2 | 2026-12-10 | Entrevista em uma pergunta por turno | Evita questionários longos e permite adaptação | Aceita |
| 3 | 2026-12-10 | Alvo: OpenCode com portabilidade futura | Usa o formato padrão `SKILL.md`, evita recursos exclusivos quando o custo é baixo e adia o teste em outros harnesses | Aceita |
| 4 | 2026-12-10 | Distribuição: global, fonte versionada em `mistack/skills/` | Uma fonte de verdade, versionável e disponível em todos os projetos | Aceita |
| 5 | 2026-12-10 | Idioma: instruções em inglês, saídas em PT-BR | Mantém portabilidade e padrão dos ecossistemas, preservando os relatórios no idioma de uso | Aceita |
| 6 | 2026-12-10 | IDs com prefixo `mistack-` | Evita colisões com pstack, outros packs e a futura `plan`; nomes de exibição permanecem curtos | Aceita |
| 7 | 2026-12-10 | Profundidade em três níveis, padrão `standard` | Equilibra custo e contexto; `deep` fica opt-in para mudanças de alto risco | Aceita |
| 8 | 2026-12-10 | Packet persistido em arquivo | Evita re-investigação e permite que a `plan` consuma o contexto depois | Aceita |
| 9 | 2026-12-10 | Packet em duas camadas: resumo executivo + apêndice técnico | Serve ao humano e à `plan` sem duplicar a investigação | Aceita |
| 10 | 2026-12-10 | Artefatos em `.mistack/investigations/`, locais e ignorados pelo git | Evita ruído no histórico e vazamento de contexto; a `plan` lê o arquivo local | Aceita |
| 11 | 2026-12-10 | Packet com 9 seções; "Decisões pendentes" obrigatória | Torna explícito o que a `plan` precisa resolver com o usuário; não-objetivos e verificação ficam opcionais | Aceita |
| 12 | 2026-12-10 | Confiança: `[F]`, `[I]`, `[H]`, `[?]`; conflitos em seção própria | Mantém a taxonomia enxuta e torna contradições visíveis para a `plan` | Aceita |
| 13 | 2026-12-10 | Evidência: âncoras + trecho curto só quando essencial | Verificável e econômico; evita duplicar código | Aceita |
| 14 | 2026-12-10 | Parada por prontidão para decisão, com orçamento como teto | Evita investigação infinita sem sacrificar contexto; lacunas são explicitadas | Aceita |
| 15 | 2026-12-10 | Teto por modo: quick ~120, standard ~300, deep ~500 linhas | Previsível e testável; limita o custo sem impedir casos complexos | Aceita |
| 16 | 2026-12-10 | Packet válido por commit; refresh incremental | Evita planejar sobre contexto velho sem pagar reinvestigação completa | Aceita |
| 17 | 2026-12-10 | Ledger de evidências apenas em contexto; Packet guarda a evidência final | Evita arquivos de rascunho e mantém o artefato durável enxuto | Aceita |

## Charter — concluído

Decisões transversais fechadas.

## Fase 1 — Contrato (decisões fechadas)

Spec consolidada em `design/packet-contract.md`. Os TBDs serão resolvidos na spec da `mistack-investigate`.

| 18 | 2026-12-10 | `mistack-how` aceita fluxo, feature ou ponto de código | Cobre pedidos reais e normaliza o alvo em entry points antes de traçar | Aceita |
| 19 | 2026-12-10 | `mistack-how` usa mapa estruturado em texto | Portável, econômico e rastreável; Mermaid e narrativa ficam como complementos opcionais | Aceita |
| 20 | 2026-12-10 | `mistack-how` rastreia com busca direcionada e leitura cirúrgica | Evita ler arquivos inteiros e mantém o custo proporcional ao fluxo | Aceita |
| 21 | 2026-12-10 | Testes como evidência padrão; execução só no deep | Confirma comportamento e edge cases sem o custo de rodar a suíte | Aceita |
| 22 | 2026-12-10 | `mistack-how` usa template fixo de saída | Estável para a `investigate` mesclar e para a `plan` consumir; campos obrigatórios com âncoras | Aceita |
| 23 | 2026-12-10 | `mistack-how` para na fronteira do repositório | Evita afogar o fluxo em framework/dependências; fronteiras viram dependências explícitas | Aceita |
| 24 | 2026-12-10 | `mistack-how` registra lacuna, hipótese e próximo passo; só escala se bloquear | Mantém a confiança do Packet e evita tanto adivinhação quanto interrupções desnecessárias | Aceita |
| 25 | 2026-12-10 | Orçamento conservador da `mistack-how`: 8/6/70, 20/15/180, 40/30/300 | Mantém o custo previsível e alinhado ao teto do Packet | Aceita |
| 26 | 2026-12-10 | `mistack-how` responde só o "como" e sinaliza intenção não coberta | Mantém a fronteira com a `why` e evita rationale especulativo | Aceita |
| 27 | 2026-12-10 | Descrição de gatilho operacional, com limites explícitos | Reduz sobreposição com `why`, `teach-me` e `investigate` | Aceita |
| 28 | 2026-12-10 | Spec da `mistack-how` aprovada | Template, orçamento, gatilhos e fallback validados; TBDs ficam para o dry-run | Aceita |
| 29 | 2026-12-10 | `mistack-why` foca em decisões e restrições, não linha a linha | Entrega o que muda a decisão de mudar; evita arqueologia cara e inconclusiva | Aceita |
| 30 | 2026-12-10 | `mistack-why` usa hierarquia local → externa | Prioriza fontes baratas e disponíveis; escala para contexto humano só quando decisivo | Aceita |
| 31 | 2026-12-10 | Comentários são pistas a validar, nunca fatos | Evita rationale baseado em resíduos de implementações antigas; contradições viram conflito explícito | Aceita |
| 32 | 2026-12-10 | Profundidade histórica proporcional ao risco | Evita escavação completa por padrão; aprofunda só quando a decisão continua obscura ou é de alto impacto | Aceita |
| 33 | 2026-12-10 | Saída da `mistack-why` em dossiê por decisão | Estrutura contexto, restrições, alternativas e consequências de forma mesclável no Packet | Aceita |
| 34 | 2026-12-10 | Conflitos expostos e pesados por tipo de alegação | Evita apagar restrições históricas e mantém a incerteza visível para a `plan` | Aceita |
| 35 | 2026-12-10 | Orçamento conservador da `mistack-why`: 5/3/6/0/60, 15/8/15/2/150, 40/20/30/5/300 | Mantém a arqueologia limitada e previsível | Aceita |
| 36 | 2026-12-10 | `mistack-why` cobre só rationale de design, não causa de bug | Mantém a fronteira com `investigate`/debug e evita escopo difuso | Aceita |
| 37 | 2026-12-10 | `mistack-why` consome a `how` quando disponível; rastreamento leve se sozinha | Evita duplicar o mapa e mantém a skill utilizável em pedidos isolados | Aceita |
| 38 | 2026-12-10 | Spec da `mistack-why` aprovada | Dossiê, fontes, orçamento, conflitos e testes validados; TBDs ficam para o dry-run | Aceita |
| 39 | 2026-12-10 | `mistack-teach-me` assume dev que sabe a linguagem, novo no código | Calibração prática sem perguntas desnecessárias; adapta se o pedido indicar outro nível | Aceita |
| 40 | 2026-12-10 | `mistack-teach-me` consome Packet/how+why; código só para lacunas | Evita reinvestigação e mantém a explicação consistente com o contexto | Aceita |
| 41 | 2026-12-10 | `mistack-teach-me` usa camadas: resumo, modelo mental, walkthrough e checagem | Progressão clara e verificável, ajustável por modo | Aceita |
| 42 | 2026-12-10 | `mistack-teach-me` simplifica com omissões e limites da analogia declarados | Evita modelos mentais errados e mantém o vínculo com o detalhe preciso | Aceita |
| 43 | 2026-12-10 | `mistack-teach-me` entrega explicação one-shot com checagem opcional | Atende o pedido de explicação sem transformar em curso ou interrogatório | Aceita |
| 44 | 2026-12-10 | Orçamento conservador da `mistack-teach-me`: 0/2/60, 3/4/120, 8/8/200 | Reusa o Packet e limita novas leituras | Aceita |
| 45 | 2026-12-10 | Spec da `mistack-teach-me` aprovada | Camadas, fidelidade, orçamento, gatilhos e testes validados; TBDs ficam para o dry-run | Aceita |
| 46 | 2026-12-10 | `mistack-investigate` sempre executa how → why → teach-me; teach-me gera o resumo | Usa as três skills como pedido, com custo extra baixo porque teach-me reusa o Packet | Superada por #66 |
| 47 | 2026-12-10 | Custo global = soma dos tetos das sub-skills, com realocação | Evita explosão de custo sem cortar etapas importantes | Aceita |
| 48 | 2026-12-10 | `mistack-investigate` expõe conflitos, pesa e só escala se bloquear | Mantém a incerteza visível sem interromper por questões não bloqueantes | Aceita |
| 49 | 2026-12-10 | Escalação em uma pergunta consolidada, só quando bloquear | Minimiza atrito e preserva lacunas não bloqueantes como decisões pendentes | Aceita |
| 50 | 2026-12-10 | Refresh incremental por âncoras afetadas | Atualiza só o que mudou e preserva o contexto anterior | Aceita |
| 51 | 2026-12-10 | Entrega final: Packet em arquivo + resumo no chat + veredito | Garante handoff para a `plan` e leitura rápida para o usuário | Aceita |
| 52 | 2026-12-10 | Spec da `mistack-investigate` aprovada | Pipeline, orçamento, veredito, refresh e testes validados; TBDs ficam para o dry-run | Aceita |
| 53 | 2026-12-10 | Skills geradas em `skills/` | Implementação fiel das specs aprovadas; templates em PT-BR e instruções em inglês | Aceita |
| 54 | 2026-12-10 | Config local de validação em `opencode.json` | Permite que o OpenCode descubra `skills/` neste workspace antes da instalação global | Aceita |
| 55 | 2026-12-10 | Dry-run real concluído em `edu-lyc-lyceum` | Packet de 209 linhas, veredito `ready-with-decisions`, `.mistack` ignorado e working tree preservado | Aceita |
| 56 | 2026-12-10 | Trigger test 31/32; prompt #5 ambíguo entre `how` e `teach-me` | Ajustar o caso de teste ou documentar a fronteira das descrições | Pendente |
| 57 | 2026-12-10 | Lacunas de validação: fontes externas, relatório do scanner, branch guard, unidades de orçamento, status vs. veredito e passagem de contexto | Aplicar ajustes antes da instalação global | Parcial |
| 58 | 2026-12-10 | P0+P1 aplicados nas skills | Orçamento de fontes externas, scanner-first, branch guard, unidades, `status`/`readiness` e passagem de contexto | Aceita |
| 59 | 2026-12-10 | P2 adiado | Ajuste do caso #5 e teste do `teach-me` em `summary` ficam para a próxima validação | Pendente |
| 60 | 2026-12-10 | Revalidação da `mistack-investigate` 9/9 | O novo escopo de vulnerabilidade de dependência e as fronteiras com `how`/`why`/`teach-me` foram reconhecidos | Aceita |
| 61 | 2026-12-10 | Instalação global via referência a `mistack/skills` | Uma fonte de verdade, sem cópia; disponível em todos os projetos | Aceita |
| 62 | 2026-12-11 | Análise de impacto concluída | Custo fixo ~4,7k tokens, Packet ~2,6k–3,6k, ~50 chamadas; veredito: parcialmente aderente ao objetivo de tokens | Aceita |
| 63 | 2026-12-11 | Otimizações de eficiência propostas | Caps de saída, modo `quick`, playbook em `references/` e benchmark A/B | Parcial |
| 64 | 2026-12-11 | Otimizações de eficiência aplicadas | Caps de saída, `quick` sem `teach-me` e playbook em `references/` | Aceita |
| 65 | 2026-12-11 | Benchmark A/B de tokens pendente | Medir tokens/tempo/precisão com e sem skills | Pendente |
| 66 | 2026-12-11 | Quick revisa #46: teach-me obrigatória só em standard/deep | Alinha o fluxo enxuto; quick usa resumo direto com os mesmos campos | Aceita |
| 67 | 2026-12-11 | Auditoria de consistência concluída | Seção 7, quick, comentários, formato e orçamento alinhados | Aceita |
| 68 | 2026-12-11 | Comentários tratados como pista em todas as skills | Nunca `[F]` sozinho; validar com código/testes/histórico; documentação também não é absoluta | Aceita |
| 69 | 2026-12-11 | Quality gate no `investigate` | 9 seções, tags, comentários, conflitos, readiness e evidências | Aceita |
| 70 | 2026-12-11 | Caso ambíguo #5 resolvido no teste; teste do `teach-me` summary pendente | Caso virou trace com âncoras; fronteira documentada | Parcial |
| 71 | 2026-12-11 | Manter quality-first e medir A/B | Custo fixo aceito; foco em caps variáveis, reuso e benchmark | Aceita |
| 72 | 2026-12-11 | A/B estreito concluído | Skill 492 s/14 buscas/1 fonte/114 linhas; manual 447 s/21 buscas/2 fontes/116 linhas; ambos 7/7 | Aceita |
| 73 | 2026-12-11 | Regra de uso: standalone para perguntas estreitas; `investigate` para plano | O A/B não mostrou ganho cru de tokens/tempo na pergunta estreita | Aceita |
| 74 | 2026-12-11 | A/B de handoff concluído | Packet plan 82 s/1 arquivo/0 buscas/1.20 vs. manual 649 s/12 arquivos/22 buscas/1.18 | Aceita |
| 75 | 2026-12-11 | Reuso do Packet validado como principal ganho | ~8x mais rápido e mais preciso no plano; standalone para perguntas estreitas | Aceita |
| 76 | 2026-12-11 | Skill `mistack-plan` criada e validada | Trigger 11/11; dry-run 214 linhas, gate original 8/8, change risk medium, status ready | Aceita |
| 77 | 2026-12-11 | Plano do batik-bridge status ready; aprovação pendente | Não implementa; aguarda aprovação explícita | Aceita |
| 78 | 2026-12-11 | Plano do batik-bridge aprovado | Status `approved`; implementação é outro passo | Aceita |
| 79 | 2026-12-11 | Encerrar por agora; implementação adiada | Pacote e plano aprovado ficam prontos para execução futura | Aceita |
| 80 | 2026-12-11 | Comentários no `teach-me` standalone são pistas, nunca fatos | Regra vale mesmo sem Packet; corroborar ou usar `[H]`/`[I]` | Aceita |
| 81 | 2026-12-11 | Packet registra `target_branch`; freshness compara com a ref-alvo | Evita stale por checkout não relacionado; `snapshot` fica em `commit`, nunca em `status` | Aceita |
| 82 | 2026-12-11 | Separar `finding_severity` de `change_risk` | Severidade OWASP/CVSS não determina o risco de implementar | Aceita |
| 83 | 2026-12-11 | `teach-me summary` mapeia diretamente os campos executivos | Problema, achado, risco, decisões e prontidão, preservando tags/âncoras | Aceita |
| 84 | 2026-12-11 | Legenda de flags incluída nos relatórios | `[F]`, `[I]`, `[H]`, `[?]` explicadas sem depender de outro arquivo | Aceita |
| 85 | 2026-12-11 | `mistack-implement` criada e preflight testado | Trigger 11/11; sem plano aprovado, bloqueia sem editar; nenhum commit/staging/push | Aceita |
| 86 | 2026-12-11 | Execução prefere stash + switch same-path com confirmação | Mantém scripts do workspace no caminho canônico; original fica no stash, execução fica no branch-alvo | Aceita |
| 87 | 2026-12-11 | Fonte única `skills/` para OpenCode, Claude Code e Cursor | `.claude/skills` e `.cursor/rules` são ponteiros; nenhum conteúdo duplicado | Aceita |
| 88 | 2026-12-11 | `mistack-investigate` funciona sem skill tool | Loader nativo quando resolve; senão, lê `../mistack-<id>/SKILL.md` | Aceita |
| 89 | 2026-12-11 | Instalador `integrations/install.ps1` para adaptadores | `-SyncPointers`, `-Target claude/cursor/all`, `-DryRun`, `-Force`; junctions/symlinks no Claude e regras com caminho absoluto no Cursor | Aceita |
| 90 | 2026-12-14 | `name` das skills normalizado para o ID lowercase-hyphenated | `mistack-how`, `mistack-implement`, `mistack-investigate`, `mistack-plan`, `mistack-teach-me`, `mistack-why`; H1 mantém o nome de exibição; adaptadores sincronizados | Aceita |
| 91 | 2026-12-14 | Packet fresco no `investigate` retorna sem regravar | Passo 2 vai ao passo 12; passo 11 grava só Packet novo ou atualizado; spec alinhada | Aceita |
| 92 | 2026-12-14 | Gate `change_risk` do `plan` após a classificação | Packet `quick` + risco `high` para antes da aprovação e recomenda refresh | Aceita |
| 93 | 2026-12-14 | Auditoria multi-ferramenta registrada e docs históricos alinhados | `design/multitool-audit.md`; correções P1/P2; backlog explícito | Aceita |
| 94 | 2026-12-14 | README raiz adicionado | Instalação por ferramenta, catálogo, fluxo, estrutura, convenções e manutenção; texto conciso e sem linguagem promocional | Aceita |
| 95 | 2026-12-15 | Instalador POSIX para WSL/Linux/macOS | `integrations/install.sh` com `claude`, `cursor`, `all`, `sync`, `--project`, `--claude-dir`, `--dry-run` e `--force`; paridade com `install.ps1` | Aceita |
| 96 | 2026-12-15 | Descrições das skills encurtadas com modos no início | `quick`/`standard`/`deep` visíveis no início da `description`; total de 2.238 para 1.537 caracteres; adaptadores e specs sincronizados | Aceita |
| 97 | 2026-12-15 | Orçamento `quick` da `why` na tabela da `investigate` corrigido | `5/6` era commits/buscas; o correto é `3/6` arquivos/buscas, alinhado à `mistack-why` | Aceita |

## Fase 2 — `how` (concluída)

Spec aprovada em `design/how-spec.md`. `SKILL.md` gerado.

## Fase 3 — `why` (concluída)

Spec aprovada em `design/why-spec.md`. `SKILL.md` gerado.

## Fase 4 — `teach-me` (concluída)

Spec aprovada em `design/teach-me-spec.md`. `SKILL.md` gerado.

## Fase 5 — `investigate` (concluída)

Spec aprovada em `design/investigate-spec.md`. `SKILL.md` e template do Packet gerados.

## Fase 6 — Validação (P0/P1 e instalação global concluídos; dry-run adicional pendente)

- Dry-run concluído; relatório em `design/validation-report.md`.
- P0/P1 aplicados nos `SKILL.md` e nas specs.
- Instalação global configurada em `~/.config/opencode/opencode.json`.
- Caso de gatilho #5 corrigido; contrato `teach-me summary` agora explícito. Pendente: dry-run de `summary` e teste de freshness em Packet real.

## Fase 7 — Eficiência de tokens (otimizações aplicadas; benchmark concluído)

- Análise em `design/impact-analysis.md`.
- Aplicado: caps de saída, modo `quick`, playbook em `references/`.
- Estimativa atual por caracteres/4: investigate standard ~6.348; quick ~5.237; handoff standard+plan ~8.470; descrições always-on ~444.
- Benchmark A/B concluído; ver `design/benchmark-report.md`.

## Fase 8 — Consistência (concluída)

- Auditoria em `design/consistency-audit.md`.
- Comentários como pista, seção 7, quick, formato e orçamento alinhados.
- Quality gate aplicado; caso #5 resolvido no teste.
- Pendente: dry-run do `teach-me` em `summary` e branch freshness.

## Fase 9 — Benchmark A/B (concluída)

- Tarefa estreita: skill quick e manual empataram em 7/7; skill ganhou em disciplina/padronização, não em tokens/tempo crus.
- Handoff: Packet plan 82 s/1 arquivo/0 buscas/1.20 vs. manual 649 s/12 arquivos/22 buscas/1.18.
- Conclusão: o reuso do Packet é o principal ganho de tokens/tempo/precisão.
- Pendente: dry-run do `teach-me` em `summary` e fluxo end-to-end novo.

## Fase 10 — Skill `plan` (criada e validada; plano aprovado)

- Spec em `design/plan-spec.md`; `SKILL.md` e template gerados.
- Validação: trigger 11/11; dry-run 235 s/214 linhas/gate original 8/8/change risk medium.
- Plano do batik-bridge aprovado em 2026-12-11; status `approved`.
- Implementação adiada por decisão do usuário; o plano fica pronto para execução futura.

## Fase 11 — Ajustes de consistência pós-simulação (aplicados; dry-run pendente)

- Comentários validados também no `teach-me` standalone.
- Packet freshness usa `target_branch`; `snapshot` pertence a `commit`.
- Severidade do achado separada do risco de mudança.
- Resumo da `teach-me` mapeado aos campos do Packet.
- Legenda `[F]/[I]/[H]/[?]` adicionada aos relatórios.
- Pendente: dry-run de `summary`, Packet antigo sem `target_branch` e `plan` com novo quality gate.

## Fase 12 — Skill `mistack-implement` (spec aprovada; dry-run preflight concluído)

- Spec em `design/implement-spec.md`; `SKILL.md` e template de relatório gerados.
- Trigger desk-check 11/11.
- Preflight real sem plano aprovado: bloqueou conforme esperado; nenhuma edição/commit/staging/push.
- Política atual: stash + switch same-path após confirmação por execução; stash permanece preservado, sem commit.
- Pendência: execução completa com plano aprovado de teste; a política requer stash/switch autorizado.

## Fase 13 — Adaptadores multi-ferramenta (implementados; validação local)

- Fonte única mantida em `skills/`; OpenCode continua via `opencode.json` e config global.
- `.claude/skills/<id>/SKILL.md`: ponteiros relativos para o canônico, com `name`/`description` sincronizados.
- `.cursor/rules/<id>.mdc`: ponteiros relativos, `alwaysApply: false`, descrição sincronizada.
- `integrations/install.ps1`: `-SyncPointers` regenera os ponteiros do repo; `-Target claude` cria junctions/symlinks em `~/.claude/skills`; `-Target cursor -ProjectPath` gera regras em outro projeto; `-DryRun` e `-Force`.
- `mistack-investigate`: loader nativo quando disponível; se não resolver ou devolver ponteiro, lê os `SKILL.md` relativos.
- Validação local: 6+6 ponteiros com YAML válido, descrições iguais ao canônico, links relativos resolvidos, UTF-8 sem BOM; instalação Claude testada em diretório temporário com idempotência; regra Cursor gerada em projeto temporário; OpenCode continua carregando o canônico.
- Pendente: teste real no Claude Code/Cursor com os gatilhos (CLIs não disponíveis neste ambiente).

## Fase 14 — Correções da auditoria multi-ferramenta (2026-12-14)

- `name` canônico igual ao ID lowercase-hyphenated; H1 mantém o nome de exibição.
- Ponteiros Claude regenerados; regras Cursor ressincronizadas; OpenCode confirmou os novos nomes.
- `investigate`: Packet fresco retorna sem regravar; fallback relativo mantido; spec alinhada.
- `plan`: gate de `change_risk` movido para depois da classificação; spec alinhada.
- Specs de `how`, `why`, `teach-me`, `investigate`, `plan` e `implement` sincronizadas; `packet-contract` sem TBD aberto; auditoria de 2026-12-11 marcada como histórica.
- Relatório em `design/multitool-audit.md`.
- Pendente: teste real de gatilhos no Claude Code/Cursor, execução completa da `implement`, dry-run do `teach-me summary` e symlinks Unix.

## Fase 15 — README raiz (2026-12-14)

- `README.md` criado com instalação por ferramenta, catálogo de skills, fluxo, estrutura, convenções e manutenção.
- Backlog da auditoria atualizado: README raiz removido das pendências; Codex/Gemini, testes reais e symlinks Unix permanecem.

## Fase 16 — Instalador POSIX (2026-12-15)

- `integrations/install.sh` adicionado com os subcomandos `claude`, `cursor`, `all` e `sync`; opções `--project`, `--claude-dir`, `--dry-run` e `--force`.
- Validação em WSL: symlinks Claude idempotentes, regras Cursor em diretório temporário, guarda contra destino na raiz do repositório e paridade de `sync` com `install.ps1`.
- `README.md` e `integrations/README.md` atualizados com comandos Windows e WSL/Linux/macOS; clone fixo recomendado com `git pull`.
- Pendente: instalador em macOS e teste real de gatilhos no Claude Code/Cursor.

## Fase 17 — Descrições concisas com modos visíveis (2026-12-15)

- Descrições das seis skills reescritas para iniciar por finalidade + modos (`quick`, `standard`, `deep`) e manter limites curtos.
- Tamanho total das descrições: 2.238 → 1.537 caracteres; faixa por skill: 224–289 caracteres.
- `.claude/skills`, `.cursor/rules`, specs e README sincronizados.
- Validação: YAML, `name` = diretório, descrições em linha única, paridade de `sync` e testes do `install.sh`.
