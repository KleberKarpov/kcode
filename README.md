# 🚀 kcode

**CLI Agent for development powered by OpenRouter + AI.**

`kcode` is a terminal-based AI coding agent that connects to any LLM via [OpenRouter](https://openrouter.ai/), equipped with tools for surgical file manipulation, shell execution, Git operations, SSH remote control, and site deployment. It includes a **tool approval system** for dangerous operations, **headless/autonomous mode** for IDE subagents, **persistent memory** via `MEMORY.md`, and integrates the [**Reversa**](https://github.com/sandeco/reversa) framework for legacy system reverse engineering.

**v0.4.0** — Headless mode (`kcode run` / `-p`), global Agent Skill, resilient SSE streaming with reasoning tokens, 429 retry/fallback, surgical `replace_in_file`, real-time OpenRouter balance monitoring, paste mode, and per-tool security approvals.

> See [PRD.md](./PRD.md) and [TECHNICAL_OPINION.md](./TECHNICAL_OPINION.md) for product requirements, architectural governance, and security specifications.

---

## 📦 Quick Start

### Prerequisites

- **Node.js >= 18**
- An [OpenRouter](https://openrouter.ai/) API key
- (Optional) SSH key for remote server access

### Installation

```bash
# Clone the repository
git clone https://github.com/KleberKarpov/kcode.git
cd kcode

# Install dependencies
npm install

# Create your .env file
cp .env.example .env
# Then edit .env and add your OPENROUTER_API_KEY
```

### Global Installation (Recommended)

```bash
# Link the binary globally via npm
npm link

# Now you can run kcode from any project directory
kcode
```

### Run (Without Global Install)

```bash
node kcode.js
# or via npm
npm start
```

---

## ⚙️ Configuration

### `.env` Variables

| Variable | Description | Default / Example |
|---|---|---|
| `OPENROUTER_API_KEY` | **Required.** Your OpenRouter API key | `sk-or-v1-...` |
| `KCODE_MODEL` | Default model for conversations | `qwen/qwen-2.5-coder-32b-instruct` |
| `KCODE_MODEL_STRONG` | Strong reasoning model alias (`/model strong`) | `deepseek/deepseek-r1` |
| `KCODE_MODEL_FREE` | Free/fallback model alias (`/model free`) | `deepseek/deepseek-chat:free` |
| `KCODE_MAX_STEPS` | Max consecutive tool iterations per turn | `30` |
| `KCODE_SHOW_BALANCE` | Show balance on startup (`true`/`false`) | `true` |
| `SSH_ALLOWED_HOSTS` | Comma-separated list of allowed SSH hosts | `vps1.example.com,vps2.example.com` |
| `SSH_DEFAULT_USER` | Default SSH username | `deploy` |
| `SSH_KEY_PATH` | Path to SSH private key | `~/.ssh/id_rsa` |
| `DEPLOY_SITES` | JSON config for site deploys | `{"myapp":{"host":"...","cmd":"..."}}` |

#### `DEPLOY_SITES` Format

```json
{
  "myapp": {
    "host": "server.example.com",
    "cmd": "cd /var/www/myapp && git pull && pm2 restart myapp",
    "user": "deploy"
  }
}
```

### Model Management In-CLI

```
/model default    → Use KCODE_MODEL
/model strong     → Use KCODE_MODEL_STRONG (for complex reasoning tasks)
/model free       → Use KCODE_MODEL_FREE (zero-cost / fallback)
/model <name>     → Use any OpenRouter model ID
/model            → Interactive category browser (↑/↓ + Enter)
```

---

## 🛠️ Interactive Commands

When inside `kcode`'s interactive CLI (REPL):

| Command | Description |
|---|---|
| `/help` | Show all available commands |
| `/model [name\|id]` | Switch AI model (interactive browser if no argument) |
| `/skills` | List available skills |
| `/skill [name]` | Activate or deactivate a skill |
| `/reversa` | Launch Reversa framework (reverse engineering) |
| `/files [dir]` | List project files (max 60, skips `node_modules`) |
| `/run <cmd>` | Execute a local shell command |
| `/status` | Show `git status` of current project |
| `/diff` | Show `git diff` |
| `/deploy <site> [env]` | Deploy a site (staging/production) |
| `/scan <file>` | Analyze a file for security issues |
| `/balance` | Check real OpenRouter account balance and key usage |
| `/paste` | Safe multi-line mode for pasting large text blocks (with debounce) |
| `/memory [text]` | View or add persistent rules to `MEMORY.md` |
| `/clear` | Clear session history |
| `/exit` | Exit `kcode` (also accepts bare `exit` / `quit`) |

**Conversation:** Just type normally — `kcode` streams responses in real time, renders reasoning tokens (`<thought>` / `reasoning`) for models like DeepSeek R1 and QwQ, and automatically retries/falls back on HTTP 429 rate limits.

### `/balance` — Real-Time Account Balance

The `/balance` command (and `kcode --balance`) fetches live data from **two** OpenRouter API endpoints:

- **`/api/v1/credits`** — Account-level balance: total credits purchased, total consumed across all keys, and remaining balance with percentage.
- **`/api/v1/key`** — Per-key usage: all-time, daily, weekly, and monthly spend breakdowns, plus credit limit audit.

The remaining balance is color-coded: 🟢 green (`>$5`), 🟡 yellow (`>$1`), 🔴 red (`<$1`).

To disable balance display on startup (e.g. for screen sharing), add to your `.env`:

```env
KCODE_SHOW_BALANCE=false
```

### `/paste` — Paste Mode

For pasting large blocks of text (code, logs, stack traces) safely into the terminal:

1. Type `/paste` to enter paste mode
2. Paste your text freely (multi-line supported with paste debounce)
3. Type `EOF` on a line by itself and press Enter to finish
4. `kcode` saves the pasted content to `~/.kcode/pastes/` and sends it to the AI

### `/memory` — Persistent Project Memory

Rules and preferences that persist across sessions:

```bash
/memory                           # View current rules
/memory Always use TypeScript     # Add a persistent rule
```

Rules are stored in `MEMORY.md` in the current directory and automatically injected into every AI conversation as system context.

---

## ⚡ Headless Mode & Global Agent Skill

`kcode` is distributed as a global [Agent Skill](https://agentskills.io/) available to **Claude Code**, **Google Antigravity**, **Cursor**, **Codex**, and other compatible agents, enabling non-interactive execution without TTY blocking.

### Canonical Directory Structure

- **Claude Code**: `~/.claude/skills/kcode/`
- **Google Antigravity**: `~/.gemini/antigravity/skills/kcode/` (and `~/.gemini/config/skills/kcode/`)
- **Agent Skills Open Standard**: `~/.agents/skills/kcode/`

### Non-Interactive / Headless CLI Usage

```bash
# Safe read-only mode (modifying tools blocked without --yes)
kcode run "Review codebase for memory leaks"

# Autonomous execution with tool approval enabled
kcode run "Refactor the authentication flow in src/auth.js" --yes

# Quick print shortcut with specific OpenRouter model
kcode -p "Generate TypeScript interface for this JSON" -m mistralai/codestral-2501

# Custom step limit and quiet output (no thoughts/tool logs)
kcode run "Audit src/api.js" -q --max-steps 15 --no-history

# Check real OpenRouter balance & key credit limit
kcode --balance

# Invoke via skill wrapper
~/.agents/skills/kcode/scripts/run_kcode.sh "<prompt>" [options]
```

**Headless Flags:**
- `-m, --model <model>` — OpenRouter model ID
- `-s, --skill <name>` — Activate a skill before running
- `-y, --yes` — Auto-approve state-modifying tools
- `--max-steps <n>` — Max tool iterations (default: `30` or `KCODE_MAX_STEPS`)
- `--no-history` — Do not persist conversation to project history
- `-q, --quiet` — Suppress reasoning thoughts and tool logs
- `--version`, `-v` / `--help`, `-h` — Print version or help

---

## 🧩 Architecture

```
kcode/
├── kcode.js                 # Main CLI entry point (v0.4.0)
├── package.json             # Project manifest & dependencies
├── PRD.md                   # Product Requirements Document (v0.4.0)
├── TECHNICAL_OPINION.md     # Architecture, Security & Governance Opinion
├── src/
│   ├── agent.js             # AI agent controller, resilient SSE parser & 12 tools
│   ├── skills.js            # Skill loading (skills/, .claude/skills/, .agents/skills/)
│   └── tools/
│       ├── files.js         # File tools: read, replace_in_file, write, list, find, patch
│       ├── shell.js         # Shell tools: run_cmd (with regex guardrails), git_status, git_diff
│       └── ssh.js           # SSH tools: ssh_exec, deploy_site, tail_logs
├── skills/                  # Built-in CLI skills
├── .claude/skills/          # Agent Skills for Claude Code
└── .agents/skills/          # Agent Skills for Antigravity / Open Standard
```

### Core Components

#### `src/agent.js`
- Resilient SSE line-buffered parser with continuous `TextDecoder` streaming
- Support for reasoning/thinking tokens (`delta.reasoning`, `delta.thought`)
- Automatic retry/fallback on HTTP 429 rate limits and fallback for models without tool-calling
- Sanitization of tool-call history and assistant schemas (`content: null` when `tool_calls` present)
- **12 built-in tools** across File, Shell, and SSH categories

#### `src/skills.js`
- Loads `SKILL.md` files from `skills/`, `.claude/skills/`, and `.agents/skills/`
- Injects activated skill instructions into the system prompt

#### Built-in Tool Categories (12 Tools)

**File Tools (`src/tools/files.js`):**
| Tool | Purpose |
|---|---|
| `read_file` | Read file contents with line numbers and `start_line` / `end_line` pagination |
| `replace_in_file` | Surgical exact-match replacement with uniqueness check and `.kcode.bak` backup |
| `write_file` | Create/overwrite file (creates `.kcode.bak` backup) |
| `list_files` | List directory tree (skips `node_modules`, `.git`, `dist`, `.next`, `__pycache__`) |
| `find_in_repo` | Search text across repo via sanitized `grep` |
| `apply_patch` | Apply unified diff patch to a file |

**Shell Tools (`src/tools/shell.js`):**
| Tool | Purpose |
|---|---|
| `run_cmd` | Execute local shell command (blocks destructive patterns like `sudo`, `rm -rf`, `git reset --hard`) |
| `git_status` | Show `git status --short` |
| `git_diff` | Show `git diff` |

**SSH Tools (`src/tools/ssh.js`):**
| Tool | Purpose |
|---|---|
| `ssh_exec` | Run command on remote server via SSH (enforces `SSH_ALLOWED_HOSTS`) |
| `deploy_site` | Deploy a predefined `DEPLOY_SITES` configuration (explicit `y/N` confirmation) |
| `tail_logs` | View remote service logs safely (`journalctl` / `/var/log`) |

---

## 🔌 Skills System

### kcode CLI Skills

Located in `skills/` (and detected from `.claude/skills/` and `.agents/skills/`). To activate in REPL:

```
/skills           # List all skills
/skill <name>     # Activate a skill
/skill            # Deactivate current skill
```

**Available Skills:**

| Skill | Description | Origin / License |
|---|---|---|
| `kcode` | Global headless wrapper skill for external IDEs & agents | Built-in (MIT) |
| `reversa` | Legacy system reverse engineering framework (11 specialized agents) | [Sandeco / Reversa](https://github.com/sandeco/reversa) (MIT) |
| `kimi` | External LLM runner for Kimi / Moonshot (`KIMI_API_KEY`) | Built-in (MIT) |
| `gemini-frontend-design` | Polished web UI/UX design guidelines & aesthetics | [Google Gemini Demolab](https://github.com/google-gemini/demolab/tree/main/skills/gemini-frontend-design) (Apache-2.0) |
| `deep-research` | Multi-agent deep research workflow & evidence synthesis | [Google Gemini Demolab](https://github.com/google-gemini/demolab/tree/main/skills/deep-research) (Apache-2.0) |
| `karpathy-guidelines` | Behavioral guidelines to reduce common LLM coding mistakes | Andrej Karpathy principles (MIT) |
| `security-analyzer` | Static security analysis of JavaScript files | Built-in |
| `skill-creator` | Meta-skill for creating new skills | Built-in |
| `vercel-react-best-practices` | Vercel + React performance & architecture guidelines | Vercel Engineering |
| `remotion-best-practices` | Guidelines for Remotion programmatic video creation | Remotion |
| `web-design-guidelines` | UI/UX & accessibility best practices | Community |
| `frontend-design` | Frontend design patterns | Community |
| `azure-ai` / `azure-deploy` / `azure-prepare` | Microsoft Azure AI services & deployment workflows | Microsoft Azure |
| `cro` / `onboarding` / `prd-next` | Conversion optimization, onboarding, and PRDs | Community |
| `deploy` / `find-skills` / `guide-tour` / `image-to-svg` / `soultrace` | Deployment, discovery, tours, SVG, and analysis utilities | Community |

### Reversa Framework Agents (`.claude/skills/` & `.agents/skills/`)

The [**Reversa**](https://sandeco.github.io/reversa/) framework created by **Sandeco Macedo** ([Site](https://sandeco.com.br) · [Canal do Sandeco](https://www.youtube.com/@canalsandeco) · [GitHub](https://github.com/sandeco/reversa)) is integrated via 11 specialized agents following the [Agent Skills spec](https://agentskills.io/):

| Agent | Role |
|---|---|
| `reversa` | Master orchestrator |
| `reversa-scout` | Project mapping & structure analysis |
| `reversa-detective` | Git archaeology & business rules extraction |
| `reversa-architect` | C4 diagrams, architecture, ERD |
| `reversa-writer` | SDD specifications, OpenAPI docs |
| `reversa-reviewer` | Cross-review, confidence scoring |
| `reversa-visor` | UI/screen analysis |
| `reversa-data-master` | Database analysis |
| `reversa-design-system` | Design tokens extraction |
| `reversa-reconstructor` | System reconstruction planning |
| `reversa-agents-help` | Agent directory & routing guide |

Usage:
```
/reversa          # Start from scratch or resume
/reversa <agent>  # Invoke a specific agent
```

All Reversa outputs go to `.reversa/` and `_reversa_sdd/` — never modifying existing legacy project files.

---

## 🛡️ Security Guardrails

`kcode` implements defense-in-depth safety measures:

- **Default Read-Only in Headless Mode** — Modifying tools (`write_file`, `replace_in_file`, `apply_patch`, `run_cmd`, `ssh_exec`, `deploy_site`) are blocked unless `--yes` / `-y` is explicitly passed.
- **Interactive Tool Approval** — Dangerous tools require explicit `y/N` confirmation before execution in REPL mode.
- **Shell Guardrails** — Destructive patterns (`rm -rf`, `sudo`, `mkfs`, `dd`, `chmod 777`, `git reset --hard`, `git push --force`, fork bombs) are blocked via regex.
- **SSH Host Whitelist & Sanitization** — Only hosts listed in `SSH_ALLOWED_HOSTS` can be accessed; service names in `tail_logs` are strictly sanitized.
- **Production Deploy Confirmation** — `deploy_site` requires explicit `y/N` prompt.
- **Automatic File Backups** — `write_file` and `replace_in_file` always create `.kcode.bak` before overwriting.
- **Secret Protection** — `.env` is strictly ignored in `.gitignore`; zero hardcoded credentials.
- **Paste Mode** — `/paste` isolates multi-line input from shell injection.

---

## 📁 Session & Data

| Path | Purpose |
|---|---|
| `~/.kcode/history/<project>.json` | Conversation history (last 40 messages) |
| `~/.kcode/pastes/` | Saved paste mode inputs |
| `./MEMORY.md` | Project-level persistent rules (per directory) |

---

## 🏗️ Building Custom Skills

Create a folder in `skills/` with a `SKILL.md`:

```
skills/my-skill/
└── SKILL.md
```

```markdown
---
name: my-skill
description: What this skill does
---

# My Skill

Instructions for the AI when this skill is active.
```

Activate with `/skill my-skill` in the CLI, or generate one using `/skill skill-creator`.

---

## 🙏 Credits & Third-Party Attributions

`kcode` stands on the shoulders of open-source projects and community contributions:

- **Reversa Framework** — Created by **Sandeco Macedo** ([Canal do Sandeco](https://www.youtube.com/@canalsandeco) · [sandeco.com.br](https://sandeco.com.br) · [Official Docs](https://sandeco.github.io/reversa/) · [GitHub](https://github.com/sandeco/reversa) · [arXiv Paper](https://arxiv.org/abs/2605.18684)). Integrated for spec-driven legacy reverse engineering (MIT License).
- **Google Gemini Demolab Skills** — `gemini-frontend-design` and `deep-research` from [google-gemini/demolab](https://github.com/google-gemini/demolab) (Apache-2.0 License).
- **Agent Skills Open Standard** — Specification by [agentskills.io](https://agentskills.io/).
- **Community Skills** — `karpathy-guidelines` (inspired by Andrej Karpathy, MIT), `vercel-react-best-practices` (Vercel), `remotion-best-practices` (Remotion), and Azure Cloud skills (Microsoft).

---

## 👤 Author

**Kleber Karpov** — [GitHub](https://github.com/KleberKarpov/kcode)

## 📄 License

MIT (with third-party skills retaining their respective Apache-2.0 / MIT licenses as noted above).
