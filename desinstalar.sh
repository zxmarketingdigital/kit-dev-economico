#!/bin/bash
# desinstalar.sh — remove o Kit de Dev Econômico do Claude Code.
set -euo pipefail
CLAUDE="$HOME/.claude"
HOOKS="$CLAUDE/hooks"
SETTINGS="$CLAUDE/settings.json"
HOOK_CMD="$HOOKS/modo-economico-nudge.sh"

echo "== Kit de Dev Econômico — desinstalador =="

# 1. skills + script + hook
rm -rf "$CLAUDE/skills/modo-economico" "$CLAUDE/skills/revisar-com-codex" "$CLAUDE/skills/dev-economico"
rm -f "$CLAUDE/scripts/modo-economico.sh"
rm -f "$HOOK_CMD"
rm -f "$CLAUDE/.modo-economico" 2>/dev/null || true
echo "   ✓ skills, script, hook e flag removidos."

# 2. tirar o hook do settings.json
if [[ -f "$SETTINGS" ]] && command -v jq >/dev/null 2>&1; then
  cp "$SETTINGS" "$SETTINGS.bak-$(date +%Y%m%d-%H%M%S)"
  tmp="$(mktemp)"
  jq --arg c "$HOOK_CMD" '
    if (.hooks.UserPromptSubmit) then
      .hooks.UserPromptSubmit |= (map(.hooks |= map(select(.command != $c))) | map(select((.hooks|length) > 0)))
    else . end
  ' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
  echo "   ✓ hook removido do settings.json (backup salvo)."
fi

echo "✅ Desinstalado. Reabra o Claude Code."
