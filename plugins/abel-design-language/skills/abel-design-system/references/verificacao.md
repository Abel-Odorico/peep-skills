# ADL — Verificação

Fecha o ciclo. Roda **depois** de construir e **antes** de dizer pronto. Cada item é uma checagem no resultado construído, não na intenção.

---

## 1. Prova de que existe e abre

```bash
test -f "$F" && wc -c "$F"
python3 - "$F" <<'PY'
import sys,html.parser
class P(html.parser.HTMLParser):
    def __init__(s):super().__init__();s.stack=[];s.void={'meta','link','br','hr','img','input','source','path','circle','line','rect','use','stop','polyline','polygon','ellipse','col','area','track','wbr'}
    def handle_starttag(s,t,a):
        if t not in s.void:s.stack.append((t,s.getpos()))
    def handle_endtag(s,t):
        if t in s.void:return
        while s.stack:
            o,p=s.stack.pop()
            if o==t:return
            print(f"  ! <{o}> aberta em {p} sem fechar")
p=P();p.feed(open(sys.argv[1],encoding='utf-8').read())
print("  ! sobraram abertas:",[t for t,_ in p.stack] or "nenhuma")
PY
```

Depois: contar tokens obrigatórios presentes, conteúdo exigido presente, links internos resolvendo.

**Regra honesta:** arquivo que faz parse **não é** verificação visual. Se não abriu no navegador ou não tirou screenshot, diga exatamente isso — "verifiquei sintaxe e tokens, não verifiquei render". Nunca declarar sucesso visual a partir de arquivo salvo.

## 2. Contraste — calcular, não estimar

Todo par cor-texto/fundo que a peça introduziu FORA da tabela de [tokens.md](tokens.md) §4 precisa ser medido:

```bash
python3 -c "
def lin(c):
    c=c/255; return c/12.92 if c<=0.03928 else ((c+.055)/1.055)**2.4
def L(h):
    h=h.lstrip('#'); r,g,b=[int(h[i:i+2],16) for i in (0,2,4)]
    return .2126*lin(r)+.7152*lin(g)+.0722*lin(b)
def cr(a,b):
    la,lb=L(a),L(b); hi,lo=max(la,lb),min(la,lb); return round((hi+.05)/(lo+.05),2)
print(cr('#FG','#BG'))"
```

Piso: corpo e placeholder **≥4.5**, texto grande (≥24px, ou ≥18.66px bold) **≥3.0**. Reprovou = troca o token, não afrouxa a regra. Texto secundário sobre superfície colorida se tinge a partir daquele matiz — nunca cinza neutro.

## 3. Checklist do render

**Tipografia** — corpo entre 65–75ch · display ≤6rem · tracking ≥ -0.04em · título com `balance` · rodar o texto REAL em cada breakpoint e corrigir o que estourar.

**Espaço** — tudo múltiplo de 4 · mais espaço acima do título que abaixo · grupo apertado, separação generosa · padding simétrico.

**Profundidade** — uma estratégia só · toda sombra com deslocamento e blur.

**Movimento** — um momento autorado, não a mesma entrada em toda seção · `prefers-reduced-motion` respeitado · conteúdo legível com JS desligado.

**Estados** — hover, foco, disabled, loading, vazio, erro. Faltar estado parece quebrado.

**Teclado** — `:focus-visible` visível em tudo que foca · ordem de tab sensata · skip link funcionando · `scroll-margin-top` sob header fixo.

**Responsivo** — testar em **360px**, 768px, 1280px, 1920px · `<body>` nunca rola na horizontal · tabela/diagrama largo rola dentro do próprio container.

**Semântica** — `<main>`, `<nav>`, `<header>`, `<footer>`, hierarquia de heading sem pular nível, `lang="pt-BR"`, `<title>` e `meta description` reais.

**Copy** — português do Brasil, acentuação 100% correta · frase que fecha, não frase que enche · erro nomeia causa e próximo passo · controle nomeia a ação · nada de placeholder ou lorem: se falta dado real, **pergunta**, não inventa.

## 4. As seis perguntas de auto-crítica

Responder internamente, nessa ordem, antes de entregar:

1. **Cobri o texto todo — a silhueta ainda diz o que é?** Se sobrou "hero + fileira de retângulos iguais", a forma não foi escolhida. Refaz a estrutura, não a cor.
2. **Consigo apontar cinco lugares concretos onde a assinatura aparece?** Se não, ela não existe.
3. **Onde tem enfeite sem função?** Gradiente sem motivo, círculo decorativo, badge que não informa, eyebrow em toda seção. Corta.
4. **Onde tem hedge ou frase de encher?** Corta.
5. **A prova de que funciona está junto da entrega, ou só a afirmação?** Contraste calculado, parse rodado, breakpoint testado — ou o que faltou dito em voz alta.
6. **Um projeto cliente teria a identidade sobrescrita por engano?** Mira, gestorpeep, Sinal, PeepNews têm tema próprio. Se sim, para e usa o tema do projeto.

