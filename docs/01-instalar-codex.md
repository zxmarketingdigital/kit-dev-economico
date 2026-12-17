# 1. Instalar o Codex CLI + login

O **Codex** é a CLI de código da OpenAI (modelos GPT-6). Ele é o segundo modelo do nosso fluxo — quem **escreve barato** no modo econômico e quem dá o **segundo par de olhos** na revisão. Roda no terminal e edita arquivos do seu projeto, igual o Claude Code.

Por que um segundo modelo? Porque **dois modelos diferentes erram em lugares diferentes**. É essa diversidade que pega o bug que uma cabeça só, se auto-revisando, não pega. E como o Codex roda na sua conta ChatGPT/OpenAI, a escrita dele **não consome a cota semanal do Claude** — são dois "tanques" separados.

---

## Instalação

```bash
# via npm (recomendado)
npm install -g @openai/codex

# confira a versão (precisa ser recente — >= 0.177.x; as antigas recusam os modelos novos)
codex --version
```

> Se `npm install -g` der erro de permissão (`EACCES`), rode com `sudo`:
> `sudo npm install -g @openai/codex@latest`

---

## Login

```bash
codex login
```

Isso abre o navegador pra você autenticar na sua conta OpenAI/ChatGPT. Depois, confirme:

```bash
codex login status
# deve responder: Logged in
```

---

## A família de modelos (Sol · Terra · Luna)

A OpenAI oferece o GPT-6 em **três tiers**, do topo ao mais barato (nomes conferidos em dez/2026; os da geração 5.6 saem do ar em 23/12/2026):

| Modelo | Tier | Papel no kit | Preço aprox. /1M tok |
|--------|------|--------------|----------------------|
| **`gpt-6.2-sol`** | Flagship (topo) | O **revisor** profundo — aguenta tarefas longas. **Exige Codex Plus (pago).** | ~US$2 / US$10 |
| **`gpt-6.1-terra`** | Balanceado (intermediário) | O **escritor** — implementação escopada com qualidade perto do topo por ~metade do preço do Sol. **Padrão do kit.** Funciona no plano ChatGPT comum. | ~US$1 / US$5 |
| **`gpt-6-luna`** | Econômico (mais barato) | Volume alto / tarefas simples, onde velocidade e custo mandam. | ~US$0,10 / US$0,50 |

> Preços de referência de dez/2026. Confira o valor atual na página de preços da OpenAI antes de assumir.

**O kit usa `gpt-6.1-terra` por padrão** pra escrever — é o tier feito pra implementação e roda no plano ChatGPT comum. Se você tiver **Codex Plus**, pode trocar o revisor pra `gpt-6.2-sol` (mais achados) editando a variável `CODEX_MODEL` no topo da skill `revisar-com-codex/SKILL.md`.

---

## Teste rápido

Dentro de qualquer projeto (ou com `--skip-git-repo-check` fora de um repo git):

```bash
codex exec --sandbox workspace-write -c model="gpt-6.1-terra" "liste os arquivos deste projeto e diga o que ele faz"
```

Se ele responder, está pronto. Siga pro [`README.md`](../README.md) e rode `./instalar.sh`.

---

## Segurança — o sandbox

Sempre que o kit chama o Codex pra escrever, usa:

```
codex exec --sandbox workspace-write ...
```

`workspace-write` significa: o Codex **edita só os arquivos da pasta atual**, sem acesso à rede nem a fora do projeto. É o padrão seguro. **Nunca** troque por `danger-full-access` num fluxo automático — se um passo precisar de rede ou instalar dependência, faça você mesmo essa parte, não afrouxe o sandbox do Codex.
