# Kit de Dev Econômico com IA

> Faça a IA **escrever seu código barato** — sem perder qualidade.
> Um modelo barato escreve, um modelo caro revisa. Sua cota do Claude para de acabar no meio da semana.

Este kit é auto-contido: um Mac limpo instala em minutos e nada depende de setup interno de terceiros. Ele instala 3 skills, 1 script de toggle e 1 hook de lembrete no seu Claude Code.

---

## A ideia em 30 segundos

Quando você desenvolve o dia inteiro com Claude Code, a **cota semanal do plano** acaba antes do reset. A saída não é parar nem usar um modelo fraco pra tudo — é **separar os papéis**:

| Papel | Modo Normal | Modo Econômico |
|-------|-------------|----------------|
| **Escreve** | Claude (Opus) | **Codex** (roda na sua conta ChatGPT — zero cota Claude) |
| **Revisa** | Codex | Claude + Codex |

O truque que faz isso funcionar: **quem escreve nunca é quem aprova**. O código só sobe depois de passar por um segundo modelo independente + um teste com dados reais. Verde (`"validado"`, `"testes OK"`) **não é prova**.

---

## O que vem no kit

```
kit-dev-economico/
├── instalar.sh            # instalador idempotente (não sobrescreve nada sem avisar)
├── desinstalar.sh
├── scripts/
│   └── modo-economico.sh  # liga / desliga / status do modo econômico
├── hooks/
│   └── modo-economico-nudge.sh   # lembra o Claude de delegar ao Codex quando o modo tá ligado
├── skills/
│   ├── modo-economico/    # /modo-economico — o toggle
│   ├── revisar-com-codex/ # /revisar-com-codex — 2º par de olhos externo
│   └── dev-economico/     # /dev-economico — o fluxo completo plan→escreve→revisa→corrige
└── docs/
    ├── 01-instalar-codex.md   # instalar o Codex CLI + login (comece por aqui)
    └── 02-como-usar.md        # o dia a dia
```

---

## Instalação (3 passos)

**1. Instale o Codex CLI e faça login** — siga [`docs/01-instalar-codex.md`](docs/01-instalar-codex.md). É o único pré-requisito externo.

**2. Rode o instalador do kit:**

```bash
git clone https://github.com/zxmarketingdigital/kit-dev-economico.git
cd kit-dev-economico
./instalar.sh
```

O instalador copia as skills pra `~/.claude/skills/`, o script pra `~/.claude/scripts/`, o hook pra `~/.claude/hooks/`, e registra o hook no seu `~/.claude/settings.json` (fazendo backup antes). Ele **não apaga nada** — se algo já existe, ele avisa e pergunta.

**3. Reabra o Claude Code** pra carregar as skills novas.

---

## Como usar no dia a dia

```
# No Claude Code, quando a cota apertar (ex: passou de ~70% no /usage):
"liga o modo econômico"

# Desenvolva normal — o Claude passa a delegar a ESCRITA pro Codex e só revisa.
"cria um endpoint que faz X"

# Quando a cota resetar:
"desliga o modo econômico"
```

Detalhes e exemplos em [`docs/02-como-usar.md`](docs/02-como-usar.md).

---

## A regra de ouro (não pule)

> **"Validado" não é "correto".**
> O modelo que escreveu vai dizer que está tudo certo. Não acredite. Rode com **dados reais** e passe por um **segundo modelo** antes de subir. Foi exatamente isso que pegou 3 bugs graves numa execução real — nenhum apareceu no "smoke test OK" do modelo que escreveu.

---

## Requisitos

- **Claude Code** instalado e logado.
- **Codex CLI** (OpenAI) instalado e logado — ver `docs/01-instalar-codex.md`.
- macOS ou Linux. `jq` instalado (o instalador checa).

## Desinstalar

```bash
./desinstalar.sh
```

Remove as skills/script/hook do kit e restaura o `settings.json` do backup.
