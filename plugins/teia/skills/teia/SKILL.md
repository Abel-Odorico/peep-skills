---
name: teia
description: Auditoria de conectividade de um projeto web — mapeia todo caminho (página, endpoint, include/lib) como grafo, classifica cada nó em conectado, órfão, beco-sem-saída, ilha, duplicado ou morto, e entrega plano de reconexão/remoção segura para produção viva. Use quando o usuário pedir para mapear a navegação de um site, achar páginas órfãs/ilhas/mortas, auditar conectividade, "fazer o sistema virar uma teia", encontrar código morto por falta de chamador, ou invocar /teia.
---

# Teia — Auditoria de Conectividade

Todo caminho do sistema (página, endpoint, cron, include) precisa de **entrada** (algo leva até ele) e **saída** (ele leva a algo útil). O que não tiver os dois é candidato a **reconectar** ou **eliminar** — nunca fica solto.

Nasceu da auditoria do `gestorpeep.com` (2026-07-31, dev-plan `gestorpeep-com-teia`): 278 arquivos PHP, 26 pra remover, 6 ilhas com função viva reconectadas, 22 buracos de navegação mapeados com o link exato.

> **Read-only absoluto na fase de auditoria.** O trabalho descrito aqui só LÊ. Nunca cria, edita ou apaga arquivo do projeto auditado, nunca roda SQL de escrita, nunca dispara mensagem real, nunca chama endpoint por HTTP/cron. Achados viram relatório; quem decide e corrige é a sessão orquestradora, num passo separado e explícito.

## Quando usar

- Sistema cresceu com features soltas, suspeita de tela/endpoint que ninguém alcança mais.
- Antes de uma limpeza de código morto — pra não apagar algo vivo por engano.
- Dono quer "sistema todo integrado, nada solto, tudo em teia".

Não usar pra auditoria de segurança/qualidade genérica — isso é a skill `auditoria`. Teia é especificamente sobre **grafo de alcançabilidade**.

## Pipeline

```
1. Diagnóstico rápido → 2. Extração do grafo → 3. Delegação em zonas → 4. Consolidação em ondas → 5. Execução (fora desta skill)
```

### 1. Diagnóstico rápido

Antes de tudo, medir o tamanho do projeto e decidir se cabe 1 análise direta ou se precisa delegar:
```bash
find <raiz> -name "*.php" -o -name "*.js" -o -name "*.ts" 2>/dev/null | grep -v node_modules | wc -l
```
Abaixo de ~40 arquivos: analisar direto, sem subagente. Acima disso (caso do gestorpeep.com, 278 arquivos): dividir em zonas e delegar (passo 3).

Detectar stack de roteamento antes de escolher o regex de extração: arquivo-por-URL (PHP clássico — cada `.php` na raiz é uma rota), roteador central (Express/FastAPI/Rails — rotas declaradas num arquivo), ou file-based router de framework (Next.js `app/`/`pages/`, SvelteKit `routes/`). O método é o mesmo; a extração de "quem entra"/"quem sai" muda.

### 2. Extração do grafo

Objetivo: virar código-fonte em arestas de grafo ANTES de qualquer subagente ler arquivo por arquivo — é o que faz a auditoria não estourar contexto. Script completo (bash + Python, adaptável a outra stack) em `references/extracao-grafo.md`.

Saída esperada em `<scratchpad>/graf/`:
- `paginas_raiz.txt`, `includes.txt`, `api_scripts.txt` — inventário por camada
- `href_targets.txt`, `location_targets.txt`, `fetch_targets.txt` — links de saída (HTML/JS)
- `include_targets.txt` — grafo de include/require (ou `import` em Node)
- `inbound.txt` — para cada página raiz, contagem de referências de ENTRADA e de onde vêm (o dado mais caro de calcular, gerar uma vez e reusar em todas as zonas)

Rodar `crontab -l` (só leitura) se o projeto tiver cron — cron chama endpoint sem deixar rastro de `href`/`fetch` no código.

### 3. Delegação em zonas (projeto grande)

Dividir por **camada**, não por diretório arbitrário — cada zona tem um jeito diferente de provar "vivo":

