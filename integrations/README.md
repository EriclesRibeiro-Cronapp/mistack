# Integracoes multi-ferramenta

`skills/` e a fonte unica. Os adaptadores deste diretorio e das pastas `.claude/` e `.cursor/` sao apenas ponteiros: nao duplicam o conteudo das skills.

> Exemplos usam `powershell` (Windows PowerShell 5.1). Em PowerShell 7/Linux/macOS, troque por `pwsh`.

## OpenCode

Ja funciona sem adaptador:

- `opencode.json` aponta para `./skills`;
- a config global do OpenCode tambem pode apontar para este repositorio;
- o OpenCode ainda descobre `.claude/skills` por compatibilidade. A entrada explicita de `skills/` tem precedencia.

## Claude Code

### Neste repositorio (projeto)

Os ponteiros versionados em `.claude/skills/<id>/SKILL.md` sao carregados quando o Claude Code abre este repositorio. Cada ponteiro aponta para `skills/<id>/SKILL.md` com caminho relativo.

### Global (pessoal)

Para carregar as skills em qualquer projeto:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target claude -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target claude
```

No Windows isso cria junctions em `%USERPROFILE%\.claude\skills`; em Linux/macOS, symlinks. O script nao remove diretorios reais existentes: se o destino ja existir e nao for um link para o canonico, ele avisa e pula. Remova ou ajuste o destino manualmente.

## Cursor

### Neste repositorio (projeto)

Os ponteiros versionados em `.cursor/rules/<id>.mdc` sao carregados quando o Cursor abre este repositorio. Cada regra aponta para `skills/<id>/SKILL.md` com caminho relativo.

### Em outro projeto

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target cursor -ProjectPath C:\caminho\do\projeto -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target cursor -ProjectPath C:\caminho\do\projeto
```

Isso gera `.cursor/rules/<id>.mdc` com o caminho absoluto do `SKILL.md` canonico. Use `-Force` para substituir um arquivo existente. Para o proprio repositorio, use `-SyncPointers` (abaixo), que mantem caminhos relativos; o instalador recusa `ProjectPath` igual a raiz deste repositorio para nao trocar os ponteiros relativos por absolutos.

## Sincronizar os ponteiros versionados

Depois de alterar `name` ou `description` em `skills/*/SKILL.md`, regenere os ponteiros do repositorio:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -SyncPointers -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -SyncPointers
```

O script le `name` e `description` do canonico, preserva os caminhos relativos e grava UTF-8 sem BOM. Os ponteiros gerados contem um marcador `mistack-adapter`; sem `-Force`, arquivos existentes sem esse marcador nao sao sobrescritos.

## O que e duplicado

Nada de conteudo. A duplicacao inevitavel e apenas o par `name`/`description` exigido pelo frontmatter de cada ferramenta. O corpo de cada adaptador e uma linha de ponteiro para o `SKILL.md` canonico.

## Fallback entre skills

O `mistack-investigate` usa o loader nativo quando disponivel e, se ele nao existir, nao resolver o ID ou devolver um ponteiro, le os arquivos relativos:

- `../mistack-how/SKILL.md`
- `../mistack-why/SKILL.md`
- `../mistack-teach-me/SKILL.md`

Assim o fluxo funciona em ferramentas com ou sem skill tool.

## Validacao rapida

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -SyncPointers -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target claude -ClaudeSkillsPath "$env:TEMP\mistack-claude" -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target cursor -ProjectPath "$env:TEMP\mistack-cursor" -DryRun
```

Depois de instalar, abra este repositorio no Claude Code ou no Cursor e teste os gatilhos das skills. Em outro projeto, confirme que o caminho absoluto gerado aponta para este repositorio.
