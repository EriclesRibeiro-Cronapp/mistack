# Spec — `mistack-why`

Status: proposta para revisão. O `SKILL.md` só será gerado após aprovação.

## Identidade

- ID: `mistack-why`
- Nome de exibição: `Why`
- Idioma: instruções em inglês; saída em PT-BR.
- Descrição (frontmatter):

> Explain why code, architecture, or a design decision exists: context, constraints, trade-offs, alternatives, and history, with commit, test, and documentation evidence. Use when the user asks why something was designed this way, why a dependency or pattern is present, or what constraints a change must preserve. Do not use for how it works (`mistack-how`), simplified teaching (`mistack-teach-me`), or debugging a failure (`mistack-investigate`).

## Quando usar

- "Por que o checkout usa fila em vez de chamada síncrona?"
- "Why is this feature flag still here?"
- "Que restrições motivaram esse schema?"
- "Por que essa dependência foi escolhida?"
- "What constraints should a change to this module preserve?"

## Quando não usar

- Entender o fluxo: usar `mistack-how`.
- Explicação simplificada para aprendizado: usar `mistack-teach-me`.
- Descobrir por que algo quebrou: usar `mistack-investigate`/debug.
- Planejar uma mudança: usar `mistack-investigate` e, depois, `plan`.

## Entradas

- `subject`: decisão, arquitetura, padrão, dependência, configuração ou trecho de código.
- `how_context` (opcional): mapa da `mistack-how` ou fragmento do Packet.
- `scope` (opcional): diretórios, serviços ou intervalo de commits.
- `mode` (opcional): `quick`, `standard` ou `deep`; padrão `standard`.

## Procedimento

1. Se houver um mapa da `mistack-how`, usá-lo para localizar decisões e âncoras. Caso contrário, fazer um rastreamento leve apenas para localizar o alvo, os testes e os pontos de configuração; não produzir um mapa completo.
2. Identificar decisões candidatas: arquitetura, padrões, bibliotecas, modelo de dados, tratamento de erro, configuração e convenções.
3. Para cada decisão, coletar evidências na ordem: git log/blame/show, mensagens de commit, referências a PR/issue, ADRs/docs, testes, configuração e comentários (apenas como pistas).
4. Comentários não são documentação: tratá-los como pistas; começar em `[H]` ou `[I]`; só promover a `[F]` com corroboração de código, teste ou histórico.
5. Reconstruir contexto, restrições, alternativas e consequências. Marcar a confiança de cada afirmação.
6. Detectar conflitos e pesá-los pelo tipo de alegação: comportamento pesa código/testes; intenção pesa commit/PR/ADR; restrição pesa docs/config.
7. Parar quando cada decisão identificada estiver explicada ou a lacuna estiver explícita. Respeitar o orçamento; se estourar, registrar o que ficou de fora.
8. Emitir o dossiê por decisão, pronto para a seção 4 do Investigation Packet.

## Disciplina de saída de ferramentas

- Limitar cada saída a ~200 linhas ou ~8k caracteres.
- Preferir `git log --oneline`, `git show --stat`, `git blame -L` e intervalos direcionados a diffs ou históricos completos.
- Se uma conclusão depender de trecho omitido, ler apenas o intervalo necessário e registrar o motivo na seção de lacunas.

## Regras de evidência

- Comentários são pistas, não documentação ou prova. Marcar `[H]`/`[I]`; `[F]` exige corroboração de código, testes ou histórico.
- Documentação pode estar desatualizada; usar como evidência de intenção, não como verdade absoluta, quando a decisão for crítica.
- Comportamento → código/testes; intenção → commit/PR/ADR; restrição → docs/config corroborados.

## Template de saída

Antes do dossiê, incluir a legenda curta: `[F]` fato verificado; `[I]` inferência baseada em evidências; `[H]` hipótese a validar; `[?]` desconhecido.

```markdown
### Why: <subject>

**Decisões identificadas**
1. **<decisão>** — [F/I/H]
   - Contexto: ...
   - Restrições: ...
   - Alternativas: ...
   - Consequências: ...
   - Evidências: `commit`, `path:line`, PR/doc.

**Restrições transversais**
- [F] ... — o que a mudança precisa preservar.

**Conflitos**
- [F] `fonte A` vs. [I] `fonte B` — divergência; impacto na decisão.

**Lacunas**
- [?] O que falta; hipótese; próximo passo de verificação.
```

> Comentários aparecem apenas como `[H]`/`[I]`; nunca como `[F]` sozinhos.

## Orçamento

| Modo | Commits | Arquivos | Buscas | Fontes externas | Saída |
|---|---:|---:|---:|---:|---:|
| `quick` | 5 | 3 | 6 | 0 | ~60 linhas |
| `standard` | 15 | 8 | 15 | 2 | ~150 linhas |
| `deep` | 40 | 20 | 30 | 5 | ~300 linhas |

## Parada

- Cada decisão identificada tem contexto, restrições, evidências e confiança, ou uma lacuna explícita.
- Nenhuma evidência nova muda a explicação.
- Orçamento atingido: parar e registrar o que ficou de fora.
- Decisão impossível de recuperar: marcar `[?]` e indicar a fonte humana que poderia responder.

## Falhas e fallback

- Sem git: usar docs, testes e configuração; marcar `[?]`; sugerir conversar com o autor.
- Histórico squashado: tratar o commit como fronteira; procurar PR/issue.
- Código vendorizado ou gerado: tratar como fronteira; explicar apenas as restrições de integração.
- Comentário contradiz o código: registrar conflito; não promover o comentário a fato.
- Múltiplas narrativas plausíveis: apresentar as duas com confiança; não escolher arbitrariamente.
- PR/issue inacessível: registrar lacuna; pedir o link ao usuário apenas se for decisivo.

## Casos de teste

Devem ativar:

1. "Por que o checkout usa fila em vez de chamada síncrona?"
2. "Why is this feature flag still here?"
3. "Que restrições motivaram esse schema?"
4. "Por que essa dependência foi escolhida?"
5. "What constraints should a change to this module preserve?"

Não devem ativar:

1. "Como o checkout funciona?" (`mistack-how`)
2. "Por que o checkout está falhando?" (causa de bug: `mistack-investigate`)
3. "Me ensine o checkout." (`mistack-teach-me`)

## Critérios de aceite

- A descrição ativa os 5 casos positivos e não ativa os 3 negativos.
- O dossiê preenche contexto, restrições, alternativas, consequências e evidências.
- Comentários nunca viram `[F]` sozinhos.
- Conflitos e lacunas são explícitos.
- O orçamento do modo é respeitado.
- Nenhum conteúdo de `how`, `teach-me` ou plano entra na saída.

## TBD

- Tabela exata de peso por tipo de alegação.
- Como lidar com PRs/issues sem acesso de rede.
- Incluir linha do tempo quando houver muitas decisões.
