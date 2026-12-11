# Análise de Impacto — Pacote mistack

Data: 2026-12-11
Objetivo: avaliar a estrutura das skills e o impacto em consumo de tokens, tempo e precisão da raiz, comparando com uma investigação manual.

## Sumário executivo

- **Custo fixo atual (estimativa chars/4):** `investigate standard` ~6.348 tokens; `investigate quick` ~5.237; `plan` com template ~2.122 adicionais; handoff standard+plan ~8.470. As cinco descrições always-on somam ~444 tokens.
- **Saída do dry-run:** Packet de **210 linhas**, **14.418 caracteres**, **1.980 palavras**, estimado em **2,6k–3,6k tokens**.
- **Custo variável:** dominado pelas saídas de ferramentas, não pelas instruções. O dry-run usou cerca de **50 chamadas de ferramenta**.
- **Precisão:** alta. O dry-run encontrou dependência, versão, cadeia, intenção original, CVEs e gate de aceite; a única incerteza relevante (uso real do Batik no boleto) ficou explícita.
- **Veredito:** o pacote atende bem ao objetivo em trabalhos multi-etapa (`investigate` → `plan` → implementação), principalmente pela reutilização do Packet. Em uma investigação isolada, o custo fixo pode não se pagar. O maior risco de consumo não está no texto das skills, mas em **saídas de ferramentas sem teto**.
- **Maior alavanca de tokens:** reutilização do Packet + caps de saída por ferramenta + caminho `quick` mais enxuto.

## Método e limites

Medido:

- Tamanho dos `SKILL.md`, template do Packet e Packet do dry-run (linhas, caracteres, palavras).
- Quantidade aproximada de chamadas de ferramenta no dry-run.
- Resultado dos testes de gatilho (31/32 e 9/9).

Estimado:

- Tokens por `caracteres / 4`; para o Packet em PT-BR, a faixa considera a variação de tokenização.
- Comparação com investigação manual por cenário, não por A/B controlado.

Não medido:

- Tokens exatos da sessão (a CLI/API do OpenCode não estava disponível no PATH).
- Tempo de parede com timestamps.
- Custo de uma investigação manual equivalente em um benchmark controlado.

Conclusão metodológica: os números abaixo são suficientes para decisão de arquitetura, mas não substituem um A/B com contagem de tokens da sessão.

## Custo fixo antes das otimizações (2026-12-10)

| Item | Linhas | Caracteres | Palavras | Tokens estimados |
|---|---:|---:|---:|---:|
| Descrições always-on (4 skills) | — | 1.374 | ~200 | ~344 |
| `mistack-how/SKILL.md` | 87 | 3.956 | 640 | ~989 |
| `mistack-why/SKILL.md` | 80 | 3.734 | 584 | ~934 |
| `mistack-teach-me/SKILL.md` | 85 | 3.379 | 557 | ~845 |
| `mistack-investigate/SKILL.md` | 103 | 6.396 | 999 | ~1.599 |
| `references/packet-template.md` | 75 | 1.202 | 171 | ~301 |
| **Total on-demand (investigate completo)** | — | — | — | **~4.668** |

Leitura:

- As descrições always-on são baratas (~344 tokens) e sustentam a descoberta das skills.
- O custo on-demand é pago uma vez por investigação; fica em contexto e pode ser cacheado.
- O custo fixo é ~1,3x o tamanho do Packet do dry-run. Para uma investigação média, é aceitável; para uma pergunta trivial, é caro.
- Skills standalone são bem mais baratas: `how` ~989, `why` ~934, `teach-me` ~845 tokens.

## Custo variável do dry-run

| Item | Medida |
|---|---|
| Packet final | 210 linhas, 14.418 caracteres, 1.980 palavras, ~2,6k–3,6k tokens |
| Chamadas de ferramenta | ~50 |
| Fontes externas | 4 (NVD, OSV, Maven Central, POMs do Apache) |
| Orçamento standard | 31 arquivos/34 buscas, 5 fontes externas, ~300 linhas |
| Uso de linhas | 70% do teto |

O custo variável foi dominado por saídas de ferramentas:

