# ADL — Tokens

Camada visual do **Abel Design Language**. Fonte canônica: `second_brain_abel/notas_abel/GPT/Manual ADL/` (Paleta, Tipografia, Componentes). Este arquivo é a versão executável daquele manual: valores medidos, prontos pra colar.

Companion: [composicao.md](composicao.md) decide a ESTRUTURA da página (é lá que mora a diferença entre entrega boa e entrega genérica). [verificacao.md](verificacao.md) fecha o ciclo.

---

## 1. Primitivas de marca

Nunca usadas direto num seletor de componente. Só alimentam os tokens semânticos da seção 2.

```css
:root{
  /* núcleo canônico */
  --adl-navy:#0B2545;        /* autoridade — hero, header, footer, título */
  --adl-navy-deep:#081B33;   /* fundo mais fundo que navy (gradiente, sombra) */
  --adl-navy-card:#101F38;   /* superfície elevada em tema escuro */
  --adl-graphite:#2D3436;    /* texto e superfície escura neutra */
  --adl-teal:#0F6A6A;        /* link, conexão, modernidade */
  --adl-teal-lift:#5FB8B0;   /* teal legível sobre fundo escuro */
  --adl-gold:#C9A961;        /* premium, assinatura, marco */
  --adl-gold-deep:#A8874A;   /* gold escurecido — só borda/fundo, ver §4 */
  --adl-ivory:#F4EFE8;       /* canvas claro / texto sobre escuro */
  --adl-paper:#FBF8F3;       /* superfície elevada em tema claro */
  --adl-stone:#D8D0C7;       /* seção, borda, neutro */

  /* extensões controladas */
  --adl-terracotta:#B85C4E;      /* ação humana — fundo/borda */
  --adl-terracotta-deep:#9E4738; /* variante legível: texto e CTA (ver §4) */
  --adl-olive:#7A8B7F;           /* educação, apoio */
  --adl-wine:#6D1F2A;            /* ênfase séria, alerta elegante */
  --adl-warm-gray:#8B8178;       /* NÃO é texto — ver §4 */
  --adl-ink-muted:#5C5A54;       /* texto secundário do tema claro (AA) */
  --adl-ink-dim:#B9AFA1;         /* texto secundário do tema escuro (AA) */
}
```

## 2. Tokens semânticos — dois temas, uma gramática

O ADL é **dual-theme por padrão**: light sofisticado é o default de leitura, dark premium é o mesmo sistema com os papéis trocados. Componente nunca conhece `--adl-navy`; conhece `--bg`, `--ink`, `--accent`.

```css
:root{
  color-scheme: light;
  /* superfícies — elevação por tom, nunca por sombra dramática */
  --bg:        var(--adl-ivory);
  --surface-1: var(--adl-paper);          /* card, painel */
  --surface-2: #FFFFFF;                    /* dropdown, popover */
  --surface-sunken: var(--adl-stone);      /* faixa de seção, input */
  /* texto — quatro níveis, nunca dois */
  --ink:       var(--adl-graphite);        /* 11.09 AAA */
  --ink-2:     var(--adl-ink-muted);       /* 6.03 AA — apoio */
  --ink-3:     #6E6A62;                    /* metadado */
  --ink-title: var(--adl-navy);            /* 13.45 AAA */
  /* bordas — progressão, não binário */
  --line-subtle: rgba(45,52,54,.09);
  --line:        rgba(45,52,54,.16);
  --line-strong: rgba(45,52,54,.30);
  /* acento */
  --accent:      var(--adl-teal);          /* 5.58 AA — link/detalhe */
  --accent-ink:  var(--adl-ivory);
  --signature:   var(--adl-gold-deep);     /* marco, número, assinatura */
  --action:      var(--adl-terracotta-deep);
  --shadow-1: 0 1px 2px rgba(11,37,69,.06);
  --shadow-2: 0 6px 20px -8px rgba(11,37,69,.18);
}

:root[data-theme="dark"]{
  color-scheme: dark;
  --bg:        var(--adl-navy);
  --surface-1: var(--adl-navy-card);
  --surface-2: #16294A;
  --surface-sunken: var(--adl-navy-deep);
  --ink:       var(--adl-ivory);           /* 13.45 AAA */
  --ink-2:     var(--adl-ink-dim);         /* 7.11 AAA */
  --ink-3:     #94897B;
  --ink-title: var(--adl-ivory);
  --line-subtle: rgba(244,239,232,.08);
  --line:        rgba(244,239,232,.14);
  --line-strong: rgba(201,169,97,.34);
  --accent:      var(--adl-teal-lift);     /* 6.57 AA */
  --accent-ink:  var(--adl-navy);
  --signature:   var(--adl-gold);          /* 6.84 AA */
  --action:      var(--adl-terracotta);
  --shadow-1: 0 1px 2px rgba(0,0,0,.30);
  --shadow-2: 0 14px 40px -14px rgba(0,0,0,.55);
}
```

