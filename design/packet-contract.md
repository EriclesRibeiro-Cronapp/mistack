# Investigation Packet — Contrato

Status: decisões fechadas. Os TBDs foram resolvidos na implementação da `mistack-investigate` e no template do Packet.

## Propósito

O Packet é o artefato durável de uma investigação. Ele deve dar à futura skill `plan` contexto suficiente para planejar uma mudança com risco baixo, sem reexplorar o código. Também deve ser legível por um humano.

## Local e ciclo de vida

- Caminho padrão: `.mistack/investigations/<slug>.md`.
- A pasta `.mistack/` é local e ignorada pelo git via `.mistack/.gitignore` com `*`.
- Nome do arquivo: `<slug>.md`, slug curto em kebab-case derivado do assunto.
- Metadados no frontmatter:
  - `subject`: assunto investigado
  - `target_branch`: branch investigada (obrigatório quando há Git; `null`/omitido em snapshot)
  - `date`: data ISO
  - `commit`: commit de referência, ou `snapshot` se não houver git
  - `mode`: `quick` | `standard` | `deep`
  - `status`: completude do artefato (`draft` | `ready` | `stale`)
  - `readiness`: veredito de prontidão para a `plan` (`ready` | `ready-with-decisions` | `not-ready`)
  - `finding_severity` (quando houver um achado graduado): `critical` | `high` | `medium` | `low` | `unknown` | `not-applicable`
  - `scope`: caminhos ou áreas incluídas

`status` e `readiness` são independentes: um Packet pode estar completo (`status: ready`) e ainda exigir decisões antes do planejamento (`readiness: ready-with-decisions`). `snapshot` é um valor de `commit`, nunca de `status`.
- Validade: comparar `commit` com a referência de `target_branch`, não com um `HEAD` potencialmente não relacionado. Se a branch-alvo avançou, marcar `stale` e fazer refresh incremental. Se a referência não estiver disponível, não inferir obsolescência a partir de outra branch; pedir confirmação/refresh. Em repo sem Git, usar `commit: snapshot`, status de completude normal e refresh manual.

## Estrutura

Duas camadas:

1. Resumo executivo no topo: problema, achado principal, risco dominante e decisões pendentes; incluir a legenda das tags de evidência.
2. Corpo técnico com as seções abaixo e apêndice de evidências.

Seções obrigatórias:

1. Problema e critério de sucesso
2. Escopo e limites
3. Fluxo atual (`how`)
4. Intenção e restrições (`why`)
5. Pontos de contato e dependências
6. Riscos, premissas, conflitos e desconhecidos
7. Evidências (âncoras)
8. Implicações para a mudança (não é o plano)
9. Decisões pendentes

Seções opcionais, usadas no modo `deep`:

10. Não-objetivos
11. Sinais de verificação

## Confiança

- `[F]` fato verificado com âncora
- `[I]` inferência com base explícita
- `[H]` hipótese ainda não validada
- `[?]` desconhecido/não verificado

Todo Packet deve incluir uma legenda curta junto ao resumo executivo para que os leitores entendam as tags sem abrir este contrato.

Comentários não são documentação: são hipóteses sobre intenção e podem ser resíduos de implementações antigas. Nunca use um comentário como `[F]` sozinho; marque `[H]`/`[I]` e corrobore com código, testes ou histórico. Documentação também pode estar desatualizada; use-a como evidência de intenção, não como verdade absoluta, quando a decisão for crítica.

Conflitos entre evidências vão para a seção 6, com as duas âncoras e o impacto na decisão.

`finding_severity` descreve a gravidade do problema/achado. O risco de executar uma mudança é avaliado separadamente no plano (`change_risk`); uma vulnerabilidade HIGH pode ter implementação de risco médio, sem contradizer a severidade.

## Evidências

- Formato: `path:line`, hash de commit com assunto, comando executado com resultado.
- Trecho de código apenas quando o texto exato muda a interpretação; máximo de 3 linhas.
- Comentários aparecem apenas como `[H]`/`[I]`; ao promover para `[F]`, cite a corroboração.
- Sem despejo de arquivos inteiros.
- O ledger de exploração fica só no contexto; o Packet guarda apenas a evidência que sustenta conclusões.

## Tamanho

- `quick`: cerca de 120 linhas no total (resumo ~15, corpo ~70, apêndice ~35).
- `standard`: cerca de 300 linhas (resumo ~30, corpo ~180, apêndice ~90).
- `deep`: cerca de 500 linhas (resumo ~40, corpo ~300, apêndice ~160).

## Parada

A investigação termina quando todas as seções estão preenchidas ou explicitamente marcadas como desconhecidas, e nenhuma lacuna bloqueia a `plan`. O orçamento é teto de segurança: se estourar, o Packet registra o que ficou de fora em vez de especular.

## Prontidão para a `plan`

O Packet está pronto quando a `plan` consegue responder, sem reabrir o código:

- qual é o comportamento atual e onde ele vive;
- por que ele existe e quais restrições precisa respeitar;
- o que será tocado e quais dependências podem quebrar;
- quais riscos, conflitos e desconhecidos precisam de decisão;
- quais evidências sustentam cada afirmação.

## TBDs resolvidos

- Formato do resumo executivo: definido em `skills/mistack-investigate/references/packet-template.md` (Problema, Achado principal, Risco dominante, Decisões pendentes, Prontidão).
- Refresh incremental: definido na seção `Refresh` de `skills/mistack-investigate/SKILL.md`; mudanças que tocam o fluxo principal ou mais de 30% das âncoras recomendam reinvestigação completa.
- Limites de linhas: o teto é por modo no orçamento da `mistack-investigate`; as seções 10 e 11 são opcionais em `deep`.
