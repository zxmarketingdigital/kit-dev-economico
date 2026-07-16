#!/bin/bash
# instalar.sh — instala o Kit de Dev Econômico no seu Claude Code.
# Idempotente e não-destrutivo: faz backup antes de mexer no settings.json e
# avisa antes de sobrescrever qualquer arquivo existente.

set -euo pipefail
KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE="$HOME/.claude"
SKILLS="$CLAUDE/skills"
SCRIPTS="$CLAUDE/scripts"
HOOKS="$CLAUDE/hooks"
SETTINGS="$CLAUDE/settings.json"

echo "== Kit de Dev Econômico — instalador =="
echo

# 0. Pré-requisitos
command -v jq >/dev/null 2>&1 || { echo "❌ 'jq' não encontrado. Instale (macOS: brew install jq) e rode de novo."; exit 1; }
if [[ ! -d "$CLAUDE" ]]; then echo "❌ ~/.claude não existe. Instale/rode o Claude Code ao menos uma vez antes."; exit 1; fi
if ! command -v codex >/dev/null 2>&1; then
  echo "⚠️  Codex CLI não encontrado. O kit instala mesmo assim, mas siga docs/01-instalar-codex.md antes de usar."
  echo
fi

mkdir -p "$SKILLS" "$SCRIPTS" "$HOOKS"

copy_safe() {  # $1 origem  $2 destino
  local src="$1" dst="$2"
  if [[ -e "$dst" ]]; then
    if diff -q "$src" "$dst" >/dev/null 2>&1; then
      echo "   = já atualizado: ${dst/#$HOME/~}"
      return
    fi
    read -r -p "   ⚠️  já existe ${dst/#$HOME/~} — sobrescrever? [y/N] " ans
    [[ "$ans" =~ ^[Yy]$ ]] || { echo "   → pulado."; return; }
  fi
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  echo "   ✓ ${dst/#$HOME/~}"
}

echo "1) Skills →"
for s in modo-economico revisar-com-codex dev-economico; do
  copy_safe "$KIT_DIR/skills/$s/SKILL.md" "$SKILLS/$s/SKILL.md"
done

echo "2) Script →"
copy_safe "$KIT_DIR/scripts/modo-economico.sh" "$SCRIPTS/modo-economico.sh"
chmod +x "$SCRIPTS/modo-economico.sh"

echo "3) Hook →"
copy_safe "$KIT_DIR/hooks/modo-economico-nudge.sh" "$HOOKS/modo-economico-nudge.sh"
chmod +x "$HOOKS/modo-economico-nudge.sh"

echo "4) Registrar hook no settings.json →"
HOOK_CMD="$HOOKS/modo-economico-nudge.sh"
if [[ ! -f "$SETTINGS" ]]; then echo '{}' > "$SETTINGS"; fi
# backup
cp "$SETTINGS" "$SETTINGS.bak-$(date +%Y%m%d-%H%M%S)"
if jq -e --arg c "$HOOK_CMD" '[(.hooks.UserPromptSubmit // [])[].hooks[]?.command] | index($c) != null' "$SETTINGS" >/dev/null 2>&1; then
  echo "   = hook já registrado."
else
  tmp="$(mktemp)"
  jq --arg c "$HOOK_CMD" '
    .hooks = (.hooks // {}) |
    .hooks.UserPromptSubmit = ((.hooks.UserPromptSubmit // []) + [{"hooks":[{"type":"command","command":$c}]}])
  ' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
  echo "   ✓ hook registrado (backup em $SETTINGS.bak-*)."
fi

echo
echo "✅ Instalado. Reabra o Claude Code pra carregar as skills."
echo "   Teste: peça 'tá ligado o modo econômico?'  ·  ligue com 'liga o modo econômico'."
