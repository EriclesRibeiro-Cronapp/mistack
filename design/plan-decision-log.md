# Decision Log — Skill `mistack-plan`

## Contexto

- `plan` é a skill que consome o Investigation Packet produzido por `mistack-investigate`.
- Benchmark de handoff: plano com Packet em 82 s, 1 arquivo e 0 buscas, escolhendo Batik 1.20; plano manual em 649 s, 12 arquivos e 22 buscas, escolhendo 1.18 (não cobre os HIGH de 2026).
- Objetivo: plano de correção/implementação com risco mínimo, sem reinvestigar o código e sem repetir a investigação.
- Processo: entrevista com uma pergunta por vez; spec em `design/plan-spec.md`; `SKILL.md` só após aprovação.

## Decisões

| # | Data | Decisão | Motivo | Status |
|---|---|---|---|---|
| 1 | 2026-12-11 | Iniciar a entrevista da `plan` | O handoff com Packet foi ~8x mais rápido e mais preciso | Aceita |
| 2 | 2026-12-11 | `mistack-plan` exige Packet; sem Packet, recomenda `investigate` | Mantém o contrato de contexto e o ganho de ~8x; evita plano sem evidência | Aceita |
| 3 | 2026-12-11 | `ready-with-decisions` planeja com pré-condições; `not-ready` recusa | Mantém risco controlado sem travar em decisões pequenas; `not-ready` volta para `investigate` | Aceita |
| 4 | 2026-12-11 | Plano persistido em `.mistack/plans/<slug>.md` + resumo no chat | Mesmo padrão do Packet; durável e reutilizável por implementação/revisão | Aceita |
| 5 | 2026-12-11 | Template fixo com 10 seções | Estrutura estável para aprovar, executar e revisar; cita o Packet, não o duplica | Aceita |
| 6 | 2026-12-11 | Confiar no Packet; verificar no máximo 3 âncoras/2 buscas | Mantém o ganho do handoff e evita planejar sobre âncora errada; fato ausente vira decisão/refresh | Aceita |
| 7 | 2026-12-11 | Herdar o modo do Packet | Evita um segundo sistema de modos; quick/standard/deep escalam verificação e detalhe | Aceita |
| 8 | 2026-12-11 | Draft + quality gate + aprovação explícita; não implementa | Mantém o gate humano e separa planejamento de execução | Aceita |
| 9 | 2026-12-11 | Quality gate núcleo de 8 itens aprovado | 10 seções, traceabilidade, riscos, testes, aceite, rollback, decisões e sem reinvestigação/implementação | Aceita |
| 10 | 2026-12-11 | Template de 10 seções + frontmatter aprovado | Estrutura estável e rastreável; `subject`, `packet`, `target_branch`, `date`, `commit`, `mode`, `status`, `change_risk`, `finding_severity` | Aceita |
| 11 | 2026-12-11 | Gatilho operacional com limite "exige Packet" | Reduz falsos positivos e mantém a `plan` no handoff | Aceita |
| 12 | 2026-12-11 | Aprovado → `status: approved` e para; Packet mudou → `superseded` | Mantém o gate humano e a validade do plano | Aceita |
| 13 | 2026-12-11 | Casos de teste 5 positivos + 5 negativos aprovados | Cobre plano, implementação e fronteiras com investigate/how/why/teach-me | Aceita |
| 14 | 2026-12-11 | `SKILL.md` + `references/plan-template.md` gerados | Implementação fiel da spec aprovada | Aceita |
| 15 | 2026-12-11 | Trigger test da `plan` 11/11 | 5 positivos, 5 negativos e caso sem Packet corretos | Aceita |
| 16 | 2026-12-11 | Dry-run da `plan` concluído | 235 s, 6 arquivos, 3 âncoras/2 buscas, 214 linhas, gate 8/8, change risk medium, status ready | Aceita |
| 17 | 2026-12-11 | Plano do batik-bridge aprovado | Status `approved`; aprovação registrada; nenhuma implementação executada | Aceita |
| 18 | 2026-12-11 | Implementação adiada | Plano aprovado fica pronto para execução futura | Aceita |
| 19 | 2026-12-11 | Separar `finding_severity` de `change_risk`; freshness ancorada em `target_branch` | Corrige divergência HIGH finding vs. medium change risk e evita stale por checkout não relacionado | Aceita |
| 20 | 2026-12-11 | Legenda de flags incluída em relatórios | Torna `[F]`/`[I]`/`[H]`/`[?]` legíveis sem carregar documentação externa | Aceita |
| 21 | 2026-12-11 | Quality gate estendido a 9 verificações | Inclui distinção severity/risk e não promoção de comentários a fatos | Aceita |

## Validação

- Trigger test 11/11.
- Dry-run no Packet real: plano em `.mistack/plans/batik-bridge-10.0.x.md`, 214 linhas, `status: ready`, `change_risk: medium`, quality gate original 8/8, sem implementação. Nova regra separa `finding_severity`.
- Plano aprovado em 2026-12-11; status atualizado para `approved`.
- Atualização de consistência: branch-alvo como base de freshness; `snapshot` só em `commit`; `finding_severity` separada de `change_risk`; legenda de tags nos relatórios.
- Gate atualizado para 9 verificações; dry-run futuro deve validar a nova checagem de proveniência.

## Pendências

- Implementação do plano aprovado (adiada por decisão do usuário).
- Validações futuras: `teach-me` em `summary` e fluxo end-to-end.
- Revalidar freshness de Packet legado e `commit: snapshot`.
