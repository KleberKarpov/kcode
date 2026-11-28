---
name: kimi
description: Chama a API externa Kimi/Moonshot (kimi-k3, kimi-k2.7-code, kimi-k2.6) de forma headless a partir de qualquer projeto local, IDE ou agente. Use para delegar análise de código, refatoração, revisão, geração de testes e consultas a um LLM de contexto 1M — sem TTY e sem depender da CLI oficial. Funciona em Kcode, Claude Code, Antigravity, TRAE, Codex e Cursor.
license: MIT
compatibility: Kcode, Claude Code, Antigravity, TRAE, Codex, Cursor, Windsurf e qualquer agente compatível com Agent Skills.
metadata:
  author: Kleber Karpov
  version: "1.0.0"
  provider: moonshot-ai
  default_model: kimi-k3
  api_base: https://api.moonshot.ai/v1
---

# Kimi API Skill

Skill dedicada para executar chamadas **headless** à API externa **Kimi (Moonshot AI)** a partir de qualquer projeto local, IDE ou agente — sem abrir TTY, sem travar em prompt interativo e sem depender da CLI oficial.

---

## ⚡ Uso Rápido

```bash
# Prompt direto
~/.agents/skills/kimi/scripts/run_kimi.sh "Explique este stack trace"

# Modelo específico
~/.agents/skills/kimi/scripts/run_kimi.sh "Refatore esta função" -m kimi-k2.7-code

# Prompt vindo de arquivo (código, diff, log)
~/.agents/skills/kimi/scripts/run_kimi.sh -f src/app.ts -m kimi-k3

# Prompt via stdin / pipe
git diff | ~/.agents/skills/kimi/scripts/run_kimi.sh -m "Resuma este diff em bullets"

# Saída JSON completa (usage, tokens, finish_reason)
~/.agents/skills/kimi/scripts/run_kimi.sh "Teste" --json
```

O caminho relativo também funciona: `scripts/run_kimi.sh "..."` a partir da raiz da skill.

---

## 🔑 Configuração da Chave (obrigatória, 1× só)

Execute **uma vez** o setup:

```bash
~/.agents/skills/kimi/scripts/setup.sh
```

Sem argumento, ele usa `$KIMI_API_KEY`. Para informar a chave diretamente:

```bash
~/.agents/skills/kimi/scripts/setup.sh "sk-SUA_CHAVE_AQUI"
```

O script grava a chave em `~/.config/kimi/api_key` com permissão `600` e **sincroniza** automaticamente com `~/.kimi-code/config.toml` (CLI oficial).

Outros comandos:

```bash
~/.agents/skills/kimi/scripts/setup.sh --show    # status (chave mascarada)
~/.agents/skills/kimi/scripts/setup.sh --clear   # remove a chave
```

### Ordem de precedência da chave

| # | Origem |
|---|---|
| 1 | `--api-key <key>` (flag) |
| 2 | `$KIMI_API_KEY` |
| 3 | `$MOONSHOT_API_KEY` |
| 4 | `~/.config/kimi/api_key` |
| 5 | `api_key = "..."` em `~/.kimi-code/config.toml` |

> Nenhuma chave fica hardcoded nos scripts. Sempre leia do arquivo ou do ambiente.

---

## 🧠 Modelos Disponíveis

| Modelo | Contexto | Uso recomendado |
|---|---|---|
| `kimi-k3` *(padrão)* | 1.048.576 | Análise de repositórios inteiros, arquitetura, tarefas longas |
| `kimi-k2.7-code` | 262.144 | Código: refatoração, geração, revisão |
| `kimi-k2.7-code-highspeed` | 262.144 | Código com baixa latência |
| `kimi-k2.6` | 262.144 | Consultas gerais |

Defina o padrão de projeto:

```bash
export KIMI_MODEL=kimi-k2.7-code
```

---

## ⚙️ Variáveis de Ambiente

| Variável | Padrão | Descrição |
|---|---|---|
| `KIMI_API_KEY` | — | Chave da API (precedência 2) |
| `MOONSHOT_API_KEY` | — | Alias aceito (precedência 3) |
| `KIMI_MODEL` | `kimi-k3` | Modelo padrão |
| `KIMI_BASE_URL` | `https://api.moonshot.ai/v1` | Endpoint (⚠ `.ai`, não `.cn`) |
| `KIMI_TIMEOUT` | `300` | Timeout em segundos |