Só depois das seis a entrega está pronta.

## 5. O teste da troca

Troque a paleta por uma paleta qualquer e a estrutura por um template padrão. Alguém notaria? Onde a troca não mudaria nada é exatamente onde você usou o default.

---

## 6. Orçamento medido — números, não impressão

Cada peça é medida no Chromium headless antes de entregar. Alvos:

| Métrica | Alvo | Como medir |
|---|---|---|
| Requisições externas | **0** | `performance.getEntriesByType("resource")` filtrando `file://` e `data:` |
| CLS | **≤ 0.02** (limite "bom" do Google é 0,1) | `PerformanceObserver` em `layout-shift` |
| `load` | ≤ 500ms local | `performance.getEntriesByType("navigation")[0].loadEventEnd` |
| Overflow horizontal | **false** em 390/500/768/1024/1280/1920 | `documentElement.scrollWidth > clientWidth` |
| Contraste | 0 par abaixo de 4.5 | varredura no DOM, os dois temas |
| JS | ≤ 4KB, só comportamento | contar bytes entre `<script>` |

Screenshot em modo claro **e** escuro **e** em 390px. Sem os três, a verificação não fechou.

### Sonda de métrica

```bash
python3 - <<'PY'
s=open('PAGINA.html',encoding='utf-8').read()
probe='''<script>
(function(){var cls=0;
new PerformanceObserver(function(l){l.getEntries().forEach(function(e){if(!e.hadRecentInput)cls+=e.value})})
 .observe({type:"layout-shift",buffered:true});
addEventListener("load",function(){document.fonts.ready.then(function(){setTimeout(function(){
 var nav=performance.getEntriesByType("navigation")[0],r=performance.getEntriesByType("resource"),d=document.documentElement;
 document.title="F|externos="+r.filter(function(x){return x.name.indexOf("file://")!==0&&x.name.indexOf("data:")!==0}).length
  +"|load="+Math.round(nav.loadEventEnd)+"|cls="+cls.toFixed(4)
  +"|overflowX="+(d.scrollWidth>d.clientWidth+1);
},900)})});})();
</script>'''
open('m.html','w',encoding='utf-8').write(s.replace('</body>',probe+'\n</body>'))
PY
for W in 1920 1280 1024 768 500; do
  chromium-browser --headless --no-sandbox --disable-gpu --virtual-time-budget=9000 \
    --window-size=$W,900 --dump-dom file://$PWD/m.html 2>/dev/null \
    | grep -o '<title>F|[^<]*' | sed "s|<title>|[$W] |"
done
```

Quando o CLS não fecha, a mesma sonda com `e.sources` nomeia o elemento que desloca — trocar `document.title` por:
`out.push(e.value.toFixed(4)+" "+sc.node.tagName+"."+sc.node.className+" dy="+Math.round(sc.currentRect.y-sc.previousRect.y))`.

### Contraste no DOM, os dois temas

Gerar **dois arquivos** — um com `data-theme="dark"` fixo no `<html>` e o `apply()` do JS forçado — e medir cada um. Virar o tema em runtime e ler `getComputedStyle` na sequência dá número errado: a recalculação de `light-dark()` corre com a leitura. Sintoma do erro: contraste 1.00 (frente igual ao fundo) em elemento que na tela está perfeitamente legível.

Para o elemento-assinatura, conferir o **pixel renderizado** do PNG com PIL, não o valor computado — é a única leitura que não tem como estar errada:

```python
from PIL import Image
im=Image.open("shot.png").convert("RGB")
fundo=im.getpixel((300,706)); texto=im.getpixel((100,706))
# aplicar a fórmula de luminância relativa nos dois
```

## 7. Movimento não pode relayoutar

Animar `width`, `height`, `top`, `margin` ou custom property que alimenta layout gera layout shift — entra no CLS mesmo sendo animação decorativa e intencional. Revelar com `clip-path: inset(0 100% 0 0 round <radius>)` → `inset(0 0 0 0 round <radius>)`: mesmo efeito visual, só pintura, CLS zero, e o texto dentro não esmaga como aconteceria com `scaleX()`.

## 8. Quatro defeitos que só aparecem se você for procurar

Nenhum destes aparece em parse, linter ou screenshot de tela cheia. Todos são reais e todos já passaram batido uma vez.

