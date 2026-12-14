# Spec — `mistack-investigate`

Status: aprovada e implementada; branch-alvo, legenda de evidências, resumo executivo, fallback multi-ferramenta e retorno de Packet fresco alinhados em 2026-12-14.

## Identidade

- ID: `mistack-investigate`
- Frontmatter `name`: `mistack-investigate`
- Nome de exibição: `Investigate`
- Idioma: instruções em inglês; saída em PT-BR.
- Descrição (frontmatter):

> Investigate a problem, flow, feature, or dependency vulnerability to produce a decision-ready context packet for planning: current behavior, rationale, risks, conflicts, and open decisions. Use when the user asks to investigate or prepare a low-risk change. Not for a single flow trace (mistack-how), rationale only (mistack-why), a simple explanation (mistack-teach-me), or the plan itself.

## Quando usar

- "Investigate the checkout failure and prepare context for a fix."
- "Preciso entender o problema de autenticação a fundo antes de planejar a correção."
- "Mapeie o fluxo, o porquê e os riscos dessa feature para eu planejar uma mudança."
- "Quero um contexto completo para decidir como corrigir o cálculo de frete."
- "Investigate this module and tell me if it's ready for planning."
- "Investigate the batik-bridge vulnerability in the 10.0.x deliverable and prepare context for the fix."

## Quando não usar

- Apenas entender um fluxo: usar `mistack-how`.
- Apenas entender a intenção: usar `mistack-why`.
- Apenas uma explicação: usar `mistack-teach-me`.
- Implementar ou planejar: usar `plan` depois do Packet.

## Entradas

- `subject`: problema, fluxo, feature, módulo, vulnerabilidade de dependência ou sintoma.
- `scope` (opcional): diretórios, serviços, intervalo de commits.
- `mode` (opcional): `quick`, `standard` ou `deep`; padrão `standard`.
- `packet` (opcional): caminho de um Packet existente para reutilizar ou atualizar.

## Modo quick

- `quick`: carrega apenas `how` + `why`, sem `teach-me`; usa os mesmos campos do resumo executivo do Packet (problema, achado principal, risco dominante, decisões pendentes, prontidão); alvo ~120 linhas. Comprime as 9 seções; não as omite.
- `standard`/`deep`: carregam as três; `teach-me` em modo resumo.
- Se o `quick` revelar mudança de alto risco, recomendar `standard`/`deep`; não subir de modo silenciosamente.

## Procedimento

1. Normalizar o assunto e o escopo. Classificar como fluxo, feature, bug, módulo ou vulnerabilidade de dependência.
2. Verificar se já existe Packet: se estiver fresco, reutilizar e ir para o passo 12; se estiver `stale`, fazer refresh; se não existir, criar.
3. Registrar `target_branch`, commit dessa referência e estado do working tree. Se estiver em outra branch ou com alterações não commitadas, não modificar; usar `git show`/`git archive` da branch-alvo e registrar a diferença.
4. Se for vulnerabilidade de dependência, obter o relatório do scanner (OWASP/Snyk) e tratá-lo como lista autoritativa de CRITICAL/HIGH. Usar NVD/OSV apenas para pré-análise e mapeamento de versão corrigida; registrar falsos positivos.
5. Escolher o modo e calcular o orçamento global.
6. Carregar `mistack-how` pelo loader da ferramenta quando disponível. Se o loader não existir, não resolver o ID ou devolver um ponteiro, ler `../mistack-how/SKILL.md` relativo a esta skill e seguir. Depois de carregar, reafirmar assunto, escopo, modo, orçamento e contexto anterior na conversa. Seguir o procedimento dela; não reimplementar.
7. Carregar `mistack-why` da mesma forma, passando o fragmento da `how` como contexto. Reafirmar as entradas antes de aplicar. Não reimplementar.
8. Sintetizar: preencher as 9 seções do Packet, incluindo a seção 7 (Evidências); cruzar afirmações, identificar conflitos e lacunas; comprimir os fragmentos ao teto do Packet, sem concatenar. Não adicionar passos de plano.
9. Criar o resumo com os campos exatos do Packet: Problema, Achado principal, Risco dominante, Decisões pendentes e Prontidão. Em `standard`/`deep`, carregar `mistack-teach-me` em `summary` (mesmo fallback: ler `../mistack-teach-me/SKILL.md`) e mapear a resposta nesses campos; em `quick`, escrevê-los diretamente. Preservar tags de confiança e âncoras; não adicionar afirmações.
10. Calcular o veredito de prontidão. Se houver bloqueio, fazer uma única pergunta consolidada.
11. Se o Packet for novo ou atualizado, gravar `.mistack/investigations/<slug>.md` com frontmatter: `subject`, `target_branch`, `commit`, `date`, `mode`, `status`, `readiness`, `finding_severity` quando aplicável e `scope`. `snapshot` é um valor de `commit`, nunca de `status`.
12. Devolver no chat um resumo curto, o caminho do arquivo e o veredito.