- **POMs completos do Batik 1.20 e 1.17:** ~10k caracteres (~2,5k tokens) para confirmar um único fato (`java.version=1.8`). Um `grep` direcionado custaria dezenas de tokens.
- **NVD/OSV:** necessários para mapear CVEs e versões corrigidas, mas o relatório do scanner deve ser a fonte primária.
- **Árvore Maven:** ~6k caracteres, porém essencial para provar o conflito/ausência de `batik-all` e as versões transitivas.
- **Desvio para o código 12.x:** o `batik-all:1.13` via Stimulsoft não existe no 10.0.x; o branch guard agora evita esse desvio. Estimativa de economia: ~3k–5k tokens e 4–5 chamadas.

Conclusão: o orçamento atual conta arquivos e buscas, mas não o **tamanho da saída** de cada ferramenta. Um único `read`/`fetch` grande pode custar mais que todo o custo fixo das skills.

## Tokens: skills vs. investigação manual (estimativa)

| Dimensão | Manual | Skills | Impacto estimado |
|---|---|---|---|
| Setup | Nenhum custo de instrução | ~4,7k tokens on-demand + ~0,3k always-on | Skills pagam +4,7k |
| Exploração | Sem teto; depende do investigador | 31 arquivos/34 buscas/5 fontes no standard | Evita explosão, mas não garante menos chamadas em caso bem escopado |
| Saída | Relatório de 5–15 páginas, variável | Packet de 210 linhas / ~3k tokens | ~40–60% menor |
| Reuso | Contexto morre no chat | Packet persistido; `plan` lê o arquivo | Economia potencial de 30k–60k tokens por re-investigação |
| Retrabalho | Pode explorar branch errada, comentário velho ou risco inexistente | Branch guard, comentário como pista, conflitos explícitos | Evita desvios de ~3k–8k tokens |
| Rede | Pode buscar CVEs sem critério | Scanner-first + 5 fontes externas | Reduz busca aberta |

Cenários:

- **Investigação isolada e bem escopada:** o custo fixo de ~4,7k pode deixar o saldo neutro ou negativo. Para perguntas simples, usar `how`/`why`/`teach-me` standalone.
- **Investigação → plano → implementação:** o Packet evita uma segunda investigação. É aqui que o pacote ganha de forma clara.
- **Caso com branch errada, comentário obsoleto ou risco inexistente:** os guardrails evitam desvios que, no manual, custam tokens e tempo.

## Tempo

Não medido com timestamps. Estimativa qualitativa:

- Carregar as skills e o template adiciona ~1–2 minutos.
- O procedimento estruturado reduz idas e voltas, mas adiciona escrita do Packet.
- Os maiores ladrões de tempo no dry-run foram a pesquisa externa e a leitura de POMs completos; caps de saída e scanner-first reduzem.
- O maior ganho de tempo está no reuso: a `plan` não reexplora o código.
- Para um caso de segurança complexo, uma investigação manual costuma levar 1–3h; a guiada deve ficar abaixo disso, mas o número exato precisa de benchmark.

## Precisão da raiz

O dry-run encontrou:

- Dependência direta e versão: `batik-bridge:1.11` em `lyceum-relatorios/pom.xml:114-128`.
- Cadeia: `lyceum-impl` → `lyceum-relatorios`; `lyceum-impl` exclui apenas `xml-apis`.
- Intenção original: correção temporária de boleto (SAC 218118, faesa, 2021).
- Árvore real do 10.0.x: somente Batik 1.11; sem `batik-all`.
- CVEs e versão corrigida: 1.20 cobre as HIGH de 2026; 1.17 cobre apenas 2022.
- Gate de aceite: OWASP no pipeline; revisão de segurança no PR.
- Incerteza correta: uso runtime do Batik no boleto não provado; marcado como `[?]`/`[H]`, com recomendação de teste.

Pontos fortes de precisão:

- Separação `how`/`why` evita confundir comportamento com intenção.
- Tags `[F]/[I]/[H]/[?]` impedem conclusões sem âncora.
- Conflitos NVD/OSV e o falso positivo CRITICAL (CVE-2018-8013) ficaram explícitos.
- O veredito `ready-with-decisions` não superestima o contexto.

