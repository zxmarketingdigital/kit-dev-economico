#!/bin/bash
# modo-economico.sh — liga/desliga o "MODO ECONÔMICO" de cota Claude.
#
# Quando LIGADO: a ESCRITA de código é delegada ao Codex (codex exec, que roda
# na sua conta ChatGPT = ZERO cota Claude). O Claude só orquestra (monta o prompt,
# lê o diff) e REVISA (mantém 2 modelos independentes). Poupa a cota semanal do plano.
#
# Toggle MANUAL: ligue quando o /usage passar de ~70% da cota semanal e desligue
# no reset (não há fonte local confiável da cota semanal pra automatizar).
#
# Flag = presença do arquivo ~/.claude/.modo-economico. O hook modo-economico-nudge.sh
# e as skills leem essa presença.

set -euo pipefail
FLAG="$HOME/.claude/.modo-economico"

case "${1:-status}" in
  on|ligar|liga|ligado)
    printf 'ligado_em=%s\nmotivo=%s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "${2:-cota semanal Claude alta}" > "$FLAG"
    echo "🟢 MODO ECONÔMICO LIGADO"
    echo "   → escrita de código vai pro Codex (codex exec) — Claude só orquestra + revisa."
    echo "   → desligue com: modo-economico.sh off  (ou peça 'desliga o modo econômico')"
    ;;
  off|desligar|desliga|desligado)
    if [[ -f "$FLAG" ]]; then
      rm -f "$FLAG"
      echo "⚪ MODO ECONÔMICO DESLIGADO — implementação de código volta a ser feita pelo Claude."
    else
      echo "⚪ Já estava desligado."
    fi
    ;;
  status|*)
    if [[ -f "$FLAG" ]]; then
      echo "🟢 LIGADO"
      cat "$FLAG"
    else
      echo "⚪ DESLIGADO"
    fi
    ;;
esac