Se uma sub-skill não puder ser carregada pelo harness, ler o `SKILL.md` relativo; se o arquivo não existir, registrar a dependência ausente e parar antes de inventar a saída dela.

## Fallback de carregamento

- Usar o loader nativo quando disponível e quando ele retornar a skill canônica.
- Se não houver loader, o ID não resolver ou o retorno for um ponteiro, ler o `SKILL.md` relativo:
  - `../mistack-how/SKILL.md`
  - `../mistack-why/SKILL.md`
  - `../mistack-teach-me/SKILL.md`
- Não parar só porque o loader não existe; só parar se o arquivo relativo também não existir.

## Playbook de vulnerabilidade de dependência

Runtime: o `SKILL.md` lê `references/dependency-vulnerability.md`; esta seção é a fonte de design.

1. Identificar os artefatos diretos e transitivos na branch-alvo.
2. Montar a árvore de dependências (`mvn dependency:tree` ou equivalente) e registrar as versões.
3. Obter o relatório do scanner e extrair os achados CRITICAL/HIGH; o relatório é a autoridade.
4. Mapear cada achado para a versão corrigida e checar compatibilidade de Java/runtime.
5. Identificar o uso em runtime e a superfície de regressão.
6. Registrar o gate de aceite, a evidência necessária e eventuais falsos positivos.
7. Não planejar o upgrade; isso pertence à `plan`.

## Regras de evidência

- Comentários são pistas, não documentação: começar em `[H]`/`[I]`; só promover a `[F]` com corroboração de código, testes ou histórico.
- Documentação pode estar desatualizada: usá-la como evidência de intenção, não como verdade absoluta, quando a decisão for crítica.
- Comportamento pesa código/testes; intenção pesa commit/PR/ADR; restrição pesa docs/config corroborados.

## Disciplina de saída de ferramentas

- Limitar cada saída a ~200 linhas ou ~8k caracteres.
- Preferir `grep`, `sed -n`, `--stat`, `--name-only` e intervalos direcionados a arquivos/diffs completos.
- Se uma conclusão depender de trecho omitido, ler apenas o intervalo necessário e registrar o motivo no Packet.
- Estouros de saída contam no orçamento e devem ser registrados no resumo final.

## Estrutura do Packet

Seguir o contrato em `design/packet-contract.md`. Em resumo:

- Resumo executivo.
- 1. Problema e critério de sucesso.
- 2. Escopo e limites.
- 3. Fluxo atual (`how`).
- 4. Intenção e restrições (`why`).
- 5. Pontos de contato e dependências.
- 6. Riscos, premissas, conflitos e desconhecidos.
- 7. Evidências.
- 8. Implicações para a mudança (não é o plano).
- 9. Decisões pendentes.
- Opcionais no `deep`: não-objetivos e sinais de verificação.