Se a peça é single-theme por decisão (palestra projetada, capa, PDF), declare só um bloco e **diga que foi decisão**. Omitir o toggle sem dizer é omissão, não escolha.

## 3. Escolher claro ou escuro

Nunca por categoria ("dashboard é escuro"). Escreva uma frase de cena de uso — quem, onde, sob que luz — e deixe a frase decidir.

| Cena | Tema |
|---|---|
| Leitura longa, diurna, tela de trabalho | Light sofisticado |
| Palestra, projeção, sala escura, capa | Dark premium |
| Peça que vai virar PDF ou impressão | Light, sombra desligada |
| Painel operacional consultado o dia todo | Light default + toggle persistido |

## 4. Contraste — medido em 24/08/2026

Fórmula WCAG 2.1 relative luminance. **Estes são os limites reais, não estimativa.**

Tema claro (sobre `--adl-ivory` / `--adl-paper`):

| Cor | sobre ivory | sobre paper | Veredito |
|---|---|---|---|
| `--adl-navy` | 13.45 | 14.52 | AAA — título livre |
| `--adl-graphite` | 11.09 | 11.97 | AAA — corpo livre |
| `--adl-wine` | 9.77 | 10.55 | AAA |
| `--adl-ink-muted` | 6.03 | 6.51 | AA — texto secundário |
| `--adl-teal` | 5.58 | 6.03 | AA — link livre |
| `--adl-terracotta-deep` | 5.38 | 5.82 | AA — CTA e texto |
| `--adl-terracotta` | 3.92 | 4.24 | **AA-large** — só ≥24px ou fundo |
| `--adl-warm-gray` | 3.33 | 3.60 | **FALHA** — nunca texto de conteúdo |
| `--adl-olive` | 3.15 | 3.40 | **AA-large** — só borda/fundo/rótulo grande |
| `--adl-gold-deep` | 2.95 | 3.18 | **FALHA como texto** — borda/fundo/número grande |
| `--adl-gold` | 1.97 | 2.12 | **FALHA** — confirma o aviso do manual |
| `--adl-gold-text` | 5.58 | 6.03 | AA — use este quando o ouro precisa ser letra |

Tema escuro (sobre `--adl-navy` / `--adl-navy-card`):

| Cor | sobre navy | sobre card | Veredito |
|---|---|---|---|
| `--adl-ivory` | 13.45 | 14.40 | AAA — corpo |
| `--adl-stone` | 10.09 | 10.80 | AAA |
| `--adl-ink-dim` | 7.11 | 7.61 | AAA — secundário |
| `--adl-gold` | 6.84 | 7.32 | AA — livre em escuro |
| `--adl-teal-lift` | 6.57 | 7.03 | AA — link |
| `--adl-warm-gray` | 4.04 | 4.32 | AA-large |
| `--adl-terracotta` | 3.43 | 3.67 | **AA-large** — só fundo/borda |

Pares de botão medidos: ivory sobre navy **13.45** · navy sobre gold **6.84** · ivory sobre `--adl-terracotta-deep` **4.96** · ivory sobre teal **5.58**. Ivory sobre `--adl-terracotta` puro dá **3.92** — reprova; por isso o CTA humano usa a variante deep.

