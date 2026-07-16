---
name: modo-economico
description: "Liga/desliga/status do MODO ECONÔMICO de cota Claude. Quando LIGADO, a escrita de código é delegada ao Codex (codex exec com sandbox workspace-write, roda na sua conta ChatGPT = ZERO cota Claude) e o Claude só orquestra + revisa. Toggle MANUAL: ligue quando o /usage passar de ~70% da cota semanal e desligue no reset. Use SEMPRE que o usuário disser: modo econômico, modo economico, liga/ativa o modo econômico, desliga/desativa o modo econômico, ligar modo economia, economizar cota, poupar cota do claude, cota tá acabando usa o codex, ativar codex pra implementar, delegar implementação pro codex, modo codex, modo economico on/off, tá ligado o modo econômico, status do modo econômico."
model: haiku
effort: low
---

# /modo-economico — Toggle do modo de economia de cota Claude

Liga ou desliga o **modo econômico**. Fluxo fixo, sem análise: rodar o script e confirmar o estado.

## Mecânica

- **Flag:** presença do arquivo `~/.claude/.modo-economico`.
- **Quando LIGADO:** toda **escrita de código** (via `/dev-economico` ou edição direta) é delegada ao **Codex** via `codex exec --sandbox workspace-write -c model="gpt-5.6-terra"` — que roda na sua conta ChatGPT, **zero cota Claude**. O Claude apenas **orquestra** (monta o prompt, lê o diff) e **revisa** (mantém 2 modelos independentes — a revisão é barata perto de implementar).
- **Sandbox:** `workspace-write` — o Codex edita **só os arquivos do projeto atual**, sem rede nem acesso a fora. NÃO usar `danger-full-access`. Se um passo exigir rede/instalar deps, o **Claude** roda essa parte — não elevar o sandbox do Codex.
- **Toggle manual:** não há fonte local confiável da cota **semanal** do plano. Ligue quando vir no `/usage` que passou de ~70%, e desligue no reset.
- Dois outros componentes leem o mesmo flag: o hook `~/.claude/hooks/modo-economico-nudge.sh` (lembra o Claude a delegar em prompts de código) e a skill `dev-economico` (usa o Codex na fase de implementação).

## Passos

Interpretar a intenção do usuário e rodar **um** comando:

```bash
# LIGAR (passou de ~70% da cota / pediu pra economizar):
~/.claude/scripts/modo-economico.sh on

# DESLIGAR (cota resetou / pediu pra voltar ao normal):
~/.claude/scripts/modo-economico.sh off

# STATUS (perguntou se está ligado):
~/.claude/scripts/modo-economico.sh status
```

Depois, **confirmar em 1 linha** o novo estado (o script já imprime o status). Não fazer mais nada.

## Notas

- Ligar/desligar é **reversível e sem efeito em produção** — não precisa de confirmação.
- O modo econômico **não desativa** a revisão do Claude — só muda **quem escreve** o código (Codex, contido ao workspace, em vez de Claude). O código continua passando por 2 modelos independentes antes de subir.
- Exceções (faz direto, sem Codex, mesmo com o modo ligado): fix trivial de 1 linha/typo; edição de config/docs.
