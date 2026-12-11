# Spec — `mistack-how`

Status: proposta para revisão. O `SKILL.md` só será gerado após aprovação.

## Identidade

- ID: `mistack-how`
- Nome de exibição: `How`
- Idioma: instruções em inglês; saída em PT-BR.
- Descrição (frontmatter):

> Trace how a code path, feature, or flow works. Map entry points, call sequence, data and state changes, branches, side effects, and gaps with file:line evidence. Use when the user asks how something works, what happens when a path runs, or asks to trace a flow. Do not use for intent or history (`mistack-why`), simplified explanations (`mistack-teach-me`), or change planning (`mistack-investigate`).

## Quando usar

- "Como funciona o login?"
- "O que acontece quando um pedido falha?"
- "Trace o caminho da API até o repositório."
- "Onde esse dado é validado e o que acontece depois?"
- "Explique o fluxo de execução dessa função."

## Quando não usar

- Pedido de intenção, histórico ou rationale: usar `mistack-why`.
- Pedido de explicação simplificada para aprendizado: usar `mistack-teach-me`.
- Pedido de correção, implementação ou plano: usar `mistack-investigate` e, depois, `plan`.

## Entradas

- `subject`: fluxo, feature, arquivo, função, linha ou sintoma.
- `scope` (opcional): diretórios, serviços ou intervalo de commits.
- `mode` (opcional): `quick`, `standard` ou `deep`; padrão `standard`.
- Se o alvo for vago, inferir pelo contexto da conversa e declarar a premissa. Só perguntar se houver mais de um alvo plausível e a escolha mudar o resultado.

## Procedimento

1. Normalizar o alvo: identificar entry points (rotas, handlers, comandos, consumidores de evento, funções públicas). Se houver vários, listar, registrar pré-condições/gatilhos e escolher o principal; registrar os demais.
2. Fixar o escopo: raiz do repo, pacotes relevantes e commit. Registrar fronteiras: framework, bibliotecas, código gerado e serviços externos.
3. Montar um plano de busca: símbolos, rotas, configuração e testes. Usar busca direcionada e leitura cirúrgica; não ler arquivos inteiros sem necessidade.
4. Traçar o caminho principal: seguir as chamadas em ordem, registrando em cada passo a ação, a âncora, a entrada/saída e a mudança de estado.
5. Mapear ramificações e erros: condicionais, retries, fallbacks, retornos antecipados e exceções.
6. Mapear side effects: banco, rede, eventos, filesystem, cache e logs.
7. Ler os testes relevantes como evidência de comportamento esperado e edge cases. Não executar a suíte por padrão; execução só no modo `deep` ou sob pedido.
8. Fechar lacunas: para cada ponto não resolvido, registrar `[?]` + hipótese + próximo passo de verificação. Só interromper o usuário se a lacuna bloquear a conclusão.
9. Respeitar o orçamento. Se o teto for atingido, parar e registrar o que ficou de fora; não extrapolar.
10. Emitir a saída no template fixo, pronta para ser incorporada à seção 3 do Investigation Packet.

## Disciplina de saída de ferramentas

- Limitar cada saída a ~200 linhas ou ~8k caracteres.
- Preferir `grep`, `sed -n`, `--stat` e intervalos direcionados a arquivos, diffs ou diretórios completos.
- Se uma conclusão depender de trecho omitido, ler apenas o intervalo necessário e registrar o motivo na seção de lacunas.

## Template de saída

Antes do relatório, incluir a legenda curta: `[F]` fato verificado; `[I]` inferência baseada em evidências; `[H]` hipótese a validar; `[?]` desconhecido.

Marcar cada passo/afirmação com uma tag: `[F]`, `[I]`, `[H]` ou `[?]`. Os placeholders abaixo indicam a escolha.

```markdown
### How: <subject>

**Escopo:** ...
**Pontos de entrada:** ...
**Pré-condições:** ...

**Fluxo principal**
1. [F/I/H] `path:line` — ação; entrada → saída; mudança de estado.
2. ...

**Ramificações e erros**
- [F/I/H] `path:line` — condição; comportamento.

**Efeitos colaterais**
- [F/I/H] `path:line` — efeito.

**Fronteiras e dependências**
- [F/I/H] `path:line` — fronteira; por que não foi rastreada.

**Lacunas**
- [?] O que falta; hipótese; próximo passo de verificação.
```

Quando a ramificação for não trivial, incluir uma árvore de chamadas compacta antes do fluxo principal. Não usar Mermaid como formato principal; no máximo, um diagrama opcional no modo `deep`.

## Orçamento

| Modo | Arquivos | Buscas | Saída | Cobertura |
|---|---:|---:|---:|---|
| `quick` | 8 | 6 | ~70 linhas | Caminho principal |
| `standard` | 20 | 15 | ~180 linhas | Principal + ramificações + side effects |
| `deep` | 40 | 30 | ~300 linhas | Todos os caminhos + testes + fronteira justificada |

## Parada

- Caminho principal fechado.
- Ramificações e erros enumerados.
- Side effects identificados.
- Lacunas explícitas.
- Orçamento atingido: parar e registrar o que ficou de fora.

## Falhas e fallback

- Dispatch dinâmico, reflexão ou DI: listar implementações candidatas, marcar ambiguidade e sugerir verificação em runtime no `deep`.
- Código gerado ou minificado: tratar como fronteira; localizar a fonte, se existir; caso contrário, marcar `[?]`.
- Sem testes ou histórico: usar código e configuração; reduzir a confiança e registrar a lacuna.
- Múltiplos entry points: listar todos, escolher o principal pelo pedido e pedir confirmação apenas se a escolha mudar o resultado.
- Evidências contraditórias: registrar o conflito com as duas âncoras na seção de lacunas.
- Comentários não são documentação nem prova de comportamento: não usar como `[F]`; registrar como pista para a `mistack-why`.
- Repo sem git: usar caminhos e data como âncora; não inventar commit.

## Casos de teste

Devem ativar:

1. "Como funciona o fluxo de checkout?"
2. "What happens when a user logs in?"
3. "Trace the call path from the API handler to the repository."
4. "Onde o pedido é validado e o que acontece depois?"
5. "Trace o fluxo de execução dessa função com âncoras."

Não devem ativar:

1. "Por que o checkout foi implementado assim?" (`mistack-why`)
2. "Me explique o checkout como se eu fosse novo no projeto." (`mistack-teach-me`)
3. "Planeje a correção do bug de checkout." (`mistack-investigate`/`plan`)

> "Explique o fluxo..." sem pedido de trace/evidência deve ser tratado como `mistack-teach-me`.

## Critérios de aceite

- A descrição ativa os 5 casos positivos e não ativa os 3 negativos.
- O template é preenchido sem seções vazias.
- O orçamento do modo é respeitado.
- Lacunas e conflitos são explícitos.
- Nenhum conteúdo de `why`, `teach-me` ou plano entra na saída.
- Dry-run em um repositório real, com contagem de arquivos, buscas e linhas.

## TBD

- Incluir árvore de chamadas por padrão ou apenas quando a ramificação for não trivial.
- Formato exato da âncora quando o repo não tem git.
- Limite de linhas por seção dentro do total.
