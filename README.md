# mistack

Biblioteca de skills para investigar, planejar e executar mudanças em código com evidências rastreáveis. Funciona com OpenCode, Claude Code e Cursor a partir de uma única fonte: `skills/`.

As instruções das skills são em inglês; os relatórios gerados usam português do Brasil por padrão.

## Skills

| Skill | Quando usar | Saída |
|---|---|---|
| [`mistack-how`](skills/mistack-how/SKILL.md) | Entender o comportamento atual de um fluxo, com âncoras `path:line`. | Relatório de fluxo |
| [`mistack-why`](skills/mistack-why/SKILL.md) | Reconstruir racional, restrições e trade-offs de uma decisão. | Dossiê de decisão |
| [`mistack-teach-me`](skills/mistack-teach-me/SKILL.md) | Explicação em camadas para quem conhece a linguagem mas não o código. | Aula ou resumo executivo |
| [`mistack-investigate`](skills/mistack-investigate/SKILL.md) | Produzir contexto estruturado para planejar uma mudança. | `.mistack/investigations/<slug>.md` |
| [`mistack-plan`](skills/mistack-plan/SKILL.md) | Transformar um Investigation Packet em plano de implementação. | `.mistack/plans/<slug>.md` |
| [`mistack-implement`](skills/mistack-implement/SKILL.md) | Executar um plano aprovado, com gates de segurança. | `.mistack/implementations/<slug>.md` |

As skills standalone (`mistack-how`, `mistack-why`, `mistack-teach-me`) e o `mistack-investigate` aceitam `quick`, `standard` (padrão) e `deep`. O `mistack-plan` herda o modo do Packet; o `mistack-implement` herda o modo do plano.

## Fluxo

- Para perguntas isoladas, use `mistack-how`, `mistack-why` ou `mistack-teach-me`.
- Para uma mudança, o fluxo completo é: `mistack-investigate` → Packet → `mistack-plan` → plano aprovado → `mistack-implement`.
- `mistack-plan` exige um Packet existente e não reinvestiga; ele define a estratégia de verificação por mudança (criar/estender teste com `test-first` opcional, usar existentes ou dispensar teste automatizado com justificativa e evidência alternativa).
- `mistack-implement` exige plano com `status: approved`, executa a estratégia de teste aprovada seguindo `skills/mistack-implement/references/testing-playbook.md`, preserva alterações locais com stash autorizado e não faz commit ou push por padrão.
- Em `mistack-investigate`, subjects `bug`/`symptom` em `standard`/`deep` executam o playbook interno de repro (`skills/mistack-investigate/references/bug-reproduction.md`) em cópia temporária isolada para verificar se o bug existe; `quick` registra a verificação dinâmica como fora do orçamento.
- Artefatos em `.mistack/` são locais e ignorados pelo Git.

## Instalação

Mantenha um único clone do mistack em um caminho fixo, por exemplo `~/tools/mistack` no WSL/Linux ou `C:\tools\mistack` no Windows, e atualize com `git pull`. Os adaptadores apontam para esse clone; não é necessário copiá-lo para cada projeto. Se o clone mudar de caminho, remova os links antigos em `~/.claude/skills/mistack-*` e execute o instalador novamente.

Requisitos: Git para clonar o repositório. No Windows, PowerShell 5.1+ para `integrations/install.ps1`; em WSL, Linux ou macOS, Bash para `integrations/install.sh`. As skills são arquivos Markdown e não têm dependências de runtime.

Os exemplos mostram Windows (`powershell`/`install.ps1`) e WSL/Linux/macOS (`./integrations/install.sh`) quando os comandos diferem. Execute a partir da raiz do repositório. Os comandos equivalentes também estão em [Integrações e instalador](integrations/README.md).

### OpenCode

O `opencode.json` já aponta para `./skills`. Abra este repositório no OpenCode para carregar as skills.

Para uso global, aponte a chave `skills` da configuração global do OpenCode para o diretório `skills/` deste repositório.

### Claude Code

Neste repositório, os ponteiros em `.claude/skills/` são carregados ao abrir o projeto.

Para instalar globalmente em `~/.claude/skills`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target claude -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target claude
```

No Windows o instalador cria junctions; em WSL/Linux/macOS, symlinks. Ele não remove diretórios reais existentes.

Em WSL/Linux/macOS:

```bash
./integrations/install.sh claude --dry-run
./integrations/install.sh claude
```

### Cursor

Neste repositório, as regras em `.cursor/rules/` são carregadas ao abrir o projeto.

Para gerar regras em outro projeto:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target cursor -ProjectPath C:\caminho\do\projeto -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -Target cursor -ProjectPath C:\caminho\do\projeto
```

As regras geradas apontam para o caminho absoluto desta biblioteca. Use `-Force` (Windows) ou `--force` (WSL/Linux/macOS) para substituir arquivos existentes. O instalador recusa usar a raiz deste repositório como destino Cursor; para este repositório, use os ponteiros versionados.

Em WSL/Linux/macOS:

```bash
./integrations/install.sh cursor --project /caminho/do/projeto --dry-run
./integrations/install.sh cursor --project /caminho/do/projeto
```

## Estrutura

```text
skills/              fonte canônica; edite somente aqui
.claude/skills/      ponteiros relativos para Claude Code
.cursor/rules/       ponteiros relativos para Cursor
integrations/        instalador, validador e instruções de integração
opencode.json        descoberta do OpenCode
```

Os adaptadores não duplicam o conteúdo das skills. Eles contêm apenas os metadados exigidos por cada ferramenta (`name`/`description`) e um ponteiro para o `SKILL.md` canônico.

## Convenções

- Evidências usam `[F]` para fato verificado, `[I]` para inferência, `[H]` para hipótese e `[?]` para desconhecido.
- Comentários são pistas, nunca fatos isolados. Documentação é evidência de intenção, não verdade absoluta.
- O frontmatter canônico usa `name` igual ao ID do diretório e `description` entre aspas simples.
- O idioma das instruções é inglês; a saída padrão dos relatórios é português do Brasil.

## Manutenção

Edite apenas `skills/`. Os arquivos em `.claude/skills/` e `.cursor/rules/` são gerados e não devem ser editados manualmente.

Após alterar `name` ou `description` em uma skill, sincronize os ponteiros:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -SyncPointers -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/install.ps1 -SyncPointers
```

Em WSL/Linux/macOS:

```bash
./integrations/install.sh sync --dry-run
./integrations/install.sh sync
```

O sincronizador lê o frontmatter canônico, preserva os caminhos relativos e grava UTF-8 sem BOM.

Antes do commit, valide os invariantes do repositório (frontmatter, ponteiros, referências/links, tabela do README e avisos de formatação):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/validate.ps1
```

Em WSL/Linux/macOS:

```bash
./integrations/validate.sh
```

O validador não altera arquivos: sai com código 1 se houver erros e 0 caso contrário; avisos de formatação não bloqueiam.

## Documentação

- [Integrações e instalador](integrations/README.md)
