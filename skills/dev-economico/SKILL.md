---
name: dev-economico
description: "Fluxo de desenvolvimento com duas cabeças independentes: PLANO → ESCREVE → REVISA (2 modelos) → CORRIGE, em loop até fechar. Respeita o modo econômico: se ligado, quem ESCREVE é o Codex (zero cota Claude); se desligado, quem escreve é o Claude. Em ambos, a revisão usa 2 modelos independentes + teste com dados reais antes de subir. Use SEMPRE que o usuário disser: dev econômico, desenvolver com codex, implementar feature, criar módulo/endpoint/script, fazer feature, plano review implementa, construir com revisão dupla, /dev-economico."
model: sonnet
effort: high
---

# /dev-economico — Desenvolver com duas cabeças independentes

Harness leve pra implementar uma feature de verdade com **quem escreve ≠ quem revisa**. Funciona ligado ou desligado o modo econômico — a diferença é só **quem segura a caneta**.

## Quando usar
Feature/módulo/endpoint/refactor não-trivial. **Não** usar em fix de 1 linha, typo, ou edição de config/docs (faça direto).

---

## O ciclo

```
1. PLANO      →  2. ESCREVE  →  3. REVISA (2 modelos)  →  4. CORRIGE  →  volta ao 3 até fechar
```

### 1. Plano
Antes de escrever qualquer coisa:
- **Reaproveitar > recriar.** Procure código/componente já existente no projeto pra clonar. Criar do zero só se nada servir — e justifique.
- Defina o **DoD** (definition of done): o que precisa estar funcionando pra considerar pronto, e **como você vai provar** (qual dado real, qual comando, qual efeito observável).
- Liste os arquivos-alvo e as restrições do projeto (padrões, libs, convenções).

### 2. Escreve
**Cheque o flag do modo econômico:** `[[ -f ~/.claude/.modo-economico ]]`.

- **Modo econômico LIGADO** → delegue a escrita ao Codex, do projeto, via Bash:
  ```bash
  codex exec --sandbox workspace-write -c model="gpt-5.6-terra" \
    "<prompt de implementação: o plano + arquivos-alvo + padrões do projeto + DoD>"
  ```
  O Codex fica **contido ao workspace** (edita só o projeto, sem rede/fora). Se um passo exigir rede/instalar deps, **você (Claude)** roda essa parte — não eleve o sandbox. Depois leia `git diff`.

- **Modo econômico DESLIGADO** → o **Claude** implementa direto.

### 3. Revisa — SEMPRE 2 modelos independentes
Não importa quem escreveu, a revisão é dupla:
- **Claude revisa** o diff (`git diff`) com as lentes: correção, segurança, dados, casos-limite, build.
- **Codex revisa** por fora (skill `/revisar-com-codex`): `codex review --uncommitted -c model="gpt-5.6-terra"`.
- **Teste com DADOS REAIS.** Rode o código no caminho real e **observe o efeito**. `success:true`, `HTTP 200`, "testes OK" **não são prova**.
- Consolide os achados por severidade (HIGH/MEDIUM/LOW), com dedup.

### 4. Corrige
- Passe os achados de volta a quem escreveu com **feedback cirúrgico**: item exato + correção exata (não "melhora aí"). É o que faz a correção sair de primeira.
- **Re-verifique** com dado real. Só então commite.

---

## A regra de ouro (o coração desta skill)

> **"Validado" não é "correto".** O modelo que escreveu vai dizer que está tudo certo. A prova é rodar com dado real + passar por um segundo modelo. Numa execução real, 3 bugs graves só apareceram nas camadas de revisão — nenhum no "smoke test OK" do modelo que escreveu. Sem as 2 cabeças, os 3 iam pra produção.

## Exceções
Fix trivial de 1 linha/typo, config/docs → faça direto, sem o ciclo.