Riscos de precisão:

- O relatório do scanner não estava disponível; a lista CRITICAL/HIGH exata depende dele.
- O prompt ambíguo “Explique o fluxo…” pode carregar `teach-me` em vez de `how`.
- O uso real do Batik no boleto continua sendo a principal hipótese a validar.

## Aderência ao objetivo

Objetivo: diminuir tokens/franquias e chegar ao ponto requisitado.

Veredito: **parcialmente aderente**.

- **Sim** para precisão, rastreabilidade e reuso em trabalhos multi-etapa.
- **Não garantido** para redução de tokens em uma investigação isolada, por causa do custo fixo e das saídas de ferramentas sem teto.
- O caminho mais eficiente é: usar standalone para perguntas simples; `investigate` para trabalho que vai virar plano; persistir e reutilizar o Packet.
- O maior ganho de tokens não está em encurtar os `SKILL.md`, mas em **controlar a saída das ferramentas** e **evitar re-investigação**.

## Otimizações recomendadas

### P0 — impacto direto em tokens

1. **Cap de saída por ferramenta:** máximo de ~200 linhas ou ~8k caracteres por leitura/fetch; usar `grep`, `sed`, `--stat` e intervalos. Contar o tamanho da saída no orçamento, não só o número de arquivos.
2. **Scanner-first e branch guard** já aplicados; manter.
3. **Registrar o custo real:** no resumo final, informar arquivos, buscas, fontes externas, linhas do Packet e, quando possível, tokens da sessão.

### P1 — estrutura mais enxuta

4. **Modo `quick` da `investigate`:** carregar `how` + `why` e gerar um resumo compacto sem carregar `teach-me`; manter as três skills no `standard`/`deep`. Economia medida: ~913 tokens vs. o `standard` atual, mas o `standard` atual está ~1.071 tokens acima do original por causa das regras de qualidade/comentários.
5. **Mover o playbook de vulnerabilidade para `references/`:** é condicional (~145 tokens). Ganho pequeno, mas alinhado à divulgação progressiva.
6. **Tabela de orçamento com coluna de saída:** além de arquivos/buscas/fontes, limitar linhas/caracteres por ferramenta.

### P2 — medir e ajustar

7. **Benchmark A/B:** 3 tarefas (fluxo simples, vulnerabilidade de dependência, legado sem histórico), com e sem skills; medir tokens, tempo, chamadas, tamanho da saída, precisão da raiz e prontidão.
8. **Fechar o P2 de gatilhos:** caso #5 e teste do `teach-me` em `summary`.

## Protocolo de medição futura

- Tarefas: (a) fluxo simples; (b) vulnerabilidade de dependência; (c) legado sem histórico.
- A: skills; B: prompt manual equivalente.
- Métricas: tokens de entrada/saída, tempo de parede, chamadas de ferramenta, arquivos/buscas, linhas do relatório, precisão da raiz (revisão cega) e veredito de prontidão.
- Fonte de tokens: estatísticas da sessão/API do OpenCode; se indisponível, tokenizar o transcript com um tokenizer consistente.
- Critério de sucesso: redução líquida ≥20% no fluxo `investigate` → `plan`, sem perda de precisão; tempo neutro ou menor.

## Otimizações aplicadas em 2026-12-11

- Caps de saída (~200 linhas ou ~8k caracteres) em `how`, `why`, `teach-me` e `investigate`.
- Modo `quick` da `investigate`: carrega apenas `how` + `why`, sem `teach-me`, com resumo executivo compacto.
- Playbook de vulnerabilidade movido para `references/dependency-vulnerability.md`, carregado só para dependências.
- Orçamento da `investigate` atualizado: `quick` sem `teach-me` e cap de saída explícito.
- Pendente: benchmark A/B e P2 de gatilhos.

### Custo fixo estimado após os ajustes de consistência (2026-12-11)

