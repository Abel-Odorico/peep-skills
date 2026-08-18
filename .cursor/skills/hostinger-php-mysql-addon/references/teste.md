# Testar até deixar no ar

Não encerrar no “upload aceito”. O critério é HTTP **200** + HTML do produto.

## Sequência

```bash
curl -sI "https://<host>/"
curl -sL "https://<host>/" | head
```

Passou se:

1. Status **200**
2. Header `x-powered-by: PHP/8.x` (ou equivalente)
3. Cookie de sessão da app (se o front controller rodou)
4. `<title>` e um H1 do site (não “Erro interno”, não “ALGO DEU ERRADO”)
5. Asset estático (`/logo.png` ou CSS) → 200 `image/` ou `text/css`

Falhou se qualquer um: 403/404 Hostinger, 500 inglês, 500 Blade, placeholder WP.

## File Manager

- `public_html/{.htaccess,index.php,default.php,APPDIR}`
- `APPDIR/{app,public,vendor,.env}`
- `APPDIR/public/index.php` existe (deploy estático às vezes pula PHP)

## Banco

- phpMyAdmin do schema do addon: tabela `migrations` + conteúdo (`pages`, etc.)
- Contar linhas depois do `seed:content`. Lista vazia = migrate não rodou **neste**
  schema (usuário olhando o banco errado é comum).

## Home 500 dourado com banco cheio

Falta `.env` em `APPDIR/`. Republicar zip completo já com o arquivo, ou criar no
File Manager. Aí repetir o `curl`. Hard refresh (Cmd+Shift+R) no browser.

## Admin (opcional)

Login em `/admin` usa **e-mail**, não username. Seed de admin só com
`SEED_ADMIN_PASSWORD`. Senha fraca em produção só se o usuário pedir, e avisar
para trocar.