| Zona | O quê | Como prova que está vivo |
|---|---|---|
| **A — Páginas de UI** | Tela renderizada pra usuário logado ou público | Menu, header, link cruzado de outra página, token público (checkout/portal) |
| **B — Endpoints/crons/webhooks** | `ajax_*`, `api/*`, `webhook_*`, `cron_*`, rota de API | `fetch()`/XHR, `<form action>`, `crontab -l`, callback externo documentado (URL gravada no banco) |
| **C — Includes/libs/scripts** | Biblioteca interna, script de migração/utilitário | `include`/`require`/`import` de algum lugar, função efetivamente chamada (não só definida) |

Cada zona vira uma chamada de subagente read-only (Task/Agent tool), template completo em `references/prompt-zonas.md`. Os 3 prompts usados no gestorpeep.com estão lá prontos pra copiar e adaptar (troca só o caminho do projeto, a stack e o glob de arquivo por zona) — eles já embutem as regras invioláveis, a checagem de falso-positivo e o formato de entrega abaixo.

### 4. Classes de achado (mesmo vocabulário nas 3 zonas)

| Classe | Significado |
|---|---|
| `CONECTADA` / `VIVO` | Tem entrada e saída (ou é entrypoint externo legítimo) |
| `ÓRFÃ` / `ÓRFÃO` | Sem entrada — ninguém leva até ali |
| `BECO-SEM-SAÍDA` | Tem entrada, mas não leva a lugar nenhum além de voltar |
| `ILHA` | Nem entrada nem saída — o caso mais grave, geralmente feature viva escondida |
| `DUPLICADA` / `DUPLICADO` | Outro nó já faz a mesma coisa (candidato a fundir) |
| `PARCIALMENTE MORTO` | Include vivo, mas com funções internas nunca chamadas |
| `MORTA` / `MORTO` | Resto de desenvolvimento (debug, seed, migração já aplicada, teste) |
| `ENTRYPOINT-EXTERNO` | Sem chamador interno, mas é webhook/callback/health-check legítimo — NÃO é órfão |

**Checagem de falso-positivo obrigatória antes de rotular ÓRFÃ/MORTA** — o erro mais caro desse método é apagar algo vivo:
- referência montada dinamicamente (variável, concatenação, array de menu/rota)
- referência em `.js`, manifest, template de e-mail/WhatsApp gravado no banco
- alcançado só por token público (checkout, portal, pagamento) — é entrypoint, não órfão
- endpoint chamado só por serviço externo (gateway de pagamento, cron de terceiro) — confirmar por URL gravada em config/banco, não só por grep no próprio repo
- cron chamado pelo agendador do servidor — confirmar periodicidade, usuário e ao menos uma execução observada, mesmo que o endpoint web esteja bloqueado
- webhook de pagamento que retorna HTTP 200 — confirmar também o resultado da aplicação e a baixa local; entrega HTTP não prova conciliação

Cada achado sai com **nível de confiança** explícito. Sem confiança alta, não recomenda remoção.

### 5. Consolidação em ondas

Depois das zonas voltarem, consolidar num plano por **ondas de risco crescente** (não por zona) — mesma estrutura que funcionou no gestorpeep.com:

| Onda | Conteúdo | Regra |
|---|---|---|
| **0 — Trava** | Commit/stash do que já está solto, teste baseline verde, backup de banco e vhost | Obrigatória antes de qualquer remoção. Working tree sujo = apagar sem rastro |
| **1 — Segurança** | Achados CRÍTICOS que apareceram no caminho (endpoint sem auth, wipe sem tenant_id, oráculo de erro) | Independe do resto, faz primeiro |
| **2 — Remoção do morto** | Só depois da Onda 3 confirmar que nada dependia | Um lote por vez, teste entre lotes |
| **3 — Reconexão** | Ilhas com função viva ganham link de volta; becos sem saída ganham link de saída | É a parte que "fecha a teia" — normalmente mais valiosa que remover |
| **4 — Regra única contrariada** | Onde duas implementações fazem a mesma coisa (achado colateral comum: helper reimplementado em vez de chamado) | Decisão de arquitetura, não urgente |

Persistir esse plano com a skill `dev-plan` se a execução for em mais de uma sessão — é o que sustentou a retomada da Onda 5 aqui.

## Execução

Fora do escopo desta skill (que é só diagnóstico). Depois do plano aprovado pelo dono: commits pequenos por onda, `nginx -t`/suite de teste do projeto entre lotes, nunca `rm`/deploy direto por um agente read-only. Se o projeto já tiver uma skill própria de contexto (ex.: `gestorpeep-com`), seguir as regras dela pra deploy/produção viva.
