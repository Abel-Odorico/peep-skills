# ADL — Composição

Tokens não salvam uma página mal estruturada. **É aqui que mora a diferença** entre a entrega que o Abel aprova e a que ele chama de genérica. Ler ANTES de escrever qualquer HTML; os tokens ([tokens.md](tokens.md)) entram depois.

---

## 1. Classificar a superfície

Uma peça, um modo. O modo define o que lidera.

| Modo | O visitante… | O que manda |
|---|---|---|
| **Ler** | quer entender alguma coisa | estrutura pra compreensão, orientação, depois vale ficar |
| **Operar** | quer completar uma tarefa | escaneabilidade, estado, affordance familiar — expressão vem depois |
| **Persuadir** | precisa decidir e agir | prova concreta, ação visível, ordem de leitura óbvia |
| **Apresentar** | está numa sala, projetado | uma afirmação por tela, evidência visual, implicação |

Explicador, guia, relatório e dossiê são **Ler** — não são landing page. Erro clássico: tratar explicador como Persuadir e entregar hero gigante + cards + CTA de rodapé.

## 2. A estrutura vem do conteúdo, nunca do template

Antes do layout, escreva em uma linha **qual é o mecanismo** do conteúdo. A forma da página é a forma desse mecanismo.

| O conteúdo é… | A página é… | O que seria erro |
|---|---|---|
| Sequência com perda de volume (funil) | largura/altura que realmente diminui a cada etapa | 4 cards do mesmo tamanho |
| Camadas empilhadas (stack, cadeia) | camadas empilhadas, base larga sustentando o topo | 4 barras crescentes lado a lado |
| Comparação entre 2–3 opções | tabela de decisão ou split com critérios alinhados | dois cards soltos |
| Fluxo de decisão | diagrama com nós e ramos, ou passo a passo navegável | lista numerada |
| Estados de um objeto | máquina de estados, transições rotuladas | grid de status |
| Linha do tempo | eixo com marcos, densidade variando por período | timeline vertical genérica |
| Método com etapas nomeadas | percurso navegável com progresso e âncora por etapa | 4 cards `01 02 03 04` |
| Inventário/catálogo | tabela ou lista densa com filtro | card grid |
| Dossiê/ficha | ficha com campos, carimbo, metadado no cabeçalho | página de blog |

**Teste da forma:** cubra todo o texto da página. A silhueta ainda diz o que é? Se sobrar "hero + fileira de retângulos iguais", a forma não foi escolhida.

## 3. Recusas — os defaults da categoria

Não são proibições eternas: o briefing pode pedir qualquer uma delas com motivo. Mas se você chegou numa dessas sem decidir, você não decidiu.

**Esqueleto de página**
- Cards do mesmo tamanho com ícone + título + parágrafo **como estrutura da página**. Card é o container preguiçoso. Card dentro de card é sempre erro.
- No máximo **um** grid de cards por peça, e nunca como espinha dorsal.
- Hero-métrica: número gigante, rótulo pequeno, stats de apoio, acento.
- Eyebrow uppercase tracked **em toda seção**. Um kicker nomeado é sistema; eyebrow em tudo é gramática que você não escolheu.
- Numeração `01 / 02 / 03` quando a sequência não carrega informação que o leitor precisa.
- Modal pra tarefa que não precisa de interrupção nem foco protegido.

**Vícios de superfície**
- Texto em gradiente. Ênfase é peso e tamanho.
- Gradiente no hero como enfeite (o do ADL-fluxo-ia era exatamente isso). Gradiente precisa significar transição, autoridade ou profundidade — nomeie o motivo.
- Círculo/blob decorativo em `position:absolute` no canto do hero.
- Glass e blur como decoração em vez de efeito específico.
- `border-left` colorido acima de 1px em card, item de lista, callout ou alerta.
- Sparkline, anel de progresso e retângulo arredondado com sombra fazendo as vezes de conteúdo.
- Mono como fantasia de "técnico" fora de código/comando/medida.
- Emoji como marcador de seção.
- Densidade uniforme: mesmo tamanho, mesmo gap, mesma respiração do topo ao rodapé — som de ninguém decidindo.
- **Paleta de dez tokens usada com dois.** Se Gold, Terracota, Olive e Wine viraram bolinha de 9px e o fundo é 88% creme vazio, a rota não foi escolhida. Cada cor recebe um papel semântico que se repete, ou some da peça — decoração não conta como uso. Ver tokens.md, rota "Quente autoral".
- Seção após seção no mesmo fundo. Alternar o ground (Ivory ↔ Stone no claro, Navy ↔ Graphite no escuro) é o que dá ritmo sem acrescentar enfeite.

## 4. Elemento-assinatura

Toda peça tem **um** elemento que só poderia existir pra aquele assunto. Não é o "feel geral" — é um componente que dá pra apontar.

Exemplos que qualificam: o eixo que afunila de verdade e você vê o volume cair · a tabela de decisão que muda de coluna conforme o critério escolhido · o carimbo rotacionado do dossiê · a barra de progresso do topo que acompanha a etapa lida · o diagrama que expande o nó ao clicar.

