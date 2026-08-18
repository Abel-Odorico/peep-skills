---
name: hostinger-php-mysql-addon
description: >
  Hospeda um site PHP/MySQL no compartilhado Hostinger (hPanel) em subdomínio
  addon isolado, com pasta do app fora da raiz web, banco preenchido (migrate +
  seed) e teste até HTTP 200. Use quando o usuário pedir hospedar na Hostinger,
  subir PHP no hPanel, criar subdomínio addon, organizar public_html, preencher
  MySQL/phpMyAdmin, corrigir 500/404/placeholder “Está tudo pronto!”, ou disser
  que Netlify/Vercel não serve. Também use ao invocar /hostinger-php-mysql-addon.
  Não use para VPS Nginx/rsync, WordPress, ou app só estático/Node.
---

# Hostinger compartilhado — PHP + MySQL + subdomínio addon

Leva um MVC PHP (`public/` como document root lógico) ao **hPanel compartilhado**
até a URL responder 200 com o HTML do produto. Referência de campo: Sarsur em
`sarsur.peep.net.br` (2026-08).

Não é o fluxo de VPS (`rsync` → `/var/www` + Nginx). Não instala WordPress.

## Pré-leitura

1. `references/layout.md` — addon isolado vs pasta no domínio pai; stubs vs app
2. `references/banco.md` — MySQL, dotenv, migrate, seed, remoto vs localhost
3. `references/armadilhas.md` — zip que zera o site, loop 500, senha com `#`
4. `references/teste.md` — o que cada tela significa e o critério de “no ar”

Templates: `assets/templates/` (trocar `APPDIR` pelo nome da pasta do app).

## Quando usar

- “Hospeda isso na Hostinger / no hPanel”
- “Sobe o PHP neste subdomínio”
- phpMyAdmin vazio, home 500 dourado, 404 inglês, ou tela da bicicleta
- Pedido de pasta organizada no `public_html` (não jogar o repo na raiz web)
- MCP Hostinger (`deployStaticWebsite`, File Manager, MySQL, cron)

## Fluxo (não pular o teste)

1. Confirmar stack PHP + MySQL. Netlify/Vercel não hospedam isso.
2. Criar o site como **addon isolado** (`domains/<host>/public_html`), nunca
   como pasta dentro do `public_html` do domínio pai.
3. DNS A/AAAA do subdomínio no mesmo IP do addon. PHP ≥ versão do `vendor`
   (Composer no Mac 8.5 ⇒ hPanel 8.4+).
4. Criar MySQL, atribuir ao addon. Acesso remoto só se o migrate for do laptop.
5. Empacotar **fora do iCloud** (`/tmp`): `composer install --no-dev`, build da
   SPA/assets, `vendor/`, `storage` gravável. Não `rsync` a pasta iCloud.
6. Layout no `public_html`:

   ```
   public_html/
     .htaccess          ← reescreve para APPDIR/public/, pula / e index.php
     index.php          ← require APPDIR/public/index.php
     default.php        ← o mesmo stub (DirectoryIndex da Hostinger)
     APPDIR/            ← app/, bootstrap/, config/, vendor/, public/, .env
   ```

7. Subir zip **completo** (`deployStaticWebsite` aceita PHP, ou File Manager).
   Zip só com `.htaccess` **apaga** o `public_html`.
8. Gravar `.env` em `APPDIR/.env` (nunca em `public/` nem só na raiz web).
   `DB_HOST=localhost` no servidor. Senha com `#` entre aspas no dotenv.
9. `php bin/console migrate` e `seed:content` (o `seed` cheio costuma bloquear
   em `APP_ENV=production`). Admin só se `SEED_ADMIN_PASSWORD` existir.
10. Testar de verdade: `curl -sI https://<host>/` → **200** + `PHP/8.x` + HTML
    institucional. Não declarar “no ar” com 500 da app, 404 ou placeholder.

## Regras de ouro

- Idioma **pt-BR** com o usuário.
- Nunca versionar `.env`, senha, `APP_KEY` ou token. Não colar secret na skill
  nem no LEARNINGS.
- `symlink` está em `disable_functions` — não depender de `storage:link`.
- Cron do hPanel limita comando a **255 caracteres** — não escreva `.env` por cron.
- O 500 dourado da app (“ALGO DEU ERRADO”) é PHP vivo + PDO falho, não o
  placeholder da Hostinger.

## Saída esperada

1. URL no ar e o que o `curl` mostrou (status + trecho do HTML)
2. Onde está o app (`APPDIR`) e o `.env`
3. Banco: migrate/seed feito ou o que faltou (sem secrets)
4. Armadilhas tocadas

## Instalação multi-harness

```bash
bash scripts/install-harnesses.sh --target /caminho/do/projeto --scope project
# ou --scope global
```
