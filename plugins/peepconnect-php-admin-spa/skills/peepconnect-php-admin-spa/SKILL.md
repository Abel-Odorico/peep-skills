---
name: peepconnect-php-admin-spa
description: >
  Sobe um admin React (Vite) em cima de um site PHP/Blade/MySQL já existente —
  sessão do painel, API JSON, CRM Kanban (coluna Entrada), catálogos vivos de
  OpenRouter (gratuitos + openrouter/free), GPT-5.6 Sol/Terra/Luna e Gemini 3.x.
  Use quando o usuário pedir admin híbrido PHP+SPA, CRM de leads/diagnóstico,
  Kanban de pipeline, modelos grátis OpenRouter, GPT 5.6 Sol Terra Luna/Lua,
  catálogo Gemini atual, ou disser para não clonar Clerk/Turso/Express em cima
  de um site PHP. Também use ao invocar /peepconnect-php-admin-spa.
---

# PeepConnect — PHP site + Admin SPA + CRM

Skill para **não** replicar o Model Designer Panel (Clerk + Express + Turso).
Quando o site institucional já é PHP/Blade/MySQL, o painel entra como SPA React
no mesmo domínio e na mesma sessão.

Referência de campo: implementação Sarsur Consultoria (2026-08).

Não confundir com `peepconnect-model-designer-panel` (clonar o painel Node).

## Pré-leitura

1. `references/arquitetura.md` — pastas, auth, CSRF, build
2. `references/crm-kanban.md` — pipeline, Entrada, contato vs diagnóstico
3. `references/catalogos-ia.md` — OpenRouter grátis, GPT-5.6, Gemini 3.x
4. `references/armadilhas.md` — iCloud, Alpine, flash, cache de modelos

## Quando usar

- “Admin React no site PHP”
- “CRM / Kanban de leads”
- “OpenRouter modelos gratuitos / automáticos”
- “GPT 5.6 Sol, Terra, Luna”
- “Atualizar modelos GPT e Gemini”
- Landing PHP já existe; zip PeepConnect é só a skill, não o painel

## Fluxo

1. Manter o site público em Blade. Não migrar para Next/Clerk.
2. Criar `admin-spa/` (Vite + React + TS + Tailwind). `base: '/admin-spa/'`, `outDir: public/admin-spa`.
3. Auth: sessão PHP existente (`AdminGuard`). SPA lê `window.__SARSUR__` (csrf + user). Fetch com `X-CSRF-TOKEN` e `credentials: 'same-origin'`.
4. API `/api/admin/*` nos models Eloquent. Settings de IA/SMTP só em chaves `crm.*` (genéricas bloqueiam `api_key`/`password`).
5. CRM: Kanban por temperatura com **Entrada** (`temperature` null) à esquerda. Lista kanban = não-abandonados, **sem** `complete=1`.
6. IA: cadeia OpenRouter → OpenAI → Gemini. Catálogo OpenRouter ao vivo; default `openrouter/free`. GPT-5.6 via Chat Completions com `max_completion_tokens` + `reasoning_effort: none`.
7. Memória: `.agent/LEARNINGS.md` + loop `aprendizados-implementacao`. Editar LEARNINGS **não** remarca `.session-dirty`.
8. Rebuild: `npm --prefix admin-spa run build` depois de mudar a SPA (o PHP serve o bundle em `public/admin-spa`).

## Regras de ouro

- Idioma **pt-BR** em UI e memória.
- Secrets só em `.env` / settings `crm.ai.*` / `crm.mail.*`. Nunca `VITE_` com chave.
- Formulários públicos: POST nativo, `required` no servidor, flash que sobrevive redirect.
- Não esconder conteúdo crítico com `x-cloak`.
- Não commitar `.env`, `public/admin-spa/` se o gitignore já exclui o build.

## Saída esperada

1. O que foi encaixado (SPA, API, Kanban, catálogos)
2. Como autenticar e onde rebuildar
3. Armadilhas tocadas (sem secrets)
4. Como verificar (URLs concretas)

## Instalação multi-harness

```bash
bash scripts/install-harnesses.sh --target /caminho/do/projeto --scope project
# ou --scope global
```