Não qualifica: ícone genérico, borda dourada, badge, "paleta bonita".

**Teste da assinatura:** aponte cinco lugares concretos onde ela aparece. Se não conseguir apontar, ela não existe.

## 5. Movimento — uma coreografia, não efeitos espalhados

Uma peça tem **um** momento autorado. Não uma entrada idêntica em cada seção, não hover espalhado.

```css
@media (prefers-reduced-motion: no-preference){
  .reveal{opacity:0;transform:translateY(14px);animation:rise .7s cubic-bezier(.16,1,.3,1) forwards}
  .reveal:nth-child(2){animation-delay:.07s} /* stagger de 60–90ms */
  @keyframes rise{to{opacity:1;transform:none}}
}
```

- Micro-interação (hover/foco): **120–160ms**.
- Transição (painel, aba, tema): **200–260ms**, ease-out.
- Entrada de página: stagger de 60–90ms, ease-out exponencial, a partir de um estado já visível o suficiente pra não sumir com JS desligado.
- Reagir ao scroll é legítimo (`IntersectionObserver`), desde que o conteúdo já esteja legível sem ele.
- **Nunca** spring/bounce em peça profissional. Nunca animação que compete com a leitura.
- Vale ir além de `transform`/`opacity` — `clip-path`, `mask`, `filter`, sombra — desde que continue suave.

**"Hover espalhado" é decorativo e solto — não é hover funcional repetido.**
Achado 24/08: skill lida ao pé da letra virou peça seca (sem ícone, hover em
6 seletores soltos), reprovada pelo Abel. Fix não foi tirar hover, foi
sistematizar: cada família de componente (etapa, item Entra/Sai, card
Critério/Erro, camada, CTA) ganha **um** hover consistente — o mesmo
tratamento em toda instância da família, nunca um efeito novo por seção. Isso
continua sendo "uma coreografia", só que a coreografia inclui a resposta ao
mouse, não só a entrada.

**Ícone por papel semântico, sprite único.** `<symbol>` no topo do `<body>`
(zero requisição, herda tema via `currentColor`), um símbolo por papel —
o mesmo par ícone+cor de `tokens.md` §papéis semânticos se repete em toda
instância daquele papel. Nunca ícone novo por seção sem significado que se
repete em outro lugar (isso é decoração, cai na recusa §3).

**Revelação por scroll pede três redes, não uma.** `IntersectionObserver`
sozinho deixa conteúdo abaixo da dobra permanentemente invisível se o
observer não disparar a tempo (achado rodando a peça inteira em screenshot —
o fecho da página sumiu). Fix:
1. Sem JS, a classe que esconde nunca é aplicada — nada some.
2. O que já está visível na 1ª dobra no load nunca entra no grupo escondido.
3. `setTimeout` de ~3,5s revela tudo, mesmo se o observer falhar.

## 6. Piso de interação por modo

Peça estática só se justifica quando vai virar PDF, imagem ou slide projetado. Fora disso:

**Ler** (explicador, guia, relatório) — mínimo obrigatório:
- Toggle de tema com preferência persistida em `localStorage` e respeito a `prefers-color-scheme`.
- Orientação de leitura: índice lateral fixo, ou barra de progresso, ou âncoras por seção com estado ativo — pelo menos um.
- Link âncora em cada H2, e `scroll-margin-top` correto sob header fixo.
- Skip link real pro conteúdo.

**Operar** — acrescenta: estados de hover/foco/disabled/loading/vazio/erro, filtro ou busca quando a lista passa de ~12 itens, controle customizado (nunca `<select>` ou `<input type=date>` cru).

**Persuadir** — acrescenta: uma ação primária visível no primeiro viewport, prova concreta (screenshot, log, número real com fonte).

**Apresentar** — pode ser estático; aí o movimento é a transição entre telas.

## 7. Ritmo de página

- Densidade **varia**: um trecho denso paga um trecho quieto. Passagem de tabela densa → respiro → bloco editorial largo.
- Um foco por tela. A coisa que o leitor veio fazer domina por tamanho, posição, contraste ou pelo espaço em volta.
- A página termina ancorada num fechamento real (síntese, próximo passo concreto), não num card de "conclusão".
- Um ritmo de espaçamento do início ao fim; mais espaço acima do título do que abaixo.
- Assimetria controlada: coluna de leitura + margem de notas vale mais que duas colunas iguais.

## 8. Arquétipos que substituem o card grid

Biblioteca pra sair do default. Escolha pelo mecanismo da §2.

