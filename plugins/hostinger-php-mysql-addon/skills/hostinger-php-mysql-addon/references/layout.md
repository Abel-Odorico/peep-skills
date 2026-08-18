# Layout no hPanel

## Addon isolado

O subdomínio vira um site próprio:

```
/home/<user>/domains/<sub.dominio>/public_html/
```

Não criar `pai.com/public_html/APPDIR/`. Isso publica `.env` em
`https://pai.com/APPDIR/.env`.

Git do hPanel cloneia na raiz web. O repo inteiro na raiz expõe `app/`,
`vendor/` e `.env`. Por isso a pasta do MVC fica **dentro** de `APPDIR/` e a
raiz web só tem stubs.

## O que vai em cada lugar

| Caminho | Papel |
|---|---|
| `public_html/index.php` | `require __DIR__ . '/APPDIR/public/index.php';` |
| `public_html/default.php` | Igual ao `index.php` — a Hostinger usa `DirectoryIndex default.php` |
| `public_html/.htaccess` | Rewrite de assets/rotas para `APPDIR/public/$1`, **pulando** `/`, `index.php`, `default.php` e `APPDIR/public/` |
| `public_html/APPDIR/` | Código: `app/`, `bootstrap/`, `config/`, `database/`, `routes/`, `resources/`, `vendor/`, `storage/`, `public/`, `.env` |
| `APPDIR/public/` | Front controller, CSS/JS, imagens, SPA. É o document root lógico |
| `APPDIR/.env` | Secrets. Irmão de `app/`, nunca filho de `public/` |

`APPDIR/public/index.php` continua usando `dirname(__DIR__) . '/bootstrap/app.php'`
— a base path é `APPDIR/`, não `public_html/`.

## Rewrite

Sem `RewriteCond` pulando `/` e `index.php`, `RewriteRule ^(.*)$ APPDIR/public/$1`
entra em **loop** e a Hostinger devolve 500 genérico em inglês.

O `.htaccess` da raiz também nega download de `.env` e `composer.json`.

Templates em `assets/templates/`. Trocar `APPDIR` (ex.: `sarsur`).

## Empacotar

- Montar o zip em `/tmp`, não na pasta iCloud do projeto (`rsync` trava em `storage/`).
- Incluir `vendor/` já instalado. O Git da Hostinger **não** roda `composer`/`npm`.
- SPA (`admin-spa`) e CSS da landing: buildar antes e ir em `APPDIR/public/`.
- `storage/` com `logs`, `cache`, `framework` graváveis (chmod, dono do user do hPanel).

## PHP

`vendor/` gerado no Mac com PHP 8.5 dispara `platform_check` se o hPanel estiver
em 8.3. Subir o PHP do addon para **8.4+** (ou gerar o vendor com a mesma major
do servidor).
