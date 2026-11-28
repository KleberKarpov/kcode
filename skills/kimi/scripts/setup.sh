#!/usr/bin/env bash
# Configura a chave da API Kimi para a skill `kimi` (e para a CLI oficial).
#
# Uso:
#   ./setup.sh                      # usa $KIMI_API_KEY
#   ./setup.sh sk-xxxxxxxx          # grava a chave informada
#   ./setup.sh --show               # mostra o status atual (chave mascarada)
#   ./setup.sh --clear              # remove a chave gravada
set -uo pipefail

KEY_FILE="$HOME/.config/kimi/api_key"
TOML="$HOME/.kimi-code/config.toml"

mask() {
  local k="$1"
  if [ ${#k} -le 12 ]; then
    printf '%s' "****"
  else
    printf '%s…%s' "${k:0:8}" "${k: -4}"
  fi
}

show_status() {
  echo "Arquivo da skill : $KEY_FILE"
  if [ -f "$KEY_FILE" ]; then
    echo "  status         : OK ($(mask "$(tr -d '[:space:]' < "$KEY_FILE")"))"
  else
    echo "  status         : AUSENTE"
  fi
  echo "Config da CLI    : $TOML"
  if [ -f "$TOML" ] && grep -q 'api_key' "$TOML"; then
    echo "  status         : OK (chave presente)"
    grep -q 'api.moonshot.ai' "$TOML" && echo "  base_url       : api.moonshot.ai"
    grep -q 'api.moonshot.cn' "$TOML" && echo "  base_url       : api.moonshot.cn (⚠ endpoint chinês)"
  else
    echo "  status         : sem api_key"
  fi
  if [ -n "${KIMI_API_KEY:-}" ]; then
    echo "KIMI_API_KEY     : definida ($(mask "$KIMI_API_KEY"))"
  else
    echo "KIMI_API_KEY     : não definida"
  fi
}

if [ "${1:-}" = "--show" ]; then
  show_status
  exit 0
fi

if [ "${1:-}" = "--clear" ]; then
  rm -f "$KEY_FILE"
  echo "Chave removida de $KEY_FILE"
  exit 0
fi

KEY="${1:-${KIMI_API_KEY:-}}"
if [ -z "$KEY" ]; then
  echo "Erro: informe a chave ou defina KIMI_API_KEY." >&2
  echo "Uso: ./setup.sh sk-xxxxxxxx" >&2
  exit 1
fi

mkdir -p "$(dirname "$KEY_FILE")"
printf '%s' "$KEY" > "$KEY_FILE"
chmod 600 "$KEY_FILE"
echo "✅ Chave gravada em $KEY_FILE (permissões 600)"

# Sincroniza com o config.toml da CLI oficial, se existir
if [ -f "$TOML" ]; then
  if grep -q 'api_key' "$TOML"; then
    tmp="$(mktemp)"
    sed "s|api_key = \"[^\"]*\"|api_key = \"$KEY\"|" "$TOML" > "$tmp"
    mv "$tmp" "$TOML"
    chmod 600 "$TOML"
    echo "✅ Chave sincronizada em $TOML"
  fi
fi

# Sugere export no shell
RC="$HOME/.zshrc"
if ! grep -q 'KIMI_API_KEY' "$RC" 2>/dev/null; then
  cat <<EOF

Para expor a chave em todas as sessões, adicione ao $RC:
  export KIMI_API_KEY="$KEY"
EOF
fi

echo
show_status