1. **Coluna editorial com margem de notas** — corpo em 68ch à esquerda, margem à direita com definição, número, aviso, citação. Ótimo pra explicador longo.
2. **Split fixo** — mídia/diagrama grudado (`position:sticky`) de um lado, texto rolando do outro; o diagrama muda de estado conforme a seção ativa.
3. **Eixo com marcos** — linha horizontal ou vertical, marcos com densidade real (dois marcos em março, nenhum em abril — e isso aparece).
4. **Tabela de decisão** — critérios nas linhas, opções nas colunas, célula com veredito. Substitui "3 cards comparando".
5. **Percurso de etapas** — nav lateral por etapa + progresso no topo + uma etapa por vez, com âncora e teclado. Foi o formato que o Abel aprovou em 21/08.
6. **Camadas empilhadas** — base larga sustentando topo estreito, com rótulo por camada. Pra cadeia de valor, stack, arquitetura.
7. **Ficha/dossiê** — cabeçalho com metadado (data, origem, status), campos rotulados, carimbo. Pra relatório interno e case-file (ver rota Arquivo em tokens §11).
8. **Antes/depois** — mesma estrutura repetida com a diferença marcada, não dois cards genéricos.
9. **Mapa de fluxo** — nós e arestas em SVG inline, rótulo em cada aresta, nó ativo destacado. Nunca imagem raster de diagrama.
10. **Lista densa com filtro** — pra inventário; tabela vira card só no mobile.

**Split fixo — scroll-spy, não clique.** Validado 24/08 trocando o percurso de
etapas (arquétipo 5, abas) por split fixo (arquétipo 2) na mesma peça: o
diagrama sticky destaca a etapa sozinho, sem depender de clique — e os
painéis do lado que rola ficam **todos visíveis o tempo todo** (nunca
`[hidden]`), que é o que resolve de vez a armadilha #8 (impressão perdendo
painel escondido) sem precisar de regra de `@media print` separada.

```js
var passos=[].slice.call(document.querySelectorAll(".stepitem")),
    paineis=[].slice.call(document.querySelectorAll(".panel"));
function marcar(id){
  passos.forEach(function(a){
    if(a.dataset.step===id)a.setAttribute("aria-current","true");
    else a.removeAttribute("aria-current");
  });
}
var vistos=new Map();
var spy=new IntersectionObserver(function(ents){
  ents.forEach(function(e){vistos.set(e.target.id,e.intersectionRatio)});
  var top=null,max=0;
  vistos.forEach(function(r,id){if(r>max){max=r;top=id}});
  if(top)marcar(top);
},{rootMargin:"-30% 0px -55% 0px",threshold:[0,.25,.5,.75,1]});
paineis.forEach(function(p){spy.observe(p)});
```

`rootMargin` assimétrico (`-30%`/`-55%`) é o que faz o marco trocar perto do
topo da viewport, não no centro — senão o painel muda tarde demais, já com o
próximo início visível. Nav vira `<a href="#painel">` (não `<button
role="tab">`): funciona sem JS por âncora nativa, `aria-current` no lugar de
`aria-selected`, `scroll-margin-block-start` no painel pra não ficar atrás
do header sticky ao pular.

## 9. Diagrama é conteúdo, não ilustração

Quando a peça explica um mecanismo, o diagrama é o protagonista:
- SVG inline com `currentColor` e tokens — acompanha o tema, não vira mancha branca no dark.
- Rótulo em toda aresta. Seta sem rótulo é enfeite.
- Legível em 360px: ou reflui, ou vira lista, ou rola em `overflow-x:auto` dentro do próprio container (o `<body>` nunca rola na horizontal).
- `<title>`/`<desc>` no SVG e `role="img"` com `aria-label`.

## 10. Contrato de direção — escrever antes do código

No comentário de abertura do arquivo, cinco blocos, no máximo 150 palavras. Se algum bloco parecer clima em vez de decisão, a direção ainda não foi tomada.

```
TESE:        a ideia que essa peça carrega + o arranjo padrão da categoria que ela recusa
MODO:        Ler | Operar | Persuadir | Apresentar — e por quê
MECANISMO:   o mecanismo do conteúdo em uma linha, e o arquétipo (§8) que o encarna
ASSINATURA:  o elemento que só existe nessa peça, e onde ele aparece
TEMA:        claro ou escuro, com a frase de cena de uso que decidiu (tokens §3)
```

## 11. Piso técnico

Composição decidida não basta se a peça chega lenta, dependente de CDN ou pulando na tela.

- **Self-contained sempre**: HTML único, CSS e JS embutidos, fonte em base64. Zero requisição externa — abre por `file://`, sobrevive a firewall, não depende de CDN vivo daqui a um ano.
- **CSS moderno é o default**, não enfeite: `@layer`, `light-dark()`, propriedades lógicas, `@container`, `:has()`, `@property`, `color-mix(in oklab)`, `animation-timeline: scroll()`, `startViewTransition()`. Detalhe e armadilhas em [tokens.md](tokens.md) §14.
- **JS só pra comportamento** que CSS não faz: estado de aba, persistência, preferência de tema. Barra de progresso, revelação e estado visual são CSS. Alvo: menos de 4KB.
- **Orçamento medido** antes de entregar — ver [verificacao.md](verificacao.md) §6. CLS ≤0.02, 0 requisição externa, 0 overflow horizontal, 0 par de contraste abaixo de 4.5.
- **Movimento nunca relayouta** — revelar por `clip-path`, não por `width`. Ver [verificacao.md](verificacao.md) §7.
