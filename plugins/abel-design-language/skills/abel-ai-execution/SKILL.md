---
name: abel-ai-execution
description: Checklist de execução e auto-revisão do ADL — Abel Design Language — pra QUALQUER IA (Claude, GPT, Gemini, Codex, Hermes...) gerar algo pessoal do Abel de forma consistente — a ordem de trabalho, os sempre/nunca e as seis perguntas de auto-crítica antes de entregar. Use junto com /abel-brand-core (voz) e /abel-design-system (composição + tokens), no fim de qualquer geração de artifact/dossiê/relatório/explicador pessoal do Abel, antes de considerar pronto.
---

# Abel AI Execution Rules — ADL

Camada de governança: como QUALQUER IA trabalha antes de entregar algo em nome do Abel. Não repete tokens nem voz (ver [[abel-design-system]] e [[abel-brand-core]]) — é o processo que fecha o ciclo.

## Ordem de trabalho

1. **Classificar** a superfície: Ler · Operar · Persuadir · Apresentar. Explicador e relatório são **Ler**, não landing page.
2. **Nomear o mecanismo** do conteúdo em uma linha (funil, camadas, comparação, fluxo, estados, linha do tempo, método, inventário, ficha).
3. **Escolher o arquétipo** que encarna esse mecanismo — `abel-design-system/references/composicao.md` §8. Card grid não é arquétipo, é fallback.
4. **Escrever o contrato de direção** (composicao.md §10) no comentário de abertura do arquivo: TESE, MODO, MECANISMO, ASSINATURA, TEMA. Antes do código.
5. **Aplicar os tokens** — `references/tokens.md`, declarados como custom properties em `:root`.
6. **Construir** com estados, teclado, responsivo e uma coreografia de entrada.
7. **Verificar** — `references/verificacao.md`. Parse, contraste calculado, breakpoints, as seis perguntas.

Pular o passo 1–4 e ir direto pro CSS é o que produz a entrega genérica.

## Sempre

- Ler `abel-brand-core` (voz) e `abel-design-system` (composição + tokens) ANTES de gerar, não depois — e composição antes de tokens.
- Um acento dominante por peça (60–30–10). Uma estratégia de profundidade por peça.
- Corpo de texto entre 65 e 75ch.
- `:focus-visible{outline:2px solid var(--accent);outline-offset:3px}` em toda peça, mesmo sem elemento interativo hoje.
- `--adl-terracotta-deep` (não `--adl-terracotta`) quando o vermelho carrega texto pequeno; `--adl-ink-muted` (não `--adl-warm-gray`) como texto secundário no tema claro.
- Peça de leitura ganha toggle de tema persistido, orientação de leitura (índice, progresso ou âncoras ativas) e skip link.
- Diagrama em SVG inline com `currentColor`, rótulo em toda aresta, legível em 360px.
- Calcular contraste de qualquer par novo, e mostrar o número.
- Declarar prova antes de dizer pronto — e separar o que foi verificado (sintaxe, tokens) do que não foi (render, screenshot).
- Conteúdo real no lugar de placeholder. Faltou dado real, pergunta — não inventa preço, métrica, cliente ou endpoint.
- Cortar frase que não muda a decisão do leitor.
- Entregar self-contained: fonte em base64 com `font-display:block`, CSS e JS embutidos, zero requisição externa.
- Medir o orçamento no Chromium headless antes de entregar: CLS ≤0.02, 0 externo, 0 overflow horizontal, screenshot claro + escuro + 390px.
- Largura de leitura em `em`, não em `ch` — `ch` muda com a fonte e reflui a página.
- Decidir o tema em script inline no `<head>`, antes do primeiro paint — script no fim do body pinta claro e vira escuro.
- Declarar `@media print` que abre todo o conteúdo em abas, `forced-colors: active` e `prefers-contrast: more`.
- `<meta name="theme-color">` nos dois esquemas, `::selection` com o acento.

## Nunca

- Card grid de tamanho igual como esqueleto da página. Card dentro de card.
- Eyebrow uppercase tracked em toda seção.
- Numeração `01/02/03` em conteúdo que não é sequência real.
- Gradiente ou círculo decorativo no hero sem motivo nomeado. Texto em gradiente.
- Hero gigante sem função. Hero-métrica de número grande + stats.
- `border-left` colorido acima de 1px em card/callout/alerta.
- Cor fora da paleta de `tokens.md`. Radius acima de 14px (exceto círculo real e rota Arquivo, que é 2px).
- `--adl-gold` como cor de texto em tema claro (1.97 — reprova). `--adl-warm-gray` como texto de conteúdo (3.33 — reprova).
- Emoji como marcador de seção. Mono como fantasia de "técnico".
- Spring/bounce. Entrada idêntica repetida em toda seção.
- Densidade uniforme do topo ao rodapé.
- Aplicar o ADL por cima da identidade de projeto cliente que já tem tema (Mira, gestorpeep, Sinal, PeepNews).
- Dizer "verificado visualmente" sem ter aberto no navegador.
- Linkar fonte de CDN. `font-display:swap` (reflui) ou `optional` (nunca carrega a marca na primeira visita).
- Animar `width`/`height`/`margin` numa revelação — desloca layout. Usar `clip-path`.
- `@container` consultando o próprio elemento que ele estiliza — a regra nunca aplica, e nenhum linter avisa.
- Entregar peça de leitura em abas sem `@media print` — o papel recebe uma aba e perde o resto do conteúdo.

## Auto-revisão antes de entregar

1. **Cobri o texto todo — a silhueta ainda diz o que é?** Se sobrou "hero + fileira de retângulos iguais", refaz a estrutura, não a cor.
2. **Aponto cinco lugares concretos onde a assinatura aparece?** Se não, ela não existe.
3. **Onde tem enfeite sem função?** Corta.
4. **Onde tem hedge ou frase de encher?** Corta.
5. **A prova está junto da entrega, ou só a afirmação?** Contraste calculado, parse rodado, breakpoints testados — ou o que faltou, dito.
6. **Algum projeto cliente teve a identidade sobrescrita por engano?** Se sim, para e usa o tema do projeto.

Só depois das seis é que está pronto.
