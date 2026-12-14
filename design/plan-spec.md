# Spec — `mistack-plan`

Status: aprovada e implementada; `target_branch`, `change_risk` e `finding_severity` alinhados em 2026-12-11; gate de `change_risk` reposicionado em 2026-12-14.

## Identidade

- ID: `mistack-plan`
- Frontmatter `name`: `mistack-plan`
- Nome de exibição: `Plan`
- Idioma: instruções em inglês; saída em PT-BR.
- Descrição (frontmatter):

> Turn an Investigation Packet into an implementation plan. Use only when a Packet exists and the user asks to plan a change. Read the Packet, do not re-investigate, and produce a plan with changes, risks, tests, acceptance, rollback, and sequence. Not for investigation (mistack-investigate), flow tracing (mistack-how), rationale (mistack-why), teaching (mistack-teach-me), or direct implementation.

## Quando usar

- "Planeje a correção do batik-bridge usando o Packet em `.mistack/investigations/batik-bridge-10.0.x.md`."
- "Create an implementation plan from the current investigation Packet."
- "Como implementar a mudança descrita no Packet?"
- "Monte o plano de execução para o Packet de checkout."
- "Qual a sequência de mudanças e testes para este Packet?"

## Quando não usar

- Sem Packet: usar `mistack-investigate` primeiro.
- Investigar, entender fluxo, rationale ou ensinar: usar `mistack-investigate`, `mistack-how`, `mistack-why` ou `mistack-teach-me`.
- Implementar: a `plan` termina no plano aprovado; execução é outro passo.
- Pedido de explicação: usar `mistack-teach-me`.

## Entradas

- `packet` (obrigatório): caminho do Investigation Packet.
- `subject` (opcional): assume o `subject` do Packet.
- `mode` (opcional): herda o modo do Packet; override explícito permitido.
- `verification` (opcional): não é um modo; o orçamento de verificação vem do modo.

## Pré-condições

- O Packet existe, tem frontmatter e é legível.
- `status` do Packet não é `stale`. Se estiver `stale`, recomendar refresh do `investigate` e não planejar.
- Comparar o commit do Packet com a referência de `target_branch`, não automaticamente com o `HEAD` atualmente aberto. Se a referência estiver indisponível ou avançou, pedir refresh/confirmação.
- Se o Packet não tiver `target_branch` (formato antigo), tratar frescor como não verificado; pedir confirmação/refresh manual, não comparar com HEAD.
- Para `commit: snapshot` ou repositório sem Git, pedir confirmação de atualidade/refresh manual; não comparar com um `HEAD` não relacionado.
- `readiness`:
  - `ready`: prosseguir.
  - `ready-with-decisions`: planejar com as decisões como pré-condições; se uma decisão mudar a direção do plano, fazer uma pergunta consolidada.
  - `not-ready`: recusar e recomendar `mistack-investigate`.
- Sem Packet: não planejar; recomendar `mistack-investigate` (quick ou standard conforme o risco) e parar.

## Modo e orçamento

| Modo herdado | Âncoras verificadas | Buscas | Saída |
|---|---:|---:|---:|
| `quick` | 2 | 0 | ~100 linhas |
| `standard` | 3 | 2 | ~200 linhas |
| `deep` | 5 | 3 | ~300 linhas |

- O modo padrão é o do Packet; um override explícito do usuário é permitido.
- `change_risk` (risco de implementar) e `finding_severity` (severidade do problema) são campos independentes.
- As 10 seções continuam obrigatórias; `quick` comprime, não omite.

## Procedimento

1. Localizar e ler o Packet. Se não existir, parar e recomendar `mistack-investigate`.
2. Validar frontmatter, `status`, `readiness`, `commit` e `target_branch`. Se `stale`, recomendar refresh; se `not-ready`, recusar.
3. Comparar o commit com a ref de `target_branch`, não com um HEAD não relacionado. Se a ref avançou ou está indisponível, pedir refresh/confirmação; para `snapshot`, exigir confirmação manual.
4. Escolher o modo: herdar do Packet ou aceitar override explícito.
5. Extrair as mudanças propostas das seções 3, 4, 8 e 9 do Packet. Cada mudança deve citar a seção/âncora de origem.
6. Verificar no máximo o orçamento de âncoras/buscas do modo. Não abrir árvore de dependências, histórico amplo ou pesquisa de CVE; se faltar fato crítico, registrar decisão pendente ou recomendar refresh.
7. Herdar os riscos e severidades do Packet sem alterá-los; classificar separadamente `change_risk`, adicionar riscos específicos de implementação e definir mitigação. Se o Packet for `quick` e o `change_risk` classificado for `high`, parar antes da aprovação e recomendar refresh `standard`/`deep`.
8. Mapear testes de mudança e regressão; usar os sinais de verificação do Packet quando existirem.
9. Definir evidência de aceite e gate independente; usar OWASP/PR/aceite quando aplicável.
10. Definir rollback e sequência de execução com dependências.
11. Preencher as 10 seções, rodar o quality gate e gravar `.mistack/plans/<slug>.md` com frontmatter.
12. Definir `status: ready`, apresentar o resumo no chat e pedir aprovação explícita. Se aprovado, atualizar para `approved` e parar; se o Packet mudar, marcar `superseded`.
13. Não implementar. A execução é outro passo, com o plano aprovado.

