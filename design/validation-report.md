# Relatório de Validação — Dry-run do pacote mistack

Data: 2026-12-10
Status: dry-run concluído; P0/P1 aplicados em 2026-12-10; P2 pendente

## Alvo

- Repositório: `edu-lyc-lyceum`
- Branch: `hotfix/10.0.x`
- Commit: `31ddc5c11bf2e5a5e2909b1db601bbdeaa4c0c45`
- Versão: `CQ-10.0.x-24-SNAPSHOT`
- Assunto: mitigar vulnerabilidades de `org.apache.xmlgraphics:batik-bridge` no entregável 10.0.x
- Modo: `standard`

## Resultado

- Packet: `.mistack/investigations/batik-bridge-10.0.x.md`
- Tamanho: 209 linhas (teto de ~300)
- Veredito: `ready-with-decisions`
- Git: `.mistack/` ignorado por `.mistack/.gitignore`; nenhum arquivo rastreado alterado; a alteração pré-existente em `application.properties` foi preservada.
- Sub-skills: `mistack-how`, `mistack-why` e `mistack-teach-me` carregadas por ID com sucesso.
- Trigger test: 31/32 no teste amplo; 9/9 na revalidação da `investigate` após P0/P1.

## O que funcionou

- Descoberta e carregamento das quatro skills pelo ID.
- Orquestração `how` → `why` → `teach-me` e síntese no Packet.
- Template do Packet, tags de confiança e âncoras `path:line`/commit.
- Persistência local e isolamento no git.
- Teto de linhas respeitado com folga.
- Veredito de prontidão explícito e útil para a futura `plan`.

## Achados do dry-run (conteúdo)

- `batik-bridge:1.11` é dependência direta de `lyceum-relatorios` e o único artefato Batik do 10.0.x; não há `batik-all` nessa branch.
- O caminho de renderização é JasperReports (`ServicoGeracaoRelatorioImpl`), e o código não chama Batik diretamente.
- A dependência nasceu como correção temporária para boleto (SAC 218118, faesa, 2021) e permaneceu.
- Há várias CVEs HIGH; as de 2026 só são corrigidas na 1.20. A 1.20 compila para Java 8 e roda no pipeline Java 11.
- O gate OWASP está no pipeline (`azure-pipelines.yml:46`); o critério exato e o aceite independente não estão documentados no repositório.
- O risco dominante é regressão de boleto/relatório ao subir de 1.11 para 1.20, além de confirmar o relatório do scanner.

## Trigger test

- 29 prompts classificados como esperado.
- #5 "Explique o fluxo de execução dessa função." foi para `mistack-teach-me`, mas o caso de teste da `how` esperava `mistack-how`. O prompt é ambíguo: "explique" sem pedido de evidência se aproxima de ensino.
- #8 e #24 ("Planeje a correção...") foram para `none`, o que é correto enquanto a skill `plan` não existe.
- Resultado: 31/32; o desvio é de fronteira, não de descrição quebrada.
- Revalidação da `investigate` após P0/P1: 9/9, incluindo o caso `batik-bridge`; o novo escopo de vulnerabilidade de dependência foi reconhecido.

## Lacunas e ajustes recomendados

### P0 — segurança e correção do uso real

1. **Orçamento de fontes externas:** o orçamento da `mistack-investigate` não tem coluna de fontes externas; o dry-run usou NVD, OSV, Maven Central e o POM do Apache. Adicionar uma verba explícita (por exemplo, `standard` até 5 fontes externas para investigações de segurança) e registrar cada uma.
2. **Relatório do scanner primeiro:** para vulnerabilidades de dependência, obter o relatório OWASP/Snyk e tratá-lo como lista autoritativa de CRITICAL/HIGH; NVD/OSV são pré-análise. Registrar falsos positivos (ex.: CVE-2018-8013).
3. **Branch guard:** se o working tree estiver em outra branch ou com alterações não commitadas, usar `git show`/archive da branch-alvo e nunca misturar. Registrar a branch e o commit no Packet.

### P1 — clareza do contrato

4. **Unidades do orçamento:** definir "arquivo" como arquivo aberto/lido, "busca" como grep/glob e "commits" como inspeções de histórico; comandos de shell não contam em dobro. Sem isso, o custo real não é auditável.
5. **Status vs. veredito:** separar `status` do artefato (`draft|ready|stale`) do veredito de prontidão (`ready|ready-with-decisions|not-ready`) no template do Packet.
6. **Passagem de contexto:** explicitar que, após carregar cada sub-skill, a `investigate` deve reafirmar assunto, escopo, orçamento e fragmento anterior na conversa antes de aplicá-la.

### P2 — gatilhos e cobertura

7. **Caso #5:** trocar o prompt para "Trace/mapeie o fluxo de execução com âncoras" ou documentar que "explique o fluxo" sem pedido de evidência pertence à `teach-me`.
8. **Testar `teach-me` em modo `summary`:** o resumo executivo do Packet foi escrito diretamente; falta exercitar a skill nesse modo.
9. **Segundo dry-run curto:** após P0/P1, repetir um caso de segurança e comparar o custo com o orçamento.

## Ajustes aplicados em 2026-12-10

- `skills/mistack-investigate/SKILL.md`: fontes externas no orçamento, playbook de vulnerabilidade, branch guard, scanner-first, unidades de orçamento, `status`/`readiness` e passagem explícita de contexto.
- `skills/mistack-investigate/references/packet-template.md`: campo `readiness` e nota sobre `status`.
- `design/packet-contract.md`: `readiness` no frontmatter e distinção entre status e veredito.
- `design/investigate-spec.md`: spec sincronizada com os ajustes.
- Instalação global: `~/.config/opencode/opencode.json` referencia o caminho absoluto de `mistack/skills`; os quatro `SKILL.md` foram encontrados.

## Critério para encerrar a validação

- P0 e P1 aplicados.
- Trigger test mantido em 32/32 ou ambiguidade documentada.
- Um dry-run de segurança reexecutado com fontes externas contabilizadas.
- Instalação global configurada e verificada.
