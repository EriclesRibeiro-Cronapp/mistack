# Spec — `mistack-teach-me`

Status: aprovada e implementada; comentários como pistas, contrato `summary` e descrição sincronizados em 2026-12-14.

## Identidade

- ID: `mistack-teach-me`
- Frontmatter `name`: `mistack-teach-me`
- Nome de exibição: `Teach Me`
- Idioma: instruções em inglês; saída em PT-BR.
- Descrição (frontmatter):

> Explain how a flow, module, or design works in a simplified, layered way for a developer who knows the language but is new to this codebase. Use when the user asks to be taught, wants a simple explanation, or asks for a mental model. Not for precise tracing (mistack-how), rationale (mistack-why), or planning (mistack-investigate).

## Quando usar

- "Me explique o fluxo de checkout como se eu fosse novo no projeto."
- "Teach me how authentication works here."
- "Explain this module simply; I know Python but not this codebase."
- "Qual é o modelo mental por trás desse fluxo?"
- "Me dê uma explicação em camadas do que acontece no pedido."

## Quando não usar

- Rastreamento preciso de chamadas e dados: usar `mistack-how`.
- Intenção, histórico ou restrições: usar `mistack-why`.
- Causa de bug ou plano de mudança: usar `mistack-investigate`.
- Documentação oficial: a skill ensina, não substitui docs.

## Entradas

- `subject`: fluxo, módulo, função, feature ou conceito.
- `context` (opcional): Packet, mapa da `how` ou dossiê da `why`.
- `audience` (opcional): nível ou papel. Padrão: dev que sabe a linguagem, novo neste código.
- `mode` (opcional): `quick`, `standard` ou `deep`; padrão `standard`.

## Procedimento

1. Identificar o assunto e a pergunta central. Se houver Packet/`how`/`why`, usar esse material como fonte primária.
2. Calibrar a audiência pelo pedido. Só perguntar o nível se a resposta mudar materialmente a explicação.
3. Tratar comentários como pistas não verificadas, mesmo sem Packet. Nunca apresentá-los como fato; corroborar com código, testes, histórico ou runtime, ou marcá-los `[H]`/`[I]` como pista.
4. Montar a explicação em camadas, da mais simples para a mais detalhada.
5. Usar uma analogia ou modelo mental, declarando explicitamente onde ele quebra.
6. Fazer o walkthrough do fluxo com âncoras suficientes para o aluno conectar a explicação ao código.
7. Declarar o que foi omitido e onde buscar o detalhe preciso (`mistack-how`/`mistack-why`).
8. Fechar com 2–3 perguntas de checagem e uma oferta de aprofundar.
9. Se o material existente não bastar, abrir código apenas para a lacuna nomeada. Se a lacuna for grande, sugerir rodar `mistack-how` em vez de reexplorar por conta própria.

## Modo summary

Usado pela `mistack-investigate`. Devolver exatamente os campos do resumo executivo do Packet: Problema, Achado principal, Risco dominante, Decisões pendentes e Prontidão. Preservar tags de confiança e âncoras existentes; não adicionar afirmações nem re-investigar. Pode incluir uma frase de modelo mental em Achado principal. Omitir analogias, lição completa e perguntas de checagem.

## Disciplina de saída de ferramentas

- Limitar leituras de código a ~200 linhas ou ~8k caracteres; abrir apenas a lacuna nomeada.
- Preferir o Packet e âncoras direcionadas a arquivos ou dumps completos.

## Template de saída

```markdown
### Teach: <subject>

**Em uma frase:** ...

**Modelo mental:** ...
Analogia: ...
Onde ela quebra: ...

**Como funciona, passo a passo**
1. ...
2. ...

**O que foi omitido**
- ...

**Glossário** (se necessário)
- ...

**Checagem**
1. ...
2. ...
3. ...
```

## Orçamento

| Modo | Arquivos novos | Buscas | Saída |
|---|---:|---:|---:|
| `quick` | 0 | 2 | ~60 linhas |
| `standard` | 3 | 4 | ~120 linhas |
| `deep` | 8 | 8 | ~200 linhas |

## Parada

- A explicação cobre a pergunta central no nível escolhido.
- Omissões e limites da analogia estão declarados.
- As perguntas de checagem estão presentes.
- Se o Packet for insuficiente e a lacuna estourar o orçamento, parar e sugerir `mistack-how`.

## Falhas e fallback

- Sem Packet e sem `how`: fazer um rastreamento leve; se o assunto for complexo, sugerir `mistack-how` antes de ensinar.
- Audiência ambígua: assumir dev que sabe a linguagem, novo no código; perguntar apenas se a explicação mudar de forma relevante.
- Analogia quebra cedo demais: trocar a analogia ou declarar o limite e seguir com o modelo preciso.
- Fontes contraditórias: não ensinar a contradição como fato; marcar a incerteza.
- Comentário não é documentação, com ou sem Packet: nunca apresentá-lo como fato por si só. Corroborar ou marcar `[H]`/`[I]` como pista.
- Material excessivo: focar na pergunta do usuário, não no sistema inteiro.

## Casos de teste

Devem ativar:

1. "Me explique o fluxo de checkout como se eu fosse novo no projeto."
2. "Teach me how authentication works here."
3. "Explain this module simply; I know Python but not this codebase."
4. "Qual é o modelo mental por trás desse fluxo?"
5. "Me dê uma explicação em camadas do que acontece no pedido."

Não devem ativar:

1. "Trace o caminho exato de checkout." (`mistack-how`)
2. "Por que o checkout usa fila?" (`mistack-why`)
3. "Planeje a correção do checkout." (`mistack-investigate`/`plan`)

## Critérios de aceite

- A descrição ativa os 5 casos positivos e não ativa os 3 negativos.
- A saída contém resumo, modelo mental, walkthrough, omissões e checagem.
- A explicação é fiel e declara onde simplifica.
- O orçamento do modo é respeitado.
- Nenhum conteúdo de plano ou auditoria entra na saída.
- A linguagem é PT-BR, com termos técnicos em inglês quando necessário.

## TBD

- Critério exato para incluir glossário.
- Incluir um diagrama pequeno no modo `deep`.
- Como adaptar quando o usuário pede um estilo específico ("como se eu tivesse 5 anos").
