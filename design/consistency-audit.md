# Auditoria de Consistência — Pacote mistack

Data: 2026-12-11
Objetivo: fluxo enxuto, relatório de qualidade e comentários tratados como pista, nunca como documentação.

> Documento histórico da auditoria de 2026-12-11, anterior à inclusão da `mistack-implement` e dos adaptadores multi-ferramenta. O estado atual está em `design/multitool-audit.md`.

## Veredito

- Foram encontradas 3 inconsistências críticas, 5 médias e 8 menores.
- As inconsistências prioritárias foram corrigidas; novos ajustes de branch, severidade/risco e legenda foram aplicados em 2026-12-11.
- O fluxo canônico fica: `investigate standard` = qualidade; `investigate quick` = enxuto; `how`/`why`/`teach-me` standalone = perguntas estreitas.
- Pendente: novo dry-run para verificar `teach-me summary` e branch freshness; benchmark A/B continua separado.

## Achados e correções

| # | Sev. | Onde | Achado | Correção | Status |
|---|---|---|---|---|---|
| 1 | P0 | `investigate/SKILL.md` + decision #46 | Dizia “orquestra how, why e teach-me” e “sempre teach-me”, mas o `quick` pula `teach-me` | Intro condicional; #46 superada por #66 | Aplicado |
| 2 | P0 | `investigate/SKILL.md` passo 8 | Síntese preenchia 1-6, 8 e 9, omitindo a seção 7 (Evidências) | Passou a preencher 1-9, incluindo a seção 7 | Aplicado |
| 3 | P0 | `how`, `investigate`, `teach-me`, contrato e template | Regra “comentário é pista” existia só na `why` | Regra propagada para todas as skills e para o Packet | Aplicado |
| 4 | P1 | `investigate/SKILL.md` | `quick` dizia “resumo compacto” sem os campos do template; risco de omitir seções | Usa os mesmos campos do resumo executivo; comprime as 9 seções, não omite | Aplicado |
| 5 | P1 | `investigate/SKILL.md` | Scanner e branch guard vinham antes de verificar Packet existente | Verificação do Packet passou para o passo 2; Packet fresco reutiliza e retorna | Aplicado |
| 6 | P1 | `investigate` × `why` | Fontes externas podiam parecer somadas (5 + 2) | Fórmula explícita; contagem única no nível da `investigate` | Aplicado |
| 7 | P1 | `investigate` | Limites das sub-skills (180+150+120) ultrapassam o teto do Packet (300) | Fragmentos brutos; síntese comprime; não concatenar | Aplicado |
| 8 | P1 | `how` × `teach-me` | Caso de teste “Explique o fluxo…” era ambíguo e caía em `teach-me` | Caso virou “Trace o fluxo… com âncoras”; fronteira documentada | Aplicado |
| 9 | P2 | `how` template | Headings “Entry points” e “Side effects” em inglês no meio de saída PT-BR | “Pontos de entrada” e “Efeitos colaterais” | Aplicado |
| 10 | P2 | `how` template | `[F]` fixo em todos os passos, apesar das tags de confiança | Placeholders `[F/I/H]` e nota de “uma tag por afirmação” | Aplicado |
| 11 | P2 | `how` template × procedimento | Template pedia pré-condições; procedimento não as citava | Passo 1 passou a registrar pré-condições/gatilhos | Aplicado |
| 12 | P2 | `investigate/SKILL.md` passo 11 | Frontmatter não citava `subject` | `subject` incluído | Aplicado |
| 13 | P2 | `investigate` refresh | Refresh não rechecava o relatório do scanner | Passo adicionado para vulnerabilidade de dependência | Aplicado |
| 14 | P2 | `why` | Lista de evidências citava “comentários” sem “leads only” no ponto de uso | “comments (leads only)” + regras de evidência | Aplicado |
| 15 | P1 | `teach-me` | Regra de comentário dependia de o Packet já ter marcado a pista | Agora vale também no uso standalone; comentário sem corroboração é `[H]`/`[I]` | Aplicado |
| 16 | P2 | decision log #46 | Registro contradizia o modo `quick` | Status “Superada por #66” | Aplicado |
| 17 | P1 | `plan` × Packet | Comparação com `HEAD` poderia marcar Packet de outro branch como stale; `snapshot` não cabia no enum de `status` | `target_branch` ancora a validade; `snapshot` fica em `commit`, `status` continua enum de completude | Aplicado |
| 18 | P1 | `plan` | Risco `medium` de mudança podia parecer contradizer achado de segurança HIGH | Separados `finding_severity` e `change_risk`; gravidade do achado não dita risco de implementação | Aplicado |
| 19 | P1 | `investigate` × `teach-me summary` | Resumo não tinha contrato para preencher os campos executivos | `summary` retorna os cinco campos do Packet e preserva tags/âncoras | Aplicado |
| 20 | P2 | Relatórios com tags | `[F]/[I]/[H]/[?]` dependiam de conhecer o contrato | Legenda curta adicionada ao Packet/plano e instruções de `how`/`why`/`teach-me` | Aplicado |
| 21 | P2 | `packet-contract.md` | Regra da legenda estava duplicada | Duplicação removida | Aplicado |

