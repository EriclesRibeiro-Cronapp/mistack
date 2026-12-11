# Benchmark A/B — `investigate quick` vs. manual

Data: 2026-12-11
Tarefa: por que `org.apache.xmlgraphics:batik-bridge` foi adicionado ao `lyceum-relatorios` e se ele é usado na geração de boleto no entregável 10.0.x.
Repositório: `edu-lyc-lyceum`, branch `hotfix/10.0.x`, commit `31ddc5c11bf2e5a5e2909b1db601bbdeaa4c0c45`.
Orçamento: 13 arquivos, 14 buscas, 2 fontes externas, ~120 linhas.

## Método

- Dois subagentes em paralelo, mesmo assunto e mesmo orçamento.
- **Skill:** carregou `mistack-investigate` em `quick` e seguiu o procedimento.
- **Manual:** nenhuma skill; investigação livre com as mesmas ferramentas.
- Saídas: `.mistack/bench/skill-quick.md` no repo e `mistack/.mistack/bench/manual.md`.
- Tempo medido com `date +%s` no início e no fim.
- Working tree intocada; a investigação existente não foi sobrescrita.

## Resultados

| Métrica | Skill quick | Manual |
|---|---:|---:|
| Tempo | 492 s | 447 s |
| Arquivos | 7 + template | 8 (13 views) |
| Buscas | 14 (limite exato) | 21 (acima do limite) |
| Fontes externas | 1 (+ jar local) | 2 (+1 discovery) |
| Saída | 114 linhas / 10.023 chars | 116 linhas / 11.234 chars |
| Checklist de achados | 7/7 | 7/7 |
| Readiness | `ready-with-decisions` | `ready-with-decisions` |
| Working tree | intacta | intacta |

## Achados

Os dois lados encontraram:

1. Dependência direta `batik-bridge:1.11` em `lyceum-relatorios/pom.xml:114-128`, escopo compile, exclusões `xalan`/`xml-apis`.
2. Cadeia `lyceum-relatorios` → `lyceum-impl`/`aonline`/`donline`/`secretaria`.
3. Intenção original em 2021: correção temporária de boleto, SAC 218118, cliente faesa.
4. Nenhum import/uso direto de Batik no código.
5. Ausência de `batik-all` no tree 10.0.x.
6. Uso indireto e condicional via JasperReports 6.3.0, que declara Batik 1.8 como dependência opcional; o caminho SVG carrega Batik, o raster não.
7. Riscos: 1.11 antiga/CVEs, dependência possivelmente desnecessária, exclusões sem teste, necessidade de smoke test com logo SVG e raster.

Diferenças de qualidade:

- A skill entregou Packet padronizado, 9 seções, tags `[F]/[I]/[H]/[?]`, quality gate e veredito explícito.
- O manual foi mais detalhado em alguns pontos (tabela de módulos, commits, templates PNG atuais) e ligeiramente maior.
- Ambos marcaram a incerteza runtime (formato real do logo) como decisão pendente.

## Tokens

- Custo fixo da skill: ~4,8k tokens (quick).
- Packet: ~2,5k tokens.
- Relatório manual: ~2,8k tokens.
- O manual usou mais buscas e fontes externas, mas não pagou o custo fixo da skill.

Estimativa: nesta tarefa estreita, a skill **não prova economia líquida de tokens**; o custo fixo pode superar a economia de 7 buscas e 1–2 fontes externas. A contagem exata depende das estatísticas da sessão, que ainda não estão disponíveis.

## Tempo

O manual foi ~45 s mais rápido (447 s vs. 492 s; ~10%). A skill respeitou o orçamento de 14 buscas; o manual fez 21 e estourou o próprio limite. A diferença de tempo não é decisiva, mas mostra que o custo de carregar/estruturar as skills é real.

## Precisão da raiz

Empate no checklist (7/7). A skill foi mais precisa na explicação do caminho condicional do JasperReports (`BatikRenderer`/`SvgDataSniffer`); o manual foi mais explícito sobre os templates atuais usarem PNG/raster e sobre a cadeia de módulos. Ambos chegaram a `ready-with-decisions`.

## Conclusão

- Para **perguntas estreitas** de `why`/`how`, o `investigate quick` não é um ganho cru de tokens/tempo. O caminho mais barato é usar `mistack-why` ou `mistack-how` standalone, ou investigar manualmente.
- Para **trabalho médio/complexo que vai virar plano**, o valor está no Packet padronizado, no quality gate e no reuso pela `plan` — não no custo da investigação isolada.
- A escolha quality-first se confirma para consistência e precisão; o benchmark não sustenta a promessa de “sempre menos tokens”.

## A/B de handoff: Packet vs. reinvestigação (2026-12-11)

Tarefa: produzir um plano de correção para o `batik-bridge` no 10.0.x. O lado Packet leu o Packet existente e não reinvestigou; o lado manual partiu do zero.

| Métrica | Packet plan | Manual plan |
|---|---:|---:|
| Tempo | 82 s | 649 s |
| Arquivos | 1 (o Packet) | 12 |
| Buscas | 0 | 22 |
| Fontes externas | 0 | 2 |
| Saída | 175 linhas / 12.115 chars | 134 linhas / 12.815 chars |
| Reinvestigação | nenhuma | completa |
| Checklist | 7/7 | 7/7 |
| Versão-alvo | 1.20 | 1.18 |

**Precisão:** o plano com Packet escolheu 1.20, a única versão que cobre os HIGH de 2026. O plano manual escolheu 1.18, que não cobre esses achados, e assumiu que 1.19/1.20 exigiriam Java 17; o POM do Batik 1.20 mostra `java.version=1.8`.

**Leitura:** o handoff foi ~8x mais rápido, usou 1 arquivo em vez de 12 e 0 buscas em vez de 22, com plano mais preciso. O custo da investigação standard já estava pago no Packet; o ganho real vem do reuso em plan (e, depois, implementação/revisão). Para um plano único e descartável, o manual pode ser competitivo no total; para o fluxo completo, o Packet ganha.

**Plan skill real:** 235 s, 6 arquivos, 3 âncoras/2 buscas, 214 linhas, gate 8/8, versão 1.20, `status: ready`. O skill adiciona ~153 s vs. o prompt mínimo com Packet, mas continua ~2,8x mais rápido que o manual e com verificação/qualidade explícitas.

## Próximo benchmark

- Testar `teach-me` em `summary`.
- Se possível, capturar tokens exatos pelas estatísticas da sessão/API do OpenCode.
- Medir um fluxo end-to-end novo: `investigate standard` + plan lendo o Packet vs. manual + plan.