Frontmatter: `status` indica completude do artefato; `readiness` indica o veredito de planejamento; `target_branch` ancora a validade; `finding_severity` descreve a gravidade do achado, não o risco da mudança.

## Orçamento

| Modo | how (arquivos/buscas) | why (arquivos/buscas) | teach-me (arquivos/buscas) | Fontes externas | Packet |
|---|---|---:|---:|---:|---:|
| `quick` | 8/6 | 5/6 | 0/0 | 2 | ~120 linhas |
| `standard` | 20/15 | 8/15 | 3/4 | 5 | ~300 linhas |
| `deep` | 40/30 | 20/30 | 8/8 | 8 | ~500 linhas |

**Custo de modo:** `quick` carrega apenas `how` + `why`; `standard`/`deep` carregam as três. Cap de saída: ~200 linhas ou ~8k caracteres por chamada.

**Fontes externas:** contadas uma vez no nível da `investigate`; o orçamento externo da `why` é um subconjunto e não soma. Fórmula: fontes externas da `why` + relatório do scanner + fonte(s) de CVE + metadata do Maven.

**Severidade vs. risco:** `finding_severity` é atribuída pelo scanner/advisory. O plano classifica separadamente `change_risk`; um achado HIGH pode ter uma atualização de risco médio e reversível.

**Saída das sub-skills:** os limites de linhas são limites de fragmento bruto; a síntese comprime para o teto do Packet. Não concatenar os fragmentos.

**Unidades:** "arquivo" é um arquivo aberto/lido; "busca" é uma consulta grep/glob; "commit" (na `why`) é uma inspeção de histórico. Fontes externas são contadas à parte: relatório do scanner, bases de CVE, metadata do Maven, advisories do fornecedor e páginas de PR/issue. Comandos de shell que só leem metadata não contam em dobro; comandos de histórico contam como commits da `why`.

- A síntese pode usar até 2 arquivos e 2 buscas, debitados do orçamento não usado.
- Se não houver sobra, a `investigate` não abre código novo, exceto para resolver um conflito que bloqueie o veredito.
- O que sobrar de uma etapa pode ser realocado para outra, mas o total de arquivos/buscas não aumenta.
- Se as fontes externas estourarem, parar e registrar as perguntas restantes; não continuar buscando.

## Quality gate

Antes de devolver, verificar:

- as 9 seções obrigatórias estão presentes; `quick` comprime, não omite;
- cada afirmação tem uma tag: `[F]`, `[I]`, `[H]` ou `[?]`;
- comentários nunca são `[F]` sozinhos: são pistas, não documentação, e precisam de corroboração de código, testes ou histórico;
- documentação não é absoluta: restrições decisivas são corroboradas;
- conflitos e desconhecidos estão na seção 6;
- o veredito de prontidão corresponde às seções;
- a legenda de tags está junto ao resumo executivo;
- as evidências usam âncoras, não despejos de arquivos.

## Veredito de prontidão

- `ready`: todas as seções preenchidas ou explicitamente desconhecidas com impacto baixo; nenhuma decisão bloqueia a `plan`.
- `ready-with-decisions`: a `plan` pode começar depois de resolver as decisões listadas; incluir recomendação para cada uma.
- `not-ready`: falta contexto crítico ou há conflito de alto impacto; não planejar ainda.

`status` (completude do artefato) e `readiness` (veredito de planejamento) são independentes.

## Refresh

1. Comparar o commit registrado com a referência de `target_branch` e listar arquivos alterados; não comparar automaticamente com um `HEAD` não relacionado.
2. Mapear os arquivos alterados para as âncoras do Packet.
3. Reexecutar apenas as seções afetadas (`how`, `why` e, se necessário, o resumo da `teach-me`).
4. Se for vulnerabilidade de dependência, checar novamente o relatório do scanner.
5. Se o modo original era `standard`/`deep`, reexecutar o resumo da `teach-me`; `quick` não tem.
6. Atualizar `target_branch`, `commit`, `date`, `status` e `readiness`.
7. Se o diff tocar o fluxo principal ou mais de 30% das âncoras, recomendar reinvestigação completa.