**Flash de tema.** Script de tema no fim do `<body>` = a página pinta clara e depois vira escura. Também conta como layout shift. O tema tem que ser decidido antes do primeiro paint, em script inline no `<head>`:
```html
<script>(function(){try{var t=localStorage.getItem("adl-tema")||
(matchMedia("(prefers-color-scheme: dark)").matches?"dark":"light");
document.documentElement.setAttribute("data-theme",t)}catch(e){
document.documentElement.setAttribute("data-theme","light")}})();</script>
```
O script principal depois só **lê** o que o head já decidiu — nunca decide de novo. Medido: mover essa decisão pro head derrubou o CLS de 0,0136 pra 0,0000 na largura estreita.

**Impressão come o conteúdo.** Percurso em abas: no papel sai **uma** aba e as outras três somem. Peça de leitura precisa de `@media print` que abra tudo:
```css
@media print{
  :is(.head,.progress,.tbtn,.skip,.next,.stepnav){display:none!important}
  .panel[hidden]{display:block!important}     /* o percurso inteiro sai */
  .panel{break-inside:avoid;background:#fff;border-color:#999;box-shadow:none}
  :is(h1,h2,h3){break-after:avoid}
  .tw{overflow:visible;border:0} table{min-inline-size:0;font-size:9.5pt}
  :is(.band,.layer.l3){print-color-adjust:exact}   /* a assinatura sobrevive */
}
```
Como conferir sem imprimir: trocar `@media print{` por `@media screen{` numa cópia e contar `.panel` com `display!=="none"`. Tem que dar 4/4.

**Alto contraste do sistema.** Em `forced-colors: active` o SO substitui as cores e a estrutura desaparece se ela dependia só de fundo. Devolver a borda e usar as cores do sistema:
```css
@media (forced-colors:active){
  :is(.band,.layer,.panel,.rule,.tw,.ritual,.box){border:1px solid CanvasText}
  [aria-selected="true"]{outline:2px solid Highlight;outline-offset:-2px}
  :is(.progress>i,.gauge){forced-color-adjust:none;background:Highlight}
}
```

**`prefers-contrast: more`.** Sobem as bordas e o texto de apoio; a cor de marca fica. É override de token, não de componente:
```css
@media (prefers-contrast:more){
  :root{--line:light-dark(rgb(45 52 54/.46),rgb(244 239 232/.42));
        --ink-2:light-dark(#3F3D38,#D8D0C7);   /* 9.48 / 10.09 */
        --ink-3:light-dark(#454239,#C3B8A8)}   /* 8.78 /  7.87 */
}
```

Acréscimos baratos que entram junto: `<meta name="theme-color">` nos dois esquemas (pinta a barra do navegador no celular), `::selection` com o acento, `scrollbar-color`, e `hyphens:auto` abaixo de 520px.

## 9. O último CLS: a passada de layout com fonte de fallback

Depois de embutir a fonte, mover o tema pro `<head>` e trocar `ch` por `em`, ainda sobra um deslocamento em tela estreita. Causa: com `font-display:block` o navegador **layouta uma vez com a métrica do fallback** (texto invisível) e relayouta quando a fonte real entra. Um parágrafo que perde uma linha nessa troca empurra tudo abaixo dele.

Não dá pra eliminar isso ajustando `size-adjust`: a face de fallback que resolve na SUA máquina não é a que resolve na do leitor, e a calibração só vale pra uma delas.

A escolha é entre pintar cedo e não deslocar. Janela curta resolve as duas:

```html
<style>.fonts-pending body{visibility:hidden}</style>
<script>(function(){var d=document.documentElement;
d.className+=" fonts-pending";                   /* posto por JS: sem JS nunca esconde */
var solta=function(){d.className=d.className.replace(/\s*fonts-pending/,"")};
setTimeout(solta,150);                            /* teto duro */
if(document.fonts&&document.fonts.load){
  Promise.all([document.fonts.load("800 1em Manrope"),
               document.fonts.load("400 1em Inter")]).then(solta,solta);
}else solta();})();</script>
```

Duas pontas, ambas medidas:
- **Fonte pronta dentro dos 150ms** — a primeira renderização já sai com a fonte certa, CLS **0,0000**, atraso imperceptível.
- **Fonte demorou** — a página pinta com o fallback e o deslocamento residual fica em **0,0136**, sete vezes dentro do limite "bom" de 0,1.

Nunca esperar `document.fonts.ready`: ele resolve só quando o ciclo inteiro de fontes assenta (medido: 307–354ms, contra 244ms das duas faces). Nunca pôr a classe no HTML — só via JS, senão quem tem JS desligado fica com a página em branco pra sempre. Nunca sem teto de tempo.