## Regra de comentários

A regra agora é explícita em todas as camadas:

- **`how`**: comentário não é prova de comportamento; só código, testes e runtime estabelecem o que acontece.
- **`why`**: comentário é pista; começa em `[H]`/`[I]`; só vira `[F]` com corroboração de código, teste ou histórico.
- **`investigate`**: o quality gate proíbe comentário como `[F]` sozinho; comentário tratado como fato é rebaixado.
- **`teach-me`**: com ou sem Packet, comentário é pista e nunca fato isolado.
- **Packet**: contrato e template dizem que comentário não é documentação e nunca vira `[F]` sozinho.

Documentação também não é absoluta: ADRs, README e specs podem estar desatualizados. São evidência de intenção; restrições decisivas precisam de corroboração.

## Legenda visível nos relatórios

- `[F]` fato verificado com âncora.
- `[I]` inferência baseada em evidências explícitas.
- `[H]` hipótese/pista ainda não validada.
- `[?]` informação desconhecida ou não verificada.

A legenda aparece no Packet e no plano; `how`/`why` a colocam antes do relatório e `teach-me` inclui quando usar tags. O artefato é legível sem carregar o SKILL.md ou contrato.

## Fluxo canônico

| Pedido | Entrada recomendada |
|---|---|
| trace preciso de um fluxo | `mistack-how` |
| rationale/histórico/restrições | `mistack-why` |
| explicação simplificada/modelo mental | `mistack-teach-me` |
| relatório de qualidade para planejar | `mistack-investigate` `standard` |
| contexto enxuto para planejar | `mistack-investigate` `quick` |
| plano de implementação | `mistack-plan`, consumindo o Packet |

## Mapa de síntese

| Fonte | Seção do Packet |
|---|---|
| `how` | 3; partes de 5 e 6 |
| `why` | 4; restrições/conflitos em 6 |
| `teach-me` (summary) | Resumo executivo |
| `investigate` | 1, 2, 5, 6, 7, 8, 9 |

## Quality gate do `investigate`

Antes de devolver:

- 9 seções presentes; `quick` comprime, não omite;
- legenda de evidências visível junto ao resumo executivo;
- uma tag por afirmação;
- comentários nunca `[F]` sozinhos;
- documentação corroborada quando decisiva;
- conflitos e desconhecidos na seção 6;
- readiness coerente;
- evidências com âncoras, não despejos.

## Custo fixo atualizado após as correções

| Configuração | Tokens estimados |
|---|---:|
| `investigate standard` (skills + Packet template) | ~6.348 |
| `investigate quick` (sem `teach-me`) | ~5.237 |
| `plan` + template | ~2.122 |
| Handoff standard + plan | ~8.470 |
| Reference de vulnerabilidade | ~212 (só segurança) |
| Descrições always-on (5 skills) | ~444 |

Estimativas por caracteres/4; não são tokenização exata. `quick` economiza cerca de 1.111 tokens por não carregar `teach-me`. Para perguntas estreitas, as skills standalone continuam sendo o caminho mais barato.

## Pendências

- Dry-run do `teach-me` em `summary` com Packet real e teste de branch freshness.
- Dry-run da `plan` com Packet legado sem `target_branch` e revalidação do quality gate de 9 itens.
- Medir um fluxo end-to-end novo: `investigate standard` + plan lendo o Packet vs. manual + plan.
- Capturar tokens exatos pelas estatísticas da sessão/API do OpenCode.

## Handoff A/B (2026-12-11)

- Packet plan: 82 s, 1 arquivo (o Packet), 0 buscas, plano de 175 linhas, versão 1.20.
- Manual plan: 649 s, 12 arquivos, 22 buscas, plano de 134 linhas, versão 1.18 (não cobre 2026).
- Conclusão: o reuso do Packet é o principal ganho de tokens/tempo/precisão; o plano com Packet foi ~8x mais rápido e mais correto.

## Benchmark A/B estreito (2026-12-11)

- Skill quick: 492 s, 14 buscas, 1 fonte externa, 114 linhas, 7/7 achados.
- Manual: 447 s, 21 buscas (acima do orçamento), 2 fontes externas + discovery, 116 linhas, 7/7 achados.
- Conclusão: empate em precisão; a skill ganhou em padronização e disciplina de orçamento, mas não em tokens/tempo crus nesta pergunta estreita.
- Detalhes em `design/benchmark-report.md`.

## Conclusão

A estrutura agora tem um fluxo canônico, um quality gate e uma regra de evidência uniforme. O `investigate` continua sendo o caminho de qualidade; o `quick` é o caminho enxuto; as skills standalone evitam carregar o pacote inteiro para perguntas estreitas.
