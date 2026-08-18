# Arquitetura híbrida

## O que permanece PHP

- Site público (Blade + Alpine mínimo)
- Portal do cliente
- Sessão `*_admin`, CSRF, rate limit, uploads privados
- Eloquent / MySQL

## O que entra React

Pasta `admin-spa/`:

- Vite, `base: '/admin-spa/'`
- `build.outDir` → `public/admin-spa` (`emptyOutDir: true` só nessa pasta)
- Dev: `public/hot-admin` com origin `http://127.0.0.1:5174`

O PHP (`SpaController` / `AdminSpaService`) injeta o bootstrap no HTML:

```html
<script>window.__SARSUR__={"csrf":"...","user":{...}};</script>
```

Rotas Blade legado (`/admin/painel`, `/admin/leads`, …) redirecionam para `/admin/app/*` se a SPA existir. Curl anônimo cai no guard (302 login), não no redirect.

## Auth e API

| Peça | Detalhe |
|------|---------|
| Cookie de sessão | o mesmo do login Blade |
| Header | `X-CSRF-TOKEN` + `X-Requested-With: XMLHttpRequest` |
| `Request::input` | lê JSON além de `$_POST` |
| `session_regenerate_id` | troca CSRF — login/`/me` devolvem o token novo |
| Settings | chave com `secret\|token\|password\|api_key` não grava nem devolve no CRUD genérico |
| CRM | chaves `crm.ai.*` e `crm.mail.*` via endpoint próprio; vazio não apaga secret |

Boolean de setting: `'0'` / `'false'` / `''` são falso. `(bool)'0'` em PHP é true — não usar.

Checkbox multipart chega como string; FormData no fetch não força `Content-Type: application/json`.

## Build

```bash
npm --prefix admin-spa run build   # painel
```

Landing Vite (`npm run build` na raiz) pode travar no iCloud e `emptyOutDir` no `public/` apaga o site. Landing: build em `/tmp` e copiar `public/assets`.