| Item | Tokens estimados |
|---|---:|
| `mistack-how/SKILL.md` | ~1.185 |
| `mistack-why/SKILL.md` | ~1.174 |
| `mistack-teach-me/SKILL.md` | ~1.111 |
| `mistack-investigate/SKILL.md` | ~2.431 |
| `packet-template.md` | ~447 |
| `mistack-plan/SKILL.md` | ~1.763 |
| `plan-template.md` | ~359 |
| **Investigate standard (investigate + how + why + teach-me + Packet template)** | **~6.348** |
| **Investigate quick (investigate + how + why + Packet template)** | **~5.237** |
| **Plan + plan template** | **~2.122** |
| **Handoff standard + plan** | **~8.470** |
| `dependency-vulnerability.md` (só segurança) | ~212 |
| Descrições always-on (5 skills) | ~444 |

Leitura: `quick` economiza ~1.111 tokens vs. `standard` porque não carrega `teach-me`. O handoff standard+plan tem ~8.470 tokens estimados de instruções/templates, antes do Packet e das saídas variáveis. A proporção é aproximação de caracteres, não tokenização exata. Para perguntas estreitas, as skills standalone continuam sendo mais baratas.



## Benchmark A/B estreito (2026-12-11)

Tarefa: por que o `batik-bridge` foi adicionado e se é usado no boleto.

| Métrica | Skill quick | Manual |
|---|---:|---:|
| Tempo | 492 s | 447 s |
| Buscas | 14 (limite) | 21 (acima) |
| Fontes externas | 1 (+ jar) | 2 (+1 discovery) |
| Saída | 114 linhas / 10.023 chars | 116 linhas / 11.234 chars |
| Checklist | 7/7 | 7/7 |

Leitura: nesta pergunta estreita, a skill não provou economia líquida de tokens; o custo fixo de ~4,8k pode superar a economia de buscas. O manual foi ~10% mais rápido, mas estourou o orçamento de buscas. A skill ganhou em padronização, tags e disciplina de orçamento. O ganho de tokens deve aparecer no fluxo `investigate` → `plan`, não na investigação isolada. Detalhes em `design/benchmark-report.md`.

## A/B de handoff (2026-12-11)

Tarefa: plano de correção do `batik-bridge` no 10.0.x.

| Métrica | Packet plan | Manual plan |
|---|---:|---:|
| Tempo | 82 s | 649 s |
| Arquivos | 1 | 12 |
| Buscas | 0 | 22 |
| Saída | 175 linhas / 12.115 chars | 134 linhas / 12.815 chars |
| Versão-alvo | 1.20 (correta) | 1.18 (não cobre 2026) |

O handoff foi ~8x mais rápido e muito mais barato em ferramentas. O plano com Packet acertou a versão (1.20); o manual escolheu 1.18 e assumiu Java 17 para 1.20, o que é falso. O custo da investigação standard já estava pago; o ganho é o reuso. Para um plano único, o total pode empatar; para o fluxo plan + implementação + revisão, o Packet ganha.

## Plan skill dry-run (2026-12-11)

| Métrica | Plan skill | Manual plan | Minimal Packet prompt |
|---|---:|---:|---:|
| Tempo | 235 s | 649 s | 82 s |
| Arquivos | 6 | 12 | 1 |
| Buscas | 2 | 22 | 0 |
| Saída | 214 linhas | 134 linhas | 175 linhas |
| Versão-alvo | 1.20 | 1.18 | 1.20 |
| Quality gate | 8/8 | n/a | n/a |

O skill real adiciona ~153 s e 5 arquivos vs. o prompt mínimo com Packet, mas continua ~2,8x mais rápido que o manual e com verificação/qualidade explícitas. O plano de 214 linhas respeita o teto de 300 do modo standard; o risco foi classificado como `medium` e o status ficou `ready`, sem implementação.

## Conclusão

A estrutura está correta para o problema que motivou o pacote: contexto completo, riscos explícitos e handoff para a `plan`. O dry-run provou que ela encontra a raiz e evita riscos falsos. Para o objetivo de tokens, o desenho atual ainda depende demais de disciplina manual no uso das ferramentas; os caps de saída e o modo `quick` são as próximas alavancas. O pacote não é um redutor mágico de tokens em uma pergunta isolada — é um **cache de contexto e um contrato de precisão** para o processo inteiro.
