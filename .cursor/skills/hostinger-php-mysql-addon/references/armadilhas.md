# Armadilhas

## Pastas

- Subdomínio como pasta do domínio pai expõe `.env` na URL do pai.
- Repo inteiro na raiz web = `app/` e `.env` públicos.
- `public/` do MVC é **subpasta** de `APPDIR/`, não o `public_html` da Hostinger.
- File Manager “vazio” muitas vezes é só o `default.php` do placeholder.

## Deploy

- `deployStaticWebsite` **sobe PHP**. Não é só HTML.
- Extract do zip **substitui** o `public_html`. Zip mínimo zera o site (fica só
  o que estava no arquivo → 404 “This Page Does Not Exist”).
- Sempre republicar o pacote **completo** (stubs + `APPDIR/` + vendor + `.env`).
- iCloud: não `rsync` o working tree; copiar para `/tmp` e zipar de lá.
- `cat` de arquivo iCloud para `/tmp` pode gravar stub dataless (arquivo zerado).

## Apache

- Rewrite sem pular `/` e `index.php` = loop = 500 inglês da Hostinger.
- Sem stub `default.php`, a Hostinger pode servir o placeholder mesmo com
  `index.php` presente.
- `storage:link` usa `symlink`, bloqueado em `disable_functions`. Uploads e
  fotos institucionais devem viver em `public/images/` (ou equivalente).

## Banco / `.env`

- Sem `.env` em `APPDIR/`: 1045 com usuário default do `config/database.php`.
- Banco cheio + `.env` ausente = phpMyAdmin ok e home 500 dourado.
- `#` na senha sem aspas = senha truncada = 1045.
- `DB_HOST` remoto no `.env` **do servidor** falha; no hPanel é `localhost`.
- Cliente `mysql` 9 local vs `mysql_native_password`: usar PHP/PDO.
- `seed` bloqueado em production; `seed:content` é o caminho.

## Leituras erradas da tela

| Tela | O que é |
|---|---|
| Bicicleta / “Está tudo pronto!” / instalar WP | `default.php` da Hostinger. Não instalar WP |
| 500 inglês genérico | loop de rewrite, PHP morto, ou zip que zerou o site |
| 500 dourado “ALGO DEU ERRADO” | MVC + Blade no ar; PDO/app exception (quase sempre `.env`) |
| 403/404 inglês “This Page Does Not Exist” | `public_html` vazio ou sem front controller |
| 200 + HTML institucional | no ar de verdade |

## MCP Hostinger

- Listar arquivos às vezes omite diretórios grandes (`vendor/`) no primeiro
  nível — conferir `APPDIR/vendor` direto.
- `getWebsiteFileContent` recusa `.env` e alguns logs (secrets / tipo).
- phpMyAdmin SSO (`getPhpMyAdminLink`) é o jeito de mostrar o banco ao usuário
  sem pedir senha no chat.
