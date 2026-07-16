# 2. Como usar no dia a dia

O kit te dá 3 skills. Você não precisa decorar comandos — fala em português natural e o Claude Code invoca a skill certa.

---

## `/modo-economico` — o toggle

Liga ou desliga o modo. Quando **ligado**, o Claude passa a delegar a **escrita de código** pro Codex (zero cota Claude) e fica só orquestrando + revisando.

```
"liga o modo econômico"     → ativa
"desliga o modo econômico"  → desativa
"tá ligado o modo econômico?" → mostra o status
```

**Quando ligar?** Quando você olha o `/usage` e vê que passou de ~70% da cota semanal. **Quando desligar?** No reset (ou quando quiser o Claude escrevendo de novo). É manual de propósito — você está no controle.

Por baixo, o toggle é só a presença do arquivo `~/.claude/.modo-economico`. O hook e as skills leem esse arquivo.

---

## `/dev-economico` — o fluxo completo

Pra uma feature de verdade (não um typo). Roda o ciclo:

```
PLANO  →  ESCREVE  →  REVISA (2 modelos)  →  CORRIGE  →  repete até fechar
```

- Com o **modo econômico ligado**, quem escreve é o **Codex Terra** (barato).
- Com o modo **desligado**, quem escreve é o **Claude**.
- Em **ambos os casos**, a revisão usa **dois modelos independentes** (Claude + Codex) e exige **teste com dados reais** antes de subir.

```
"/dev-economico  cria um módulo que recupera o e-mail do cliente de compras passadas quando vier vazio"
```

---

## `/revisar-com-codex` — segundo par de olhos

Passa o seu diff pelo Codex como revisor externo, independente da opinião do Claude. Use antes de subir qualquer coisa que importe.

```
"revisa com o codex o que eu mudei"
"passa esse arquivo no codex"
```

---

## O ciclo que faz tudo funcionar (a regra de ouro)

Não importa qual skill você usa — o padrão de qualidade é sempre o mesmo:

1. **Quem escreve ≠ quem revisa.** Nunca deixe o modelo que escreveu aprovar o próprio código.
2. **"Validado" não é prova.** Rode com **dados reais** e observe o efeito. `success:true` / `HTTP 200` / `testes OK` não contam.
3. **Feedback cirúrgico.** Quando achar um bug, aponte o **item exato + a correção exata**. A IA corrige bem quando você é preciso — e mal quando você é vago.
4. **Sandbox fechado.** O escritor (Codex) fica preso ao projeto. Precisou de rede/instalar dependência? Você roda essa parte.

---

## Exemplo real (resumido)

Numa execução real, o Codex Terra escreveu 3 arquivos em ~2-4 min e reportou *"implementado e validado, smoke tests OK"*.

Só que a revisão pegou **3 bugs graves** que o "validado" tinha escondido:
- O Claude, rodando com **dado real**, viu que com dado "lixo" o código recuperava o e-mail de **outra pessoa**.
- O Codex Sol (revisor externo) achou mais 2: um match fraco vencendo um match forte, e uma consulta que travava o webhook por até 135s.

No round 2, com o feedback **item a item**, o Codex corrigiu os 3 de primeira. **Se fosse "escreve e sobe", os 3 bugs iam pra produção.** O que salvou não foi o modelo — foi o fluxo.
