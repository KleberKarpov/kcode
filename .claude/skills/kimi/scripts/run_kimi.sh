#!/usr/bin/env bash
# ------------------------------------------------------------------
# run_kimi.sh — Runner headless para a API Kimi (Moonshot AI)
#
# Modo padrão: API REST (funciona em qualquer projeto local, sem TTY)
# Modo --cli  : usa a CLI oficial `kimi` (agente com ferramentas)
#
# Exemplos:
#   run_kimi.sh "Explique este erro"
#   run_kimi.sh "Refatore essa função" -m kimi-k2.7-code
#   run_kimi.sh -f src/app.ts -m kimi-k3
#   echo "texto" | run_kimi.sh -
#   run_kimi.sh --cli "Analise o repositório e liste TODOs"
# ------------------------------------------------------------------
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
API_HELPER="$SCRIPT_DIR/kimi_api.py"

# --- Descoberta da chave (mesma precedência do kimi_api.py) ---
KEY_FILE="$HOME/.config/kimi/api_key"
if [ -z "${KIMI_API_KEY:-}" ] && [ -f "$KEY_FILE" ]; then
  KIMI_API_KEY="$(tr -d '[:space:]' < "$KEY_FILE")"
  export KIMI_API_KEY
fi

MODEL="${KIMI_MODEL:-kimi-k3}"
USE_CLI=0
PY_ARGS=()

usage() {
  cat <<'EOF'
Uso:
  run_kimi.sh "<prompt>" [opções]
  run_kimi.sh -f <arquivo> [opções]
  run_kimi.sh - [opções]            # lê prompt do stdin
  run_kimi.sh --cli "<prompt>"      # usa a CLI `kimi` em vez da API

Opções:
  -m, --model <id>     Modelo (padrão: kimi-k3)
  -f, --file <path>    Arquivo com o prompt
      --system <txt>   System prompt
      --json           Saída JSON completa
      --cli            Usa a CLI `kimi` (agente com ferramentas)
  -h, --help           Esta ajuda

Variáveis: KIMI_API_KEY, KIMI_MODEL, KIMI_BASE_URL, KIMI_TIMEOUT
EOF
}

# --- Parse de argumentos ---
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --cli) USE_CLI=1; shift ;;
    -m|--model) MODEL="$2"; PY_ARGS+=(-m "$2"); shift 2 ;;
    -f|--file) PY_ARGS+=(-f "$2"); shift 2 ;;
    --system) PY_ARGS+=(--system "$2"); shift 2 ;;
    --json) PY_ARGS+=(--json); shift ;;
    --base-url) PY_ARGS+=(--base-url "$2"); shift 2 ;;
    --temperature) PY_ARGS+=(--temperature "$2"); shift 2 ;;
    --max-tokens) PY_ARGS+=(--max-tokens "$2"); shift 2 ;;
    --) shift; break ;;
    -) PY_ARGS+=(-); shift ;;
    *) PY_ARGS+=("$1"); shift ;;
  esac
done

if [ ${#PY_ARGS[@]} -eq 0 ]; then
  echo "Erro: nenhum prompt fornecido." >&2
  usage >&2
  exit 1
fi

# --- Modo CLI oficial (agente com ferramentas) ---
if [ "$USE_CLI" -eq 1 ]; then
  KIMI_BIN="$(command -v kimi 2>/dev/null || true)"
  if [ -z "$KIMI_BIN" ] && [ -x "$HOME/.kimi-code/bin/kimi" ]; then
    KIMI_BIN="$HOME/.kimi-code/bin/kimi"
  fi
  if [ -z "$KIMI_BIN" ]; then
    echo "Erro: CLI 'kimi' não encontrada no PATH nem em ~/.kimi-code/bin." >&2
    exit 1
  fi
  PROMPT_TEXT=""
  for a in "${PY_ARGS[@]}"; do
    if [ "$a" = "-" ]; then
      PROMPT_TEXT="$(cat)"
    elif [ -z "$PROMPT_TEXT" ] && [ "${a#-}" = "$a" ]; then
      PROMPT_TEXT="$a"
    fi
  done
  if [ -z "$PROMPT_TEXT" ]; then
    echo "Erro: modo --cli requer um prompt textual." >&2
    exit 1
  fi
  CMD=("$KIMI_BIN" -p "$PROMPT_TEXT" -m "$MODEL" --auto)
  echo "🚀 Kimi CLI ($MODEL) — agente com ferramentas" >&2
  exec "${CMD[@]}"
fi

# --- Modo API REST (padrão) ---
PY="$(command -v python3 || true)"
if [ -z "$PY" ]; then
  echo "Erro: python3 não encontrado no PATH." >&2
  exit 1
fi
if [ ! -f "$API_HELPER" ]; then
  echo "Erro: helper não encontrado em $API_HELPER" >&2
  exit 1
fi
if [ -z "${KIMI_API_KEY:-}" ] && [ ! -f "$HOME/.kimi-code/config.toml" ]; then
  echo "Erro: chave da API Kimi ausente." >&2
  echo "Defina KIMI_API_KEY ou grave a chave em $KEY_FILE" >&2
  exit 1
fi

exec "$PY" "$API_HELPER" "${PY_ARGS[@]}" --model "$MODEL"
