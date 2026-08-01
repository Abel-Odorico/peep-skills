# Prompts de delegação por zona

Copiar, trocar os placeholders (`<...>`), disparar via Agent tool (`subagent_type: general-purpose` ou equivalente), um por zona, em paralelo. Todos read-only — as regras invioláveis são a parte que não muda nunca.

## Bloco comum (entra nos 3 prompts)

```
Você é auditor de arquitetura, SOMENTE LEITURA, do projeto <stack> em `<raiz-do-projeto>` (<descrição curta — ex.: SaaS multi-tenant, PRODUÇÃO VIVA servida direto do diretório>).

## REGRAS INVIOLÁVEIS
- **NUNCA** use Edit/Write. NUNCA crie, altere ou apague arquivo dentro de `<raiz-do-projeto>`.
- **NUNCA** rode `rm`, `mv`, `cp` sobre o projeto, `git checkout/reset/clean/stash`, nem script de deploy.
- **NUNCA** rode SQL de escrita (UPDATE/DELETE/INSERT/DROP/ALTER/TRUNCATE). Só `SELECT` se precisar consultar o banco — nunca imprima senha/token no relatório (mascare).
- **NUNCA** dispare mensagem real (WhatsApp/Telegram/e-mail), nem chame cron/webhook/endpoint por HTTP.
- Arquivo temporário só em `<scratchpad>`.
- Você só ENTREGA RELATÓRIO. Não corrija nada.
```

## Zona A — Páginas de UI

```
## TAREFA — Zona A: navegação de páginas de UI
Objetivo do dono: o sistema deve ser uma **teia**, não uma árvore com folhas mortas. Toda página precisa ter caminho de ENTRADA (alguém leva até ela) e caminho de SAÍDA (ela leva a outro lugar relevante). O que não estiver conectado deve ser listado como candidato a eliminação ou a integração.

Analise SÓ as **páginas de interface** (renderizam tela para usuário logado ou público) — ignore endpoint/cron/webhook/script de migração (outro agente cuida disso).

Dados já extraídos para você (leia antes de começar, economiza trabalho): `<scratchpad>/graf/inbound.txt`, `href_targets.txt`, `location_targets.txt`, `fetch_targets.txt`, `include_targets.txt`, `paginas_raiz.txt`.

Para cada página de UI, determine:
1. **Entrada**: está no menu/navegação principal? Está em algum header/layout compartilhado? É alvo de link/redirect de outra página? Ou não tem NENHUMA entrada?
2. **Saída**: a página leva a algum lugar (link cruzado, botão pra outra tela)? Ou é beco sem saída (só dá pra voltar pelo menu)?
3. **Nível de acesso**: quem pode ver essa página (admin, usuário comum, público, token). Usar os gates/guards reais do projeto.
4. **Duplicação**: duas páginas que fazem quase a mesma coisa (candidato a fundir).

Classifique cada página em: `CONECTADA` / `ÓRFÃ` (sem entrada) / `BECO-SEM-SAÍDA` (sem saída útil) / `ILHA` (nem entrada nem saída) / `DUPLICADA` / `MORTA` (resto de desenvolvimento: debug, teste, versão antiga).

ATENÇÃO a falso-positivo — antes de chamar de órfã, cheque também:
- referência montada dinamicamente (variável, concatenação, array de menu)
- referência em `.js`, manifest, template de e-mail/mensagem gravado no banco
- página alcançada só por token público (checkout, portal, pagamento) — essas NÃO são órfãs, são entrypoint externo
Diga explicitamente o nível de confiança de cada achado.

## ENTREGA (sem enrolação)
Tabela: `Página | Classe | Entrada (de onde) | Saída (para onde) | Acesso | Confiança | Recomendação (INTEGRAR onde / REMOVER / FUNDIR com X / MANTER)`.
Depois, seção "Buracos na teia": pares de páginas que DEVERIAM se linkar e não se linkam, com o link exato sugerido.
Seja específico com caminho de arquivo e número de linha.
```

