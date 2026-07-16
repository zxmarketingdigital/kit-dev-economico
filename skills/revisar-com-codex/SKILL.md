---
name: revisar-com-codex
description: "Revisa código usando o Codex CLI da OpenAI (GPT-5.6) como segundo par de olhos independente, e consolida os achados — opcionalmente cruzando com a própria análise do Claude. Use SEMPRE que o usuário disser: revisar com codex, revisão com codex, codex review, passar no codex, revisar projeto com codex, segundo olhar codex, auditar com codex, code review com codex, o que o codex acha do meu código, revisar com terra, revisar com sol, revisa o que eu mudei."
model: sonnet
effort: medium
---

# /revisar-com-codex — Segundo par de olhos externo (Codex GPT-5.6)

Usa o **Codex CLI** como revisor externo — um **segundo modelo**, com perspectiva independente da do Claude. O Claude **orquestra** via Bash (chama o binário como subprocesso, traz a saída, consolida) — não "vira" o Codex.

Por que vale: dois modelos diferentes erram em lugares diferentes. O revisor externo pega o que o autor (seja Claude, seja Codex) não vê. É a peça central do modo econômico e do `/dev-economico`.

## Modelo

```
CODEX_MODEL="gpt-5.6-terra"   # padrão — funciona no plano ChatGPT comum
# Se você tem Codex Plus (pago), troque por "gpt-5.6-sol" pra revisão mais profunda.
```

## Passos

1. **Descobrir o escopo.** Mudanças pendentes (`git status`/`git diff`) ou um arquivo/pasta que o usuário apontou.

2. **Rodar o Codex** (a partir do diretório do projeto):

   ```bash
   # revisar mudanças ainda não commitadas:
   codex review --uncommitted -c model="gpt-5.6-terra"

   # revisar a branch atual contra a base:
   codex review --base main -c model="gpt-5.6-terra"

   # arquivo solto / fora de repo git (aceita prompt de foco):
   codex exec --skip-git-repo-check -c model="gpt-5.6-terra" "revise <arquivo> procurando bugs de correção, segurança e casos-limite"
   ```

   > `codex review --base <ref>` NÃO aceita prompt extra junto (são mutuamente exclusivos). Prompt de foco só no `--uncommitted` ou via `codex exec`.

3. **Consolidar os achados** por severidade (**HIGH / MEDIUM / LOW**), com dedup. Se o usuário pediu, cruzar com a análise do próprio Claude (2 perspectivas → mais cobertura).

4. **Apresentar** a lista priorizada. Para cada HIGH: o quê, onde, e a **correção exata sugerida** (feedback cirúrgico — é o que faz a correção sair de primeira).

## Regra de ouro

- **Nunca** trate a revisão como aprovação automática. Um HIGH do Codex é uma hipótese a verificar, não sentença — mas o ônus é seu de refutar com evidência, não de ignorar.
- O melhor sinal de que um fix está pronto **não** é "o Codex aprovou" nem "os testes passaram" — é você ter rodado com **dados reais** e observado o efeito correto.

## Gotchas

- `codex login status` deve dizer `Logged in`. Se não, `codex login`.
- `Not inside a trusted directory` no `codex exec` → precisa `--skip-git-repo-check` fora de repo git.
- macOS não tem `timeout` nativo (use sem, ou `gtimeout` do coreutils).