## Template do plano

Frontmatter:

- `subject`
- `packet`
- `date`
- `commit`
- `mode`
- `status`: `draft` | `ready` | `approved` | `superseded`
- `target_branch`
- `change_risk`: `low` | `medium` | `high`
- `finding_severity`: `critical` | `high` | `medium` | `low` | `unknown` | `not-applicable`

Seções:

1. Objetivo e critério de sucesso
2. Contexto ancorado no Packet (fatos/restrições; não duplicar o Packet)
3. Mudanças propostas (tabela: mudança | seção/âncora do Packet | risco da mudança | teste)
4. Estratégia de dependência/versão (quando aplicável)
5. Riscos e mitigação
6. Testes e verificação
7. Evidência de aceite e gate independente
8. Rollback
9. Sequência de execução
10. Decisões, pré-condições e não-objetivos

## Classificação de change risk

- `change_risk: low`: mudança isolada, sem impacto de schema/API/segurança/compliance, rollback simples.
- `change_risk: medium`: mudança multi-arquivo/módulo, dependência, superfície de regressão relevante ou gate de aceite, se a própria mudança não tiver impacto alto de segurança/compliance.
- `change_risk: high`: impacto alto de segurança/compliance na própria mudança, migração de dados, impacto cross-service, mudança destrutiva/irreversível ou conflito de alto impacto.
- Registrar `finding_severity` (scanner/CVSS) separadamente; não derivar change risk da severidade do achado.

## Quality gate

Antes de marcar `ready`, verificar:

1. As 10 seções estão presentes; `quick` comprime, não omite.
2. Cada mudança está ligada a uma seção/âncora do Packet.
3. Todo risco tem mitigação.
4. Os testes cobrem a mudança e a superfície de regressão.
5. A evidência de aceite e o gate independente estão explícitos.
6. O rollback está definido.
7. As decisões/pré-condições do Packet foram tratadas.
8. Não houve reinvestigação além do orçamento e nenhuma implementação foi executada.
9. `finding_severity` e `change_risk` estão separados; comentários do Packet não foram elevados a fatos.

O plano inclui a legenda de evidências `[F]`/`[I]`/`[H]`/`[?]` para que citações do Packet sejam interpretáveis sem carregar a skill.

## Ciclo de vida

- `draft`: plano em construção.
- `ready`: quality gate passou; aguardando aprovação.
- `approved`: aprovado explicitamente; a skill para.
- `superseded`: o Packet mudou ou o commit divergiu; pedir refresh/re-plano.
- A aprovação é registrada no próprio plano; não há implementação automática.

## Falhas e fallback

- Sem Packet: parar; recomendar `investigate` quick/standard.
- Packet `not-ready`: parar; recomendar `investigate`.
- Packet `stale` ou commit divergente: recomendar refresh; não planejar sobre contexto velho.
- `ready-with-decisions`: incluir as decisões como pré-condições; uma pergunta consolidada se mudarem a direção.
- Fato crítico ausente: decisão pendente ou refresh; não reinvestigar.
- Verificação estoura o orçamento: parar e registrar a lacuna.
- `change_risk: high` com Packet `quick`: após classificar o risco, parar antes da aprovação e recomendar refresh `standard`/`deep`.
- Usuário pede implementação: recusar; a `plan` termina no plano aprovado.
- Packet sem frontmatter: parar e pedir um Packet válido.
- Referência de `target_branch` indisponível ou `commit: snapshot`: frescor não verificado; pedir confirmação/refresh manual, nunca comparar com HEAD não relacionado.
- Comentários do Packet apresentados como fatos: mantê-los `[H]`/`[I]`, salvo corroboração independente citada.

## Casos de teste

Devem ativar:

1. "Planeje a correção do batik-bridge usando o Packet em `.mistack/investigations/batik-bridge-10.0.x.md`."
2. "Create an implementation plan from the current investigation Packet."
3. "Como implementar a mudança descrita no Packet?"
4. "Monte o plano de execução para o Packet de checkout."
5. "Qual a sequência de mudanças e testes para este Packet?"

Não devem ativar:

1. "Investigate the batik-bridge vulnerability and prepare context." (`mistack-investigate`)
2. "Como funciona o checkout?" (`mistack-how`)
3. "Por que o checkout usa fila?" (`mistack-why`)
4. "Me explique o checkout." (`mistack-teach-me`)
5. "Implemente a correção." (implementação; não é plano)

Caso sem Packet:

- "Planeje a correção do checkout." → recomendar `mistack-investigate` e não planejar.

## Critérios de aceite

- A descrição ativa os 5 casos positivos e não ativa os 5 negativos.
- Sem Packet, a skill não planeja; recomenda `investigate`.
- `not-ready` recusa; `ready-with-decisions` planeja com pré-condições.
- O plano é gravado com as 10 seções e o frontmatter.
- O quality gate de 8 itens é cumprido.
- O orçamento de verificação do modo é respeitado.
- A aprovação explícita é registrada; não há implementação.
- O chat recebe um resumo curto, o caminho e a pergunta de aprovação.
- Packet alterado marca o plano como `superseded`.

## TBD

- Regra exata de classificação de risco (`low`/`medium`/`high`).
- Se o plano precisa de um checklist separado de "pronto para implementar".
