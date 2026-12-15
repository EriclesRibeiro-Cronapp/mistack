# Auditoria Multi-Ferramenta — Pacote mistack

Data: 2026-12-14
Escopo: estrutura versionada, seis skills canônicas, adaptadores Claude Code/Cursor/OpenCode, instalador e documentação de design.
Método: leitura do repositório, validação de frontmatter YAML, links relativos, UTF-8/BOM, carregamento no OpenCode e testes de instalação em diretórios temporários.

## Veredito

- Nenhum P0.
- Dois P1 e dois P2 corrigidos nesta rodada.
- Documentação histórica alinhada ou marcada como histórica.
- O padrão adotado é **fonte única em `skills/` + adaptadores finos**, sem duplicação de conteúdo.
- O `opencode.json` continua versionado por decisão explícita: é um adaptador de descoberta do OpenCode, não conteúdo de skill.

## Estrutura

| Área | Conteúdo |
|---|---|
| `skills/` | 6 `SKILL.md` + 4 arquivos em `references/` |
| `.claude/skills/` | 6 ponteiros relativos |
| `.cursor/rules/` | 6 regras `.mdc` relativas |
| `integrations/` | `install.ps1` + `README.md` |
| `design/` | specs, contratos, decisões e auditorias |
| `opencode.json` | descoberta do OpenCode |
| `README.md` | visão geral, instalação, catálogo e manutenção |
| `.gitignore` | exclui `.mistack/`, `.obsidian/` e settings locais |

As seis junctions globais do Claude ficam em `~/.claude/skills`, fora do repositório.

## Achados e correções

| # | Sev. | Achado | Correção | Status |
|---|---|---|---|---|
| 1 | P1 | `name` das skills era nome de exibição (`How`, `Teach Me`), fora do padrão Agent Skills de nome lowercase-hyphenated igual ao diretório. | Os seis `name` viraram `mistack-how`, `mistack-implement`, `mistack-investigate`, `mistack-plan`, `mistack-teach-me` e `mistack-why`. O título de exibição permanece no H1. `-SyncPointers` regenerou os ponteiros Claude; os `.mdc` do Cursor foram ressincronizados. | Corrigido |
| 2 | P1 | `mistack-investigate` mandava Packet fresco ao passo 10 e depois ao 11, que regravava o arquivo, contrariando o contrato de reutilizar e retornar. | Passo 2 agora vai ao passo 12; passo 11 grava somente Packet novo ou atualizado; failure mode proíbe regravar Packet fresco. Spec sincronizada. | Corrigido |
| 3 | P2 | Gate de `change_risk: high` com Packet `quick` estava nas pré-condições do `plan`, antes de `change_risk` ser classificado no passo 6. | Gate movido para o passo 6 do `SKILL.md` e para o passo 7 da spec; failure mode atualizado. | Corrigido |
| 4 | P2 | Spec do `investigate` dizia “sub-skill indisponível: parar”, contradizendo o fallback de ler o `SKILL.md` relativo. | Bullet atualizado para tentar o relativo primeiro e parar somente se o arquivo não existir. | Corrigido |
| 5 | P3 | Specs de `how`/`why` ainda diziam “proposta para revisão”; `packet-contract` mantinha TBDs; auditoria antiga falava em 5 skills. | Status e descrições sincronizados; TBDs do contrato marcados como resolvidos; auditoria de 2026-12-11 marcada como histórica. | Corrigido |
| 6 | P3 | Sem adaptador Codex/Gemini; testes reais de gatilho, execução completa da `implement` e instalador em macOS pendentes. WSL/Linux já validado com `install.sh`. | Mantido como backlog explícito; não bloqueia OpenCode, Claude Code local ou Cursor. | Backlog |

## Padrão adotado

- **Canônico:** `skills/<id>/SKILL.md`; `name` = `<id>` lowercase-hyphenated; descrição entre aspas simples; referências relativas ao diretório da skill.
- **OpenCode:** `opencode.json` com `"skills": ["./skills"]`; a configuração explícita garante o carregamento do canônico mesmo com `.claude/skills` presente.
- **Claude Code:** `.claude/skills/<id>/SKILL.md` são ponteiros relativos; instalação global por junctions/symlinks via `install.ps1 -Target claude`.
- **Cursor:** `.cursor/rules/<id>.mdc` são ponteiros relativos com `alwaysApply: false`; `install.ps1 -Target cursor -ProjectPath` gera regras para outro projeto.
- **Sem duplicação:** apenas `name`/`description` aparecem nos adaptadores; `-SyncPointers` sincroniza a partir do canônico.
- **Fallback:** `mistack-investigate` usa o loader nativo quando resolve o canônico e, caso contrário, lê `../mistack-<id>/SKILL.md`.

## Validação executada

- 6 skills canônicas, 6 ponteiros Claude e 6 regras Cursor.
- YAML válido em todos os frontmatters; `name` canônico igual ao diretório; descrições dos adaptadores iguais ao canônico.
- Links relativos resolvidos; arquivos em UTF-8 sem BOM.
- `opencode.json` válido e carregando o canônico.
- Cláusulas de comentários como pista e documentação não absoluta presentes nas seis skills e no contrato do Packet.
- Nenhuma menção a Batik dentro de `skills/`.
- Instalação Claude global existente e idempotente; instalação Cursor testada em projeto temporário.
- `.mistack/` e `.obsidian/` ignorados; nenhum artefato de teste versionado.

## Pendências de validação

- Teste de gatilho real no Claude Code e no Cursor.
- Execução completa da `mistack-implement` com plano aprovado.
- Dry-run do `mistack-teach-me` em `summary` com Packet real.
- Teste do instalador em macOS; WSL/Linux já validado com `install.sh`.
