# Armadilhas (Sarsur / iCloud / PHP)

## Formulários públicos

- Alpine `leadForm` sem CSRF no bundle compilado → POST `/leads` 419. Preferir POST nativo.
- `x-cloak` + JS antigo = diagnóstico invisível. Perguntas no HTML do servidor.
- `{{ e(json_encode()) }}` escapa duas vezes e quebra `JSON.parse`.
- `flashNow` só em `_flash_now` morre no redirect: gravar também `_SESSION['_flash']`.
- `Response::back()` sem Referer vai para `/` e some a confirmação — redirecionar para a rota nomeada.
- WhatsApp sem número: CTA cai em `/contato`, não em `wa.me` vazio.

## Kanban

- `complete=1` esconde lead de contato.
- `temperature` null na última coluna = “sumiu”.
- Bundle antigo em `public/admin-spa` até `npm --prefix admin-spa run build` (hard refresh).

## PHP / iCloud

- Built-in server: 30s de timeout e **single-thread**. POST local pode levar dezenas de segundos enquanto o iCloud hidrata `vendor`.
- Pest/autoload trava na pasta iCloud — copiar para `/tmp` (não usar `cat`: stub dataless zera o destino).
- `iconv` TRANSLIT neste locale hifeniza `ã`. `slugify` com mapa explícito de acentos.
- `move_uploaded_file` só em upload HTTP; fallback `copy` para teste local.

## Settings / boolean

- CRUD genérico bloqueia `api_key`/`password` — IA e SMTP só em `crm.*`.
- Templates/grupos via `ensureDefaults` no primeiro GET, sem depender do seed.
- Seed de admin/demo pula se `SEED_*_PASSWORD` estiver vazio (não versionar `.env`).