## Zona B — Endpoints, crons, webhooks

```
## TAREFA — Zona B: endpoints, crons e webhooks
Objetivo do dono: o sistema tem que ser uma **teia conectada**. Endpoint que ninguém chama é código morto e superfície de ataque. Cron que não roda é feature fantasma.

Analise: rotas de API, handlers ajax/fetch, webhooks, scripts de cron/agendamento — tudo que é endpoint e não renderiza tela completa.

Para cada um determine:
1. **Quem chama** — fetch/XHR, `<form action>`, cron do sistema (`crontab -l`, só leitura), chamada externa de serviço terceiro (gateway, mensageria), ou NINGUÉM.
2. **Se ninguém chama**: é morto de verdade, ou é entrypoint externo legítimo (webhook de gateway, health check, callback)? Justifique com evidência (ex.: URL gravada em config/banco via SELECT).
3. **Segurança do que está solto** — pra cada endpoint sem chamador, verifique se está exposto por HTTP (regra de bloqueio no proxy/roteador) e se tem guard (auth, CSRF, token, `hash_equals`). Endpoint órfão + acessível + sem auth = achado CRÍTICO, reporte primeiro.
4. **Duplicação**: dois endpoints que fazem a mesma coisa — aponte onde uma "regra única" do projeto foi contrariada por reimplementação paralela.
5. **Cron**: compare `crontab -l` com os scripts de cron existentes. Liste (a) cron no crontab cujo arquivo sumiu, (b) script de cron que não está em nenhum crontab, (c) cron que chama por HTTPS um script que é CLI-only.

Dados prontos em `<scratchpad>/graf/`.

## ENTREGA (sem enrolação)
1. Seção "CRÍTICO — solto e exposto" (se houver): endpoint, por que é alcançável, o que faz, risco concreto.
2. Tabela: `Endpoint | Quem chama | Classe (VIVO / ÓRFÃO / ENTRYPOINT-EXTERNO / DUPLICADO / MORTO) | Guard de auth | Bloqueado no proxy? | Confiança | Recomendação (RECONECTAR em X / REMOVER / BLOQUEAR / MANTER)`.
3. Seção "Crons": divergências entre crontab e arquivos.
Caminho de arquivo + linha em todo achado.
```

## Zona C — Includes/libs/scripts

```
## TAREFA — Zona C: biblioteca interna e scripts
Analise os includes/libs internos e os scripts utilitários/de migração.

### includes/libs
Para cada arquivo: quem faz include/require/import dele? Quantas funções ele define e quantas dessas funções são efetivamente chamadas em algum lugar do projeto?
Classifique: `VIVO` / `ÓRFÃO` (ninguém inclui) / `PARCIALMENTE MORTO` (incluído, mas com funções nunca chamadas — liste quais) / `DUPLICADO` (mesma responsabilidade que outro include).
Atenção a convenção de "regra única" do projeto (helpers centrais de busca, autenticação, formatação) — aponte lugares que reimplementam essa regra em vez de chamar o helper.

### scripts
Separe em: (a) migração já aplicada (confirme por schema/banco, sem alterar nada), (b) migração pendente, (c) utilitário recorrente (roda em cron ou sob demanda), (d) uso único já cumprido (backfill, seed, fix pontual), (e) duplicado/superado.
Cheque se cada script tem guard de execução (CLI-only) — script de migração alcançável por HTTP já é vulnerabilidade conhecida nesse tipo de projeto.

## ENTREGA (sem enrolação)
1. Tabela includes: `Arquivo | Classe | Quem inclui | Funções mortas | Recomendação`.
2. Tabela scripts: `Arquivo | Classe | Migração aplicada? | Guard? | Recomendação (MANTER / ARQUIVAR / REMOVER)`.
3. Seção "Regra única contrariada": onde alguém reimplementou helper que já existe, com arquivo:linha dos dois lados.
Caminho + linha em todo achado.
```
