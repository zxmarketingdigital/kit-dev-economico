#!/bin/bash
# modo-economico-nudge.sh — UserPromptSubmit hook
#
# Quando o MODO ECONÔMICO está LIGADO (flag ~/.claude/.modo-economico existe) E o prompt
# tem cara de desenvolvimento de código, injeta um lembrete pro Claude DELEGAR a escrita
# de código ao Codex (codex exec) em vez de gastar cota Claude escrevendo na mão.
#
# Toggle manual (skill /modo-economico). Se o flag não existe, o hook é no-op.
# Só LEMBRA (nudge), não bloqueia.
#
# SEGURANÇA: o Codex roda com `--sandbox workspace-write` — edita SÓ os arquivos do
# projeto atual, sem rede nem acesso a fora. NÃO usar danger-full-access num fluxo automático.

FLAG="$HOME/.claude/.modo-economico"
[[ -f "$FLAG" ]] || exit 0

command -v jq &>/dev/null || exit 0

INPUT=$(cat)
PROMPT=$(echo "$INPUT" | jq -r '.prompt // .user_prompt // empty' 2>/dev/null)
[[ -z "$PROMPT" ]] && exit 0

CHARS=$(printf '%s' "$PROMPT" | wc -m | tr -d ' ')
[[ "$CHARS" -lt 15 ]] && exit 0
case "$PROMPT" in
  /*) exit 0 ;;
esac

CODE_TRIGGER='implement|codar|codific|escrever código|escrever codigo|no código|no codigo|refator|refactor|\bbug\b|bugfix|corrig.*(bug|erro|falha)|resolver.*(bug|erro)|debug|função|funcao|componente|endpoint|\brota\b|script|classe|método|metodo|edge function|\bworker\b|migration|migração|migracao|\bschema\b|\bquery\b|\bapi\b|react|\btsx\b|\bjsx\b|mexer no código|mexer no codigo|alterar.*(lógica|logica|código|codigo)|ajustar.*(código|codigo)|editar.*arquivo|\.(js|ts|tsx|jsx|py|go|rs|sql|vue|svelte|php|rb|css|html)\b|adicionar.*(campo|coluna|tabela|botão|botao|tela|feature|funcionalidade)|criar.*(script|função|funcao|componente|endpoint|api|worker|edge function|classe|módulo|modulo|serviço|servico|feature|funcionalidade|tela|tabela)|nova feature|feature nova|reescrever.*(código|codigo|função|funcao)'

echo "$PROMPT" | grep -qiE "$CODE_TRIGGER" || exit 0

NUDGE=$(cat <<'EOF'
💸 MODO ECONÔMICO LIGADO — DELEGUE A ESCRITA DE CÓDIGO AO CODEX:
Este pedido tem cara de implementação de código. NÃO escreva o código na mão (gasta cota Claude).
Delegue a ESCRITA ao Codex e reserve o Claude pra orquestrar + revisar:
 1. Monte um prompt de implementação claro (o quê + arquivos + padrões/constraints do projeto).
 2. Rode via Bash, dentro do projeto, com o Codex CONTIDO ao workspace (sandbox seguro):
      codex exec --sandbox workspace-write -c model="gpt-6.1-terra" "<prompt de implementação>"
    (edita só os arquivos do projeto, sem rede/fora).
    Se o passo exigir rede/instalar deps, o CLAUDE roda essa parte — não eleve o sandbox do Codex.
 3. LEIA o diff que o Codex gerou (git diff) e REVISE você mesmo + com /revisar-com-codex
    (2 modelos independentes). Rode com DADOS REAIS. Corrija o que faltar; só então commite.
 • EXCEÇÕES (faça direto, sem Codex): fix trivial de 1 linha/typo; config/docs.
 • Desligue quando a cota resetar: peça "desliga o modo econômico".
EOF
)

jq -n --arg ctx "$NUDGE" '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":$ctx}}'
exit 0
