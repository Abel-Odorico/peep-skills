# MySQL no compartilhado

## Criar e ligar

1. Banco + usuário no hPanel (prefixo da conta, ex. `u123_app`).
2. Atribuir o banco ao **addon**, não ao domínio pai.
3. phpMyAdmin abre esse schema. Lista vazia = migrate ainda não rodou.

## Quem conecta de onde

| Origem | `DB_HOST` |
|---|---|
| PHP no próprio hPanel | `localhost` |
| Laptop / PDO remoto | host remoto do phpMyAdmin (`auth-db….hstgr.io`) + regra de IP em “MySQL remoto” |

Trocar os dois no mesmo `.env` quebra um dos lados. O arquivo no servidor usa
`localhost`. O `.env` temporário no `/tmp` do Mac usa o host remoto.

## Dotenv

- `.env` vive em `APPDIR/.env`. Sem esse arquivo o app usa defaults do
  `config/database.php` (usuário tipo `sarsur` em `127.0.0.1`) → **1045**.
- Valor com `#` **precisa de aspas**. Sem aspas o dotenv trata o resto da linha
  como comentário e a senha chega truncada → 1045 mesmo com usuário certo.
- Não commitar `.env`. Não colar senha em LEARNINGS, PR ou chat público.

Campos mínimos no servidor (valores ilustrativos):

```
APP_ENV=production
APP_DEBUG=false
APP_URL=https://sub.dominio
APP_KEY=base64:...
DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=u123_app
DB_USERNAME=u123_app
DB_PASSWORD="senha-com-#-entre-aspas"
```

## Migrate e seed

Do laptop (PDO remoto, senha já entre aspas):

```bash
cd /tmp/<pacote>
php bin/console migrate
php bin/console seed:content
```

`seed` (cheio) costuma recusar `APP_ENV=production`. `seed:content` semeia
páginas/serviços/settings. Admin e cliente demo **só** nascem se
`SEED_ADMIN_PASSWORD` / `SEED_DEMO_PASSWORD` existirem.

No servidor, se houver CLI:

```bash
/opt/alt/php84/usr/bin/php bin/console migrate
/opt/alt/php84/usr/bin/php bin/console seed:content
```

Cron do hPanel: comando máximo **255** caracteres — não use cron para gravar
`.env`.

## Cliente MySQL 9 local

O CLI Homebrew MySQL 9 pode recusar `mysql_native_password` do servidor
Hostinger. Preferir PDO/PHP (`bin/console`) em vez de `mysql` CLI.

## Como colocar o `.env` no servidor

Ordem boa:

1. Incluir `APPDIR/.env` no **zip completo** e republicar (`deployStaticWebsite`).
2. File Manager: criar o arquivo na pasta `APPDIR/` (não em `public/`).

Ordem ruim:

- Zip só com `.env` ou só com `.htaccess` → extract substitui o `public_html`.
- Cron com o conteúdo do `.env` → estoura 255 chars e deixa secret no painel.