## Escalação

Fazer uma única pergunta consolidada quando:

- houver mais de um assunto ou escopo plausível e a escolha mudar o resultado;
- uma lacuna decisiva impedir o veredito;
- for necessário acesso a PR/issue ou contexto humano;
- o orçamento não cobrir o escopo e for preciso reduzi-lo ou autorizar `deep`;
- um conflito mudar a direção do plano.

Lacunas não bloqueantes vão para "Decisões pendentes"; não interromper por elas.

## Falhas e fallback

- Sub-skill indisponível: tentar ler o `SKILL.md` relativo; se o arquivo não existir, registrar a dependência ausente e parar; não simular a saída.
- Packet fresco existente: reutilizar e retornar sem regravar; não reexecutar as sub-skills.
- Relatório do scanner indisponível: marcar `ready-with-decisions`, listar o relatório ausente e não inferir CRITICAL/HIGH só por bases de CVE.
- Working tree em outra branch ou sujo: usar `git show`/archive; não trocar de branch nem modificar.
- Quick solicitado para mudança de alto risco: recomendar `standard`/`deep`; não subir de modo silenciosamente.
- Quick sem uma seção obrigatória: preencher ou marcar `[?]` e ajustar o readiness; não omitir.
- Comentário tratado como fato: rebaixar para `[H]`/`[I]` e corroborar; comentário não é documentação.
- Cap de saída ameaça uma conclusão: ler o intervalo específico e registrar o motivo.
- Escopo amplo demais: propor recorte ou `deep` na pergunta consolidada.
- Sem git: usar `commit: snapshot`, manter `status` como completude (`draft`/`ready`) e exigir confirmação manual de atualidade; nunca usar `status: snapshot`.
- Referência de `target_branch` indisponível: não inferir staleness usando o `HEAD` atual; pedir a referência ou confirmação manual de atualidade.
- Packet existente sem frontmatter: tratar como `draft` e pedir confirmação antes de sobrescrever.
- Conflito de alto impacto: manter as duas versões e marcar `not-ready` até a decisão.
- Orçamento estourado: parar e registrar o que ficou de fora; não continuar silenciosamente.

## Casos de teste

Devem ativar:

1. "Investigate the checkout failure and prepare context for a fix."
2. "Preciso entender o problema de autenticação a fundo antes de planejar a correção."
3. "Mapeie o fluxo, o porquê e os riscos dessa feature para eu planejar uma mudança."
4. "Quero um contexto completo para decidir como corrigir o cálculo de frete."
5. "Investigate this module and tell me if it's ready for planning."
6. "Investigate the batik-bridge vulnerability in the 10.0.x deliverable and prepare context for the fix."

Não devem ativar:

1. "Como funciona o checkout?" (`mistack-how`)
2. "Por que o checkout usa fila?" (`mistack-why`)
3. "Me explique o checkout." (`mistack-teach-me`)

## Critérios de aceite

- A descrição ativa os 6 casos positivos e não ativa os 3 negativos.
- O Packet é gravado com as 9 seções, `subject`, `status` e `readiness` no frontmatter.
- O quality gate é cumprido: tags, comentários, conflitos, evidências e readiness.
- O veredito de prontidão é explícito.
- As sub-skills são carregadas, não reimplementadas, com contexto reafirmado.
- O orçamento global, incluindo fontes externas, é respeitado.
- O chat recebe um resumo curto com o caminho do arquivo.
- O refresh atualiza só as seções afetadas.
- Nenhum passo de plano entra no Packet.

## TBD

- Limiar exato de 30% para recomendar reinvestigação.
- Como calcular o veredito quando uma seção obrigatória é `[?]`.
