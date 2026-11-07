# TV (navegador, sinalização, Android TV) e verificação

## Colocar na TV

1. **Navegador da TV**: abrir `/painel_tv` → aparece o código → parear pelo celular.
2. **App de sinalização / launcher que aceita só URL**: gerar o link direto `#k=`.
3. **App próprio Android TV (WebView)** — padrão que deu certo:
   - WebView **separado** para o painel, **sem** `addJavascriptInterface` (página remota não
     pode comandar apps/ajustes do aparelho);
   - `setJavaScriptEnabled(true)`, `setDomStorageEnabled(true)` (guarda o pareamento),
     `setTextZoom(100)`, `MIXED_CONTENT_NEVER_ALLOW`, sem acesso a arquivo;
   - `shouldOverrideUrlLoading`: só o host e o caminho do painel; o resto bloqueado;
   - `setWebChromeClient(new WebChromeClient())` (senão `confirm()` some em silêncio);
   - `FLAG_KEEP_SCREEN_ON` enquanto o painel está na tela;
   - D-pad chega como teclas 37/39/13 → a página troca/pausa sem código nativo;
   - Voltar sai do painel para a tela normal do app; erro de rede → aviso + tela normal;
   - suba `versionCode` para instalar por cima; teste "abrir do zero" × "voltar do segundo plano".
4. "Abrir quando a TV ligar" exige receiver de boot e varia por fabricante; prefira "abrir
   quando o app abrir" se o usuário não exigir o boot.

## Verificação antes de dizer "pronto"

- **Dados**: render por CLI como cada nível (admin, revenda) com sessão em pasta temporária;
  conferir isolamento e ausência de nomes no JSON.
- **Bordas por curl**: sem login 401; token falso 401; gestão sem login 401; QR sem sessão →
  login; API sem token 401; token de TV em outra rota 403; token no access.log = 0;
  revogado 401.
- **Visual**: Playwright 1920×1080 sobre o HTML renderizado com `<base href>` e a rota
  `?ajax=dados` interceptada com o JSON real; esperar a coreografia (~8 s) e trocar com
  `ArrowRight`; olhar CADA print (texto cortado, sobreposição, coluna estourando a faixa).
- Páginas logadas que redirecionam no headless: `page.set_content(html)` com o redirect
  neutralizado e service workers bloqueados.
- **Animação**: `record_video_dir` → MP4 (`libx264`, `yuv420p`) **e GIF**
  (`fps=12,scale=960,palettegen/paletteuse`), porque nem todo cliente abre vídeo.
- **App Android**: compilar contra `android.jar` da plataforma alvo com JDK baixado em pasta
  temporária se o SDK não estiver na máquina; assinatura e instalação ficam onde está a chave.
  Diga claramente o que foi testado na TV real e o que não foi.

## Entrega

- Dizer onde abrir (botão no início do produto + menu), endereço direto, como parear, como
  desconectar, rota da API.
- Documentar a API na página de integrações do produto (endereço, rota, autenticação, tabela
  de campos, erros, exemplo `curl`, aviso de guardar o token como segredo).
