# Visual e animação

## Palco que se ajusta a qualquer tela

```css
#stage { position: fixed; left: 0; top: 0; width: 1920px; height: 1080px; transform-origin: 0 0; overflow: hidden; }
```
```js
function caber() {
  var s = Math.min(innerWidth / 1920, innerHeight / 1080);
  stage.style.transform = 'translate(' + (innerWidth - 1920 * s) / 2 + 'px,' + (innerHeight - 1080 * s) / 2 + 'px) scale(' + s + ')';
}
addEventListener('resize', caber); caber();
```

Grade de 1080: cabeçalho 0–116 (marca, "ao vivo", relógio), barra de progresso das telas em
122, área da tela 156–960, faixa de cotações 988–1080. Margem lateral 72 px.

## Estrutura de cada tela

`kicker` (categoria, maiúsculas espaçadas) → título curto → número-herói (contador) → gráfico
num card + painel de leitura ("readout") que acompanha o item em foco. Telas que funcionaram:
receita de hoje (14 dias), receita do mês (corrida contra o mês anterior + projeção tracejada),
pagamentos mês a mês (barras com variação ▲▼ por mês), quem pagou (hoje / mês / mês anterior +
anel de %), volume de clientes por mês (barras + linha de novos), clientes ativos (rosca),
receita estimada (real × estimado hachurado), vencimentos 14 dias, totais da plataforma (admin).

## Coreografia: entra e depois continua vivo

- **Entrada**: cada bloco com `animation-delay` escalonado (0,05 s → 1 s); contadores sobem de
  0 até o valor com easing; barras crescem **uma por uma** (seq 150–750 ms); linha desenhada por
  `stroke-dashoffset`; rosca varre arco a arco.
- **Loop perpétuo**: foco passeia pelas barras a cada ~3 s (outras a 50% de opacidade, painel de
  leitura atualiza com contador), cometa percorre a linha, ponto "hoje" pulsa, anel com brilho
  girando, hachura das estimativas andando (`<animate>` no pattern), grade do fundo derivando,
  faixa de cotações rolando (duplicar conteúdo e transladar −50%), relógio com segundos.
- Troca de tela: saída curta (0,55 s) + varredura de luz atravessando o palco.
- `prefers-reduced-motion`: desligar loops decorativos.

Agende tudo num contexto por tela e mate ao trocar (timers, intervals, rAF):

```js
function novoCtx() { return { t: [], i: [], r: [], vivo: true }; }
function later(fn, ms) { var c = ctx; c.t.push(setTimeout(function () { if (c.vivo) fn(); }, ms)); }
function every(fn, ms) { var c = ctx; c.i.push(setInterval(function () { if (c.vivo) fn(); }, ms)); }
function matarCtx(c) { if (!c) return; c.vivo = false; c.t.forEach(clearTimeout); c.i.forEach(clearInterval); c.r.forEach(function (h) { h.stop = true; }); }
```

Rodízio sem repetir até passar por todos:

```js
function proxima() {
  var ordem = telasDisponiveis();
  fila = fila.filter(function (id) { return ordem.indexOf(id) >= 0; });
  if (!fila.length) { fila = embaralhar(ordem.slice()); if (fila[0] === atual && fila.length > 1) fila.push(fila.shift()); }
  return fila.shift();
}
```

## Cores e fontes

- Use a **marca do produto** (tokens oficiais). Fundo escuro de apresentação; uma cor primária
  para barras; uma cor de brilho para destaque/"hoje"/alta; **vermelho só para alerta real**
  (queda, inadimplência), nunca decorativo.
- Fonte de exibição para títulos e números, fonte de interface para rótulos, fonte de leitura
  para texto corrido. Números grandes: encolher se não couberem:

```js
function encaixar(node) {
  if (!node.clientWidth || getComputedStyle(node).display === 'inline') return;
  var fs = parseFloat(getComputedStyle(node).fontSize), n = 0;
  while (node.scrollWidth > node.clientWidth + 2 && fs > 36 && n++ < 30) { fs -= 4; node.style.fontSize = fs + 'px'; }
}
```

- Rótulos SVG sobre barras/linhas: `paint-order: stroke; stroke: <cor do fundo>; stroke-width: 7px`.
- Cards de vidro: gradiente leve + borda 1 px da cor primária com baixa opacidade + canto de HUD.
- Defina as cores como variáveis CSS; os gradientes do SVG também saem de uma função `defs()`.

## Compatibilidade com navegador de TV (Tizen / WebView antigo, ~Chromium 69)

Evite `clamp()`, `min()` sem fallback, `gap` em flexbox, `color-mix()`, `inset`, `aspect-ratio`,
`?.`, `??`. `transform-box: fill-box` funciona, mas gira em torno da caixa do próprio elemento:
para girar em volta de um anel, ponha no grupo um círculo invisível do tamanho do anel.
D3 v7 (CDN com versão fixa) roda nesses navegadores.