---

## 🛠️ Flags do `run_kimi.sh`

| Flag | Descrição |
|---|---|
| `-m, --model <id>` | Modelo a usar |
| `-f, --file <path>` | Lê o prompt de um arquivo (`-` = stdin) |
| `--system <txt>` | System prompt customizado |
| `--json` | Retorna o JSON bruto da API |
| `--temperature <float>` | Temperatura (padrão `0.3`) |
| `--max-tokens <int>` | Limite de tokens na resposta |
| `--base-url <url>` | Sobrescreve o endpoint |
| `--cli` | Usa a **CLI oficial** `kimi` (agente com ferramentas e `--auto`) |
| `-h, --help` | Ajuda |

### Dois modos de execução

- **API REST** (padrão) — `kimi_api.py`: uma chamada, uma resposta. Ideal para delegar análise, revisão e geração. **Não** mexe em arquivos.
- **CLI `--cli`** — `kimi -p "<prompt>" -m <model> --auto`: agente completo com ferramentas (read/write/shell). Use quando precisar que o Kimi **aja** no repositório.

---

## 📁 Estrutura da Skill

```
kimi/
├── SKILL.md
└── scripts/
    ├── run_kimi.sh    # wrapper principal (API REST ou --cli)
    ├── kimi_api.py    # cliente HTTP JSON-safe da API Kimi
    └── setup.sh       # configuração/sincronização da chave
```

---

## 🤖 Integração por Ambiente

A skill é idêntica em todos os caminhos — instale em quantos precisar:

| Ambiente | Caminho |
|---|---|
| **Kcode** (global) | `~/kcode/skills/kimi/` |
| **Agent Skills** (padrão aberto) | `~/.agents/skills/kimi/` |
| **Claude Code** | `~/.claude/skills/kimi/` |
| **Antigravity** | `~/.gemini/config/skills/kimi/` e `~/.gemini/antigravity/skills/kimi/` |
| **Codex** | `~/.codex/skills/kimi/` |
| **TRAE** | `~/.trae/skills/kimi/` |

Nos projetos locais, use `<projeto>/skills/kimi/` ou `<projeto>/.agents/skills/kimi/`.

---

## 📋 Diretrizes para o Agente

1. **Verifique a chave antes de chamar** — rode `setup.sh --show`. Se ausente, peça a chave ao usuário; nunca invente.
2. **Prefira `-f` ou stdin** para código/diff/logs longos, em vez de concatenar no argumento.
3. **Use `kimi-k3`** para contexto grande (repo inteiro) e `kimi-k2.7-code` para tarefas cirúrgicas de código.
4. **Não use `--cli` por padrão** — só quando a tarefa exigir que o Kimi modifique arquivos ou rode comandos.
5. **Capture `stdout` e `stderr`** e apresente a resposta ao usuário de forma limpa.
6. **Trate os códigos de saída**: `2`=prompt vazio, `3`=sem chave, `4`=erro HTTP, `5`=erro de rede, `6`=timeout.

---

## 🩺 Diagnóstico

```bash
# Chave configurada?
~/.agents/skills/kimi/scripts/setup.sh --show

# Conectividade + modelo
~/.agents/skills/kimi/scripts/run_kimi.sh "Responda apenas: OK"

# Ver a resposta HTTP crua em caso de erro
~/.agents/skills/kimi/scripts/run_kimi.sh "ping" --json
```

| Sintoma | Causa provável | Correção |
|---|---|---|
| `Erro HTTP 401` | Chave inválida/revogada | Reconfigurar com `setup.sh "sk-..."` |
| `Erro HTTP 404` | Endpoint `.cn` em vez de `.ai` | `export KIMI_BASE_URL=https://api.moonshot.ai/v1` |
| `sem chave` (exit 3) | Nada configurado | Rodar `setup.sh` |
| Trava sem resposta | `--cli` sem `--auto` | Já tratado; use o modo API REST |
