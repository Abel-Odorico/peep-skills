---
name: tv-dashboard
description: >
  Cria painéis de TV / modo apresentação para SaaS: tela cheia que roda sozinha numa TV ou
  telão, indicadores em rodízio com gráficos animados (D3), faixa de cotações estilo bolsa,
  dados por conta (isolamento entre clientes/revendas), TV autenticada SEM login por token de
  dispositivo com escopo mínimo, pareamento por código + QR (estilo Netflix), link direto com
  token no fragmento (#k=), API JSON da mesma fonte de dados e embutir em app Android TV
  (WebView). Use quando pedirem "painel para TV", "dashboard de TV", "modo apresentação",
  "telão", "painel animado estilo Nasdaq/bolsa", "conectar TV", "parear TV com código",
  "painel rodando sozinho na TV", "token de TV", "API do painel", ou /tv-dashboard.
---

# TV Dashboard — painel de TV com tela, rota e autenticação no mesmo padrão

Padrão extraído de um painel em produção (SaaS de cobrança, PHP + MariaDB, nginx + PHP-FPM),
mas vale para qualquer stack. Três peças que nascem juntas e compartilham **uma** função de dados:

```
            ┌───────────────── montar_dados(conta) ─────────────────┐
            │  só leitura · escopo da conta · sem nome de pessoa      │
            └──────┬───────────────────────┬──────────────────────────┘
   TELA  /painel_tv  (HTML público,     ROTA  GET /api/v1/painel/tv
   sem dado; números via ?ajax=dados)   (Bearer token)
            │
   AUTENTICAÇÃO: sessão (logado) │ token de TV (cabeçalho) ← pareamento por código/QR ou #k=
```

## Ordem de trabalho

1. **Pergunte o que não dá para deduzir** (e só isso): quem usa (admin, revenda, cliente final),
   quais indicadores, gatilho de abertura na TV. Mensagem com `[campo em branco]` = pergunte.
2. **Regras de visibilidade primeiro** (ver abaixo). Escreva-as no topo do arquivo de dados.
3. **Função de dados única** → [references/arquitetura-e-dados.md](references/arquitetura-e-dados.md).
4. **Autenticação de dispositivo** → [references/autenticacao-e-pareamento.md](references/autenticacao-e-pareamento.md).
   Se precisar de coluna/enum/tabela nova: escreva a migração, meça o alcance e **peça
   autorização antes de rodar**.
5. **Tela** → [references/visual-e-animacao.md](references/visual-e-animacao.md). Use a paleta
   e as fontes da **marca do produto** (pergunte qual, se houver mais de uma), não a sua.
6. **TV / WebView** → [references/tv-e-verificacao.md](references/tv-e-verificacao.md).
7. **Verifique e mostre**: prints de todas as telas + GIF da animação (vídeo nem sempre abre
   do lado do usuário), testes de isolamento e de token por `curl`.
8. **Documente a API** na página de integrações do próprio produto (endereço, rota,
   autenticação, campos, erros, exemplo).

## Regras de visibilidade (não negociar sem pedido explícito)

- Todo número **detalhado** é da conta que está vendo — inclusive do admin, se for isso que o
  dono pediu. Painel de TV fica à vista: na dúvida, menos dado.
- Admin pode ganhar uma tela de **totais da plataforma só com contagens**. Nunca valor, nome ou
  número individual de outra conta.
- Revenda/sub-conta nunca vê nada fora dos próprios clientes. Teste isso renderizando como ela.
- **Nenhum nome de pessoa** no JSON nem na tela. Se precisar de lista, use agregados.
- O isolamento é feito no SQL (filtro pelo dono em toda consulta), não escondendo na tela.

## Regras de autenticação (resumo)

- HTML da tela é público e **não carrega dado**; todo número vem de `?ajax=dados` autenticado.
- Token de dispositivo com **escopo mínimo** (só a rota do painel; qualquer outra = 403),
  guardado só como hash, revogável, contado à parte dos tokens de API comuns.
- Token **só em cabeçalho** (`X-TV-Token` / `Authorization: Bearer`). Nunca em query string:
  cai no access.log. No link direto vai no **fragmento** (`#k=`), que o navegador não envia.
- Pareamento: código curto + segredo do aparelho; entrega do token **uma única vez**; limite
  por IP no início e nos erros; código expira em 10 min.
- 401 na TV → apagar o token guardado e voltar para a tela de código (sem loop de erro).

## Regras de tela (resumo)

- **Palco fixo 1920×1080 escalado por `transform`** (como slide): fica idêntico em qualquer TV.
- Um indicador por vez, rodízio (aleatório sem repetir até passar por todos, ou ordem fixa),
  ~60 s, dados novos a cada troca; faixa de cotações rodando embaixo; relógio; "ao vivo".
- **Toda animação entra com coreografia e depois segue em loop** (nada fica estático).
- Texto mínimo 20–22 px no palco de 1080; números grandes encolhem sozinhos se não couberem.
- Navegador de TV é antigo: sem `clamp()`, `gap` em flexbox, `color-mix`, `?.`, `??`, `inset`.
- Recarrega sozinho a cada ~6 h; mantém a tela acesa; esconde cursor/botões quando parado.

## Armadilhas reais (já aconteceram)

- Pagamento baixado à mão grava hora 00:00 → gráfico "hora a hora" vira linha reta. Prefira
  dia a dia (últimos 14 dias).
- Primeiro mês residual (1 pagamento antes de o sistema valer) gera "+5.000%". Comece a série
  no primeiro mês com ≥ 10% do maior valor.
- Projeção por "taxa de renovação" ignora cliente novo e despenca. Use receita recorrente atual
  × tendência dos últimos meses fechados, limitada (±10%/mês), e **escreva a fórmula na tela**.
- Média de tempo de resposta é puxada por ticket reaberto; prefira "% em até N min" ou mediana.
- Fonte de exibição larga (ex.: Orbitron) estoura a coluna com 5 dígitos → encolher no fim do
  contador.
- WebView sem `WebChromeClient` engole `confirm()`; página remota no mesmo WebView que tem
  ponte JS nativa ganha poder sobre o aparelho → use WebView separado sem ponte.
