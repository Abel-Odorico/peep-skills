# CRM Kanban

Dois tipos de lead no mesmo pipeline:

| Origem | `source` | Score / temperatura | O que mostrar no card |
|--------|----------|---------------------|------------------------|
| Formulário de contato | `contato` | costumam nascer `null` | e-mail, WhatsApp, mensagem |
| Diagnóstico | `diagnostico` | regras + IA | faturamento, indústria, score |

## Colunas (esquerda → direita)

`unclassified` (Entrada) → `ultra_hot` → `hot` → `warm` → `cold` → `discarded`

Entrada é `temperature IS NULL`. Se a coluna ficar por último, os cards somem da viewport.

## API

Kanban (`view=kanban`): `where('is_abandoned', false)`. **Não** exigir `is_complete=1` — isso esconde contato simples.

`POST /leads/{id}/move` com `temperature: null` / `''` / `'unclassified'` devolve à Entrada. `Request::input` precisa honrar JSON `null`.

Contato ao gravar: copiar telefone → `whatsapp` (dígitos), `completed_at`, tag `contato-site`, evento `inbound`.

## UI

- KPI “Na entrada”
- Atalhos de coluna que dão `scrollIntoView`
- Card: origem, status, e-mail, telefone formatado, recorte da mensagem, “A classificar” se não há score
- Drawer: `mailto:` / `tel:`, mensagem completa, labeled_answers do diagnóstico