**Regra que fecha:** `--adl-gold` no tema claro é ouro de *superfície e borda*, não de letra. Quando o ouro precisa ser letra sobre fundo claro, use `--adl-gold-text` (#755B2C, 5.58/6.03) — mesmo nível de contraste do teal, e continua lendo como ouro velho. No tema escuro `--adl-gold` puro já passa (6.84) e nada muda.

## 5. Tipografia

Duas famílias, papéis fixos (manual ADL):

- **Títulos:** Manrope 700/800.
- **Texto e interface:** Inter 400/500/600.
- **Rota editorial** (artigo longo, ensaio, peça autoral): Montserrat 600/700 em título + Inter/Source Sans 3 em corpo; Playfair Display 500 **só** em citação de destaque, nunca em parágrafo.
- **Dado numérico:** a mesma família com `font-variant-numeric: tabular-nums`. Mono só quando for código, comando ou medida — nunca como fantasia de "técnico".

Escala (clamp obrigatório, os números do manual são os extremos):

```css
--fs-display: clamp(2.4rem, 1.4rem + 4.4vw, 4.5rem);  /* 38 → 72 */
--fs-h1:      clamp(2.1rem, 1.5rem + 2.6vw, 3.5rem);  /* 34 → 56 */
--fs-h2:      clamp(1.6rem, 1.3rem + 1.4vw, 2.5rem);  /* 26 → 40 */
--fs-h3:      clamp(1.25rem, 1.1rem + .6vw, 1.75rem); /* 20 → 28 */
--fs-lead:    clamp(1.06rem, 1rem + .35vw, 1.25rem);  /* 17 → 20 */
--fs-body:    clamp(1rem, .97rem + .18vw, 1.125rem);  /* 16 → 18 */
--fs-label:   .8125rem;                                /* 13 */
```

Regras que não se negociam:
- Corpo entre **65 e 75ch**. Medida maior que isso = parede de texto.
- Display no máximo **6rem**; tracking mínimo **-0.04em** (nunca mais apertado que isso).
- `text-wrap: balance` em título, `text-wrap: pretty` em parágrafo.
- Hierarquia por peso + tamanho + tracking combinados. Se ao apertar os olhos o H2 não separa do corpo, está fraco.
- Proibido do manual: manuscrita como voz principal, serifa clássica na identidade inteira, peso fino, uppercase em parágrafo, tracking exagerado.

## 6. Geometria e espaço

```css
--radius-sm:8px; --radius:12px; --radius-lg:14px;  /* teto é 14 — nada de pill em card */
--sp-1:4px; --sp-2:8px; --sp-3:12px; --sp-4:16px; --sp-6:24px; --sp-8:32px; --sp-12:48px; --sp-16:64px; --sp-24:96px;
```

- Grid de 4px, sem exceção. Valor fora da escala é sinal de que ninguém decidiu.
- Mais espaço **acima** de um título do que abaixo dele — o título pertence ao que vem depois.
- Padding simétrico (TLBR iguais) a não ser que o conteúdo exija o contrário.
- Alinhamento forte, blocos retangulares, assimetria controlada — nunca caos decorativo.

## 7. Profundidade — escolher UMA estratégia

| Estratégia | Quando | Como |
|---|---|---|
| Só borda | Peça densa, técnica, operacional | `1px solid var(--line)` |
| Sombra única sutil | Leitura, peça acolhedora | `var(--shadow-1)` |
| Tom de superfície | Hierarquia sem sombra nenhuma | `--surface-1/2/sunken` |
| Sombra em camadas | Card premium, capa, destaque único | `var(--shadow-2)` + borda sutil |

Misturar duas na mesma peça é o erro mais visível de todos. Toda sombra tem deslocamento **e** blur — halo colorido sem deslocamento é decoração, não profundidade.

## 8. Acento — 60/30/10 com um dominante

60% Navy ou Ivory · 30% Graphite/Stone/neutros · 10% acento. **Um** acento domina a peça:

| Rota | Acento dominante | Uso |
|---|---|---|
| Autoridade profissional | Teal só em link/detalhe | bio, currículo, artigo executivo |
| Premium discreto | Gold ≤10% | case, portfólio, proposta, capa |
| Tecnologia humana | Terracota na ação | IA, CX, liderança, transformação |
| Educativo acessível | Olive + Teal | guia, aula, explicador, carrossel |
| **Quente autoral** | **Terracota lidera, Gold ornamenta, Teal só em link** | peça que representa o Abel diretamente: explicador autoral, apresentação, social |

### Escolher a rota — regra, não gosto do momento

| A peça é… | Rota |
|---|---|
| **Assinada pelo Abel**: explicador autoral, apresentação, dossiê, social, capa | **Quente autoral** ← default |
| Documento formal de terceiro: currículo, proposta comercial, contrato | Autoridade profissional |
| Case, portfólio, peça premium | Premium discreto |
| Material didático de produto, onde a marca não é o Abel | Educativo acessível |
| Dossiê interno / case-file | Arquivo (§11) |

O default é **Quente autoral** porque é o que o Abel escolhe quando manda referência. Rota fria só quando o contexto pede formalidade de terceiro — e aí é decisão declarada, não omissão.

### Quente autoral — a rota que o Abel escolhe na prática

Medida na referência que ele mandou em 24/08: creme **68,9%** · terracota **14,5%** · ouro **11,3%** · navy **2,9%** · teal **0,2%**. É a 60–30–10 do manual com **Terracota** no lugar do Teal como acento único, e Gold ornamental (fio, moldura, marco) em vez de decorativo.

Sintoma de que você errou a rota: a peça sai com duas cores (fundo + teal), 88% de creme vazio, e Gold/Terracota/Olive/Wine reduzidos a bolinha de 9px. Se a paleta tem dez tokens e a peça usa dois, a rota não foi escolhida — foi omitida.

Papéis semânticos que fazem a paleta inteira trabalhar sem virar arco-íris (cada cor um significado que **se repete**, nunca decoração):

| Cor | Papel | Onde encosta |
|---|---|---|
| Terracota | acento dominante, ação, o humano | régua, foco, chips "você", camada de aplicação |
| Wine | atenção séria | callout de erro, extremo do funil |
| Olive | a máquina, o automático | chips "máquina", camada dos labs |
| Gold | fundação, marco, procedência | moldura da assinatura, fio de seção, camada de base, nota de fonte, rodapé |
| Teal | **só** link e callout de insight | `a`, "Critério" |
| Stone | fundo de seção alternada | seções pares — é o que tira o vazio de 88% de creme |
| Navy | autoridade | título, extremo do funil, CTA no claro |

Rampa de funil quente, medida, sem `color-mix` (mistura de terracota com navy dá roxo morto `#3C3041`, que não é cor da paleta):

```css
--band-1: light-dark(#9E4738,#E0A08C);  /* Terracota  5.38 / 7.02 */
--band-2: light-dark(#7E2F2C,#E7BBAB);  /* transição  7.88 / 8.86 */
--band-3: light-dark(#6D1F2A,#EDD5CA);  /* Wine       9.77 /10.97 */
--band-4: light-dark(#0B2545,#F4EFE8);  /* Navy      13.45/13.45 */
```

Cuidado com a faixa Stone: ela derruba o contraste do texto de apoio. `--ink-3` tem que passar sobre **ivory, paper E Stone** — `#6E6A62` dá 4,34 sobre `#EDE6DB` e reprova; `#635F56` dá 5,13 e passa.

Proibido: Gold+Teal+Terracota com o mesmo peso · Terracota+Wine dominantes · Teal+Olive em áreas grandes · Gold+Terracota como dupla principal · pastel frio, magenta neon, roxo elétrico · cinza azulado frio como fundo.

Gradientes existem, mas **um por peça e com motivo** — nunca como enfeite de hero:
```css
--adl-gradient-authority: linear-gradient(135deg,#0B2545 0%,#0F6A6A 100%);
--adl-gradient-premium:   linear-gradient(135deg,#0B2545 0%,#2D3436 72%,#C9A961 140%);
--adl-gradient-human:     linear-gradient(135deg,#F4EFE8 0%,#D8D0C7 100%);
```
Texto em gradiente é proibido. Ênfase vem de peso e tamanho.

## 9. Componentes-base

```css
/* botão institucional */
.btn{background:var(--adl-navy);color:var(--adl-ivory);border-radius:var(--radius-sm);
     padding:12px 18px;font-weight:600;border:1px solid transparent}
.btn:hover{background:var(--adl-teal)}
/* premium — uma vez por bloco, no máximo */
.btn-premium{background:var(--adl-gold);color:var(--adl-navy)}
/* humano/ação */
.btn-action{background:var(--action);color:var(--adl-ivory)}
/* secundário */
.btn-ghost{background:transparent;color:var(--ink-title);border-color:var(--line-strong)}

/* card light */
.card{background:var(--surface-1);border:1px solid var(--line);border-radius:var(--radius);box-shadow:var(--shadow-1)}
/* card destaque dark */
.card-premium{background:var(--adl-navy);color:var(--adl-ivory);border:1px solid rgba(201,169,97,.28)}
```

Callouts por função — Insight: Teal · Evidência: Navy+Stone · Premium/case: Gold+Navy · Atenção: Wine (sem parecer erro de sistema). Borda colorida lateral acima de 1px é vício de card; a função vem do rótulo e do fundo, não de uma barra grossa.

## 10. Foco e movimento

```css
:focus-visible{outline:2px solid var(--accent);outline-offset:3px;border-radius:3px}
@media (prefers-reduced-motion:reduce){*{animation:none!important;transition:none!important;scroll-behavior:auto!important}}
```

`:focus-visible` global entra em toda peça, mesmo sem elemento interativo hoje. Motion: ver [composicao.md](composicao.md) §5 — é decisão de composição, não de token.

## 11. Rota Arquivo (variante escura de dossiê)

Variante legítima do ADL para **dossiê interno, case-file e relatório investigativo** — nasceu do dossiê de personas do Hermes. Não é outra marca: é a rota Premium discreto levada ao extremo, com neutros terrosos no lugar dos navy.

```css
:root[data-route="arquivo"]{
  --bg:#16140f; --surface-1:#201c15; --surface-2:#251f16; --surface-sunken:#100e0a;
  --ink:#ede6d6; --ink-2:#9c9280; --ink-3:#7d7360; --ink-title:#ede6d6;
  --line-subtle:rgba(58,51,39,.5); --line:#3a3327; --line-strong:#4d442f;
  --accent:#c98a34; --accent-ink:#16140f; --signature:#c98a34; --action:#c96f4a;
}
```

Quando usar a rota Arquivo, muda também a geometria: radius **2px** fixo (círculo real continua 50%), título em mono com tracking largo em uppercase, corpo em serifa. `#8a3324` (stamp) só como borda/carimbo — como texto usa `#c96f4a` (5.13 sobre o fundo). Fora de dossiê, essa rota não se aplica: o default do ADL é o dual-theme da §2.

## 12. Convivência com PeepConnect

Uma marca lidera por peça. Abel lidera → ADL domina, Peep aparece só em selo/case. Peep lidera → Peep domina, ADL só na assinatura. Nunca Gold ADL e vermelho Peep como CTAs concorrentes, nunca Manrope e Rajdhani no mesmo nível hierárquico.

## 13. Tipografia embutida e medida estável

Peça que representa o Abel é **self-contained**: abre por `file://`, funciona atrás de firewall, zero requisição externa. Fonte de CDN quebra os três.

**Embutir a fonte**, não linkar:

```bash
# variável latin, uma por família — Manrope ~24KB, Inter ~48KB
curl -s 'https://fonts.googleapis.com/css2?family=Manrope:wght@700;800&family=Inter:wght@400;500;600' \
  -A 'Mozilla/5.0 ... Chrome/126.0' | grep -A3 '/\* latin \*/'
# baixar os .woff2 e converter:
python3 -c "import base64,sys;print(base64.b64encode(open(sys.argv[1],'rb').read()).decode())" fonte.woff2
```

```css
@font-face{font-family:Manrope;font-weight:200 800;font-display:block;
  src:url(data:font/woff2;base64,...) format("woff2");
  unicode-range:U+0000-00FF,U+0131,U+0152-0153,U+2000-206F,U+20AC,U+2122,U+FEFF,U+FFFD}
```

`font-display:block` (não `swap`, não `optional`): com a fonte embutida não há rede, e `swap` ainda pinta o fallback antes — é o que gera reflow. `optional` **nunca carrega a fonte na primeira visita** — mede-se CLS zero e perde-se a tipografia da marca. Medido: `swap` → CLS 0.148 · `optional` → CLS 0 mas a marca some · `block` → CLS 0.0002 com a fonte certa.

**Medida em `em`, não em `ch`.** `ch` é a largura do glifo "0" — muda com a fonte. `max-inline-size:16ch` num h1 reflui a página inteira quando a fonte troca. Converter uma vez e fixar em `em`:

| Intenção | Escreva | Porque |
|---|---|---|
| corpo 68ch (Inter, ch≈0.63em) | `max-inline-size:42.9em` | mede igual em qualquer fonte |
| lead 62ch | `max-inline-size:39.1em` | idem |
| título 16ch (Manrope, ch≈0.61em) | `max-inline-size:9.8em` | `em` acompanha o `clamp()` do próprio título |

A regra de composição continua sendo 65–75 caracteres — só a **unidade** muda.

**Fallback calibrado** pro caso raro de a fonte embutida falhar:
```css
@font-face{font-family:"Inter fallback";
  src:local("Arial"),local("Helvetica Neue"),local("Liberation Sans"),local("DejaVu Sans");
  size-adjust:113.43%;ascent-override:85.4%;descent-override:21.3%;line-gap-override:0%}
```
`local("Arial")` sozinho não resolve em Linux — encadear faces que existem nos três sistemas. O `size-adjust` sai de medir: `ctx.measureText("0")` na fonte real ÷ na fonte de fallback.

## 14. CSS moderno — piso da camada visual

Base assumida: Chrome 123+, Safari 17.5+, Firefox 120+ (todas de 2023–24).

```css
@layer tokens, base, layout, components, motion;   /* cascata explícita */
:root{ color-scheme:light; --ink: light-dark(#2D3436,#F4EFE8) }  /* um bloco, dois temas */
:root[data-theme="dark"]{ color-scheme:dark }      /* o toggle muda o color-scheme */
@property --w{syntax:"<length-percentage>";inherits:false;initial-value:0%}
.card{ padding-inline:var(--sp-4); border-inline-start:1px solid var(--line) }  /* lógicas */
color-mix(in oklab, var(--a) 66%, var(--b))        /* mistura perceptual, não srgb */
```

- `light-dark()` colapsa os dois blocos de token em um. Funciona dentro de `color-mix()`.
- Propriedades lógicas (`inline-size`, `padding-inline`, `border-block-end`) em vez das físicas.
- `@property` pra custom property que anima ou precisa de tipo.
- `:has()` no lugar de classe de estado aplicada por JS.
- Barra de leitura por `animation-timeline: scroll(root block)` — o navegador anima pelo scroll, sem listener. JS só como reserva sob `CSS.supports`.
- `document.startViewTransition()` na troca de aba e de tema, sempre atrás de `prefers-reduced-motion`.

**Armadilha de container query:** `@container` estiliza **descendentes**, nunca o próprio container. Isto não funciona:
```css
.steps{container:steps / inline-size}
@container steps (max-width:820px){ .steps{grid-template-columns:1fr} }  /* ERRADO — nunca aplica */
```
O container tem que ser o **pai**:
```css
.sec{container:sec / inline-size}
@container sec (max-width:820px){ .steps{grid-template-columns:1fr} }     /* certo */
```
Sintoma: em tela estreita o componente continua em duas colunas e o texto vira uma coluna de uma palavra por linha. Só aparece em screenshot — a folha de estilo é válida e nenhum linter reclama.
