# Integrações multi-ferramenta

`skills/` é a fonte única. Os adaptadores deste diretório e das pastas `.claude/` e `.cursor/` são apenas ponteiros: não duplicam o conteúdo das skills.

## Instaladores

- **Windows:** `integrations/install.ps1` (PowerShell 5.1+).
- **WSL, Linux e macOS:** `integrations/install.sh` (Bash).

Os dois aceitam os mesmos alvos, são idempotentes e não copiam o conteúdo das skills. Mantenha um clone fixo do mistack e atualize com `git pull`; se o caminho do clone mudar, remova os links antigos em `~/.claude/skills/mistack-*` antes de reinstalar e regenere as regras Cursor com `-Force`/`--force`.

## OpenCode

Já funciona sem adaptador:

- `opencode.json` aponta para `./skills`;
- a config global do OpenCode também pode apontar para este repositório;
- o OpenCode ainda descobre `.claude/skills` por compatibilidade. A entrada explícita de `skills/` tem precedência.

## Claude Code

### Neste repositório (projeto)

Os ponteiros versionados em `.claude/skills/<id>/SKILL.md` são carregados quando o Claude Code abre este repositório. Cada ponteiro aponta para `skills/<id>/SKILL.md` com caminho relativo.

### Global (pessoal)

No Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target claude -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target claude
```

Em WSL/Linux/macOS:

```bash
./integrations/install.sh claude --dry-run
./integrations/install.sh claude
```

No Windows o instalador cria junctions; em WSL/Linux/macOS, symlinks. Nenhum dos dois remove diretórios reais existentes: se o destino já existir e não for um link para o canônico, o script avisa e pula. Remova ou ajuste o destino manualmente.

Para testes ou diretório alternativo, use `-ClaudeSkillsPath` no PowerShell ou `--claude-dir` no shell.

## Cursor

### Neste repositório (projeto)

Os ponteiros versionados em `.cursor/rules/<id>.mdc` são carregados quando o Cursor abre este repositório. Cada regra aponta para `skills/<id>/SKILL.md` com caminho relativo.

### Em outro projeto

No Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target cursor -ProjectPath C:\caminho\do\projeto -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target cursor -ProjectPath C:\caminho\do\projeto
```

Em WSL/Linux/macOS:

```bash
./integrations/install.sh cursor --project /caminho/do/projeto --dry-run
./integrations/install.sh cursor --project /caminho/do/projeto
```

As regras geradas apontam para o caminho absoluto do `SKILL.md` canônico. Use `-Force` (Windows) ou `--force` (WSL/Linux/macOS) para substituir um arquivo existente. Para o próprio repositório, use `-SyncPointers` ou `sync`; o instalador recusa usar a raiz deste repositório como destino Cursor para não trocar os ponteiros relativos por absolutos.

## Sincronizar os ponteiros versionados

Depois de alterar `name` ou `description` em `skills/*/SKILL.md`, regenere os ponteiros do repositório.

No Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -SyncPointers -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -SyncPointers
```

Em WSL/Linux/macOS:

```bash
./integrations/install.sh sync --dry-run
./integrations/install.sh sync
```

Os scripts leem `name` e `description` do canônico, preservam os caminhos relativos e gravam UTF-8 sem BOM. Os ponteiros gerados contêm um marcador `mistack-adapter`; sem `-Force`/`--force`, arquivos existentes sem esse marcador não são sobrescritos.

## Validação

`integrations/validate.ps1` (Windows) e `integrations/validate.sh` (WSL/Linux/macOS) verificam os invariantes do repositório sem alterar arquivos:

- frontmatter canônico (`SKILL.md` presente, `name` igual ao diretório e `description` entre aspas simples);
- existência e conteúdo dos ponteiros em `.claude/skills/` e `.cursor/rules/` (marcador, metadados e link para o `SKILL.md` canônico), sem entradas órfãs;
- referências relativas (`references/*.md`, `../mistack-*/SKILL.md`) e links Markdown do `README.md`, `integrations/README.md` e arquivos das skills;
- tabela de skills do `README.md` cobrindo exatamente as skills existentes;
- avisos de formatação: BOM, trailing whitespace, newline final e cercas de código desbalanceadas.

No Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/validate.ps1
```

Em WSL/Linux/macOS:

```bash
./integrations/validate.sh
```

O script não modifica o repositório: sai com código 1 quando há erros e 0 caso contrário. Avisos de formatação são informados sem falhar a validação.

## O que é duplicado

Nada de conteúdo. A duplicação inevitável é apenas o par `name`/`description` exigido pelo frontmatter de cada ferramenta. O corpo de cada adaptador é uma linha de ponteiro para o `SKILL.md` canônico.

## Fallback entre skills

O `mistack-investigate` usa o loader nativo quando disponível e, se ele não existir, não resolver o ID ou devolver um ponteiro, lê os arquivos relativos:

- `../mistack-how/SKILL.md`
- `../mistack-why/SKILL.md`
- `../mistack-teach-me/SKILL.md`

Assim o fluxo funciona em ferramentas com ou sem skill tool.

## Validação rápida

No Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/validate.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -SyncPointers -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target claude -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target cursor -ProjectPath $env:TEMP -DryRun
```

Em WSL/Linux/macOS:

```bash
./integrations/validate.sh
./integrations/install.sh sync --dry-run
./integrations/install.sh claude --dry-run
./integrations/install.sh cursor --project /tmp --dry-run
```

Depois de instalar, abra este repositório no Claude Code ou no Cursor e teste os gatilhos das skills. Em outro projeto, confirme que o caminho absoluto gerado aponta para este repositório.
