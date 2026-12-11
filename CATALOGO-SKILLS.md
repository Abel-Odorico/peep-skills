# Catálogo de skills do peep-skills (repositório PÚBLICO)

Gerado em 09/12/2026. Este repositório guarda só competências genéricas, exemplos fictícios e materiais sanitizados. Skills com contexto particular (processos internos, integrações, atendimento, materiais de marca, regras pessoais) ficam num repositório privado e não são listadas aqui por nome, para não expor esse contexto. O catálogo completo está no repositório privado, para quem tem acesso.

## Regras deste repositório

- Nenhuma credencial, mesmo de exemplo com formato real. Credenciais ficam em cofre ou em GitHub Secrets.
- Sem nomes de clientes, e-mails, telefones, IDs internos, URLs privadas ou conversas.
- Antes de qualquer PR, rodar o gitleaks e a varredura de formatos de chave.

## Sobre a Abel Design Language (ADL)

A fonte canônica é o manual oficial: https://abel-adl-manual.abel-odorico.chatgpt.site, versão v8.9 (Edição 01, revisão 17.11.2026, conferida em 09/12/2026). O plugin abel-design-language está na versão 2.0.0: ele não traz cópia da ADL, só aponta para o manual e pede que cada projeto registre a versão usada. As três skills antigas do plugin 1.0.0 (abel-ai-execution, abel-brand-core e abel-design-system), uma cópia independente e NÃO oficial com outra paleta, tipografia e regras, saíram do plugin por decisão do Abel (10/12/2026) e ficam só como histórico identificado no repositório privado peep-skills-private (historico/abel-design-language-plugin-1.0.0/). A conferência contra o manual está em docs/ADL-REFERENCIA.md. Em qualquer projeto, referencie o manual e registre a versão usada.

## Plugins públicos

| Plugin | Versão | Finalidade | Skills | Dependências (pastas além do SKILL.md) | Autoria / origem |
|---|---|---|---|---|---|
| abel-design-language | 2.0.0 | Referência à ADL oficial (manual v8.9, revisão 17.11.2026); não traz cópia. O plugin 1.0.0, cópia independente não oficial, está no repositório privado peep-skills-private (historico/abel-design-language-plugin-1.0.0/) | abel-design-language | só SKILL.md | Abel Odorico |
| agent-secret-access | 1.0.0 | Give an AI agent real access to a password vault without ever handing it a secret: scoped API tokens instead of forged sessions, metadata reads, create-with-pending-value, one-time delivery links, per-origin audit (human vs agent vs cli), and the failure modes that leak anyway. | agent-secret-access | só SKILL.md | Abel Odorico |
| ai-image-generation | 1.0.0 | Generate and edit AI images with inference.sh models through the belt CLI. | ai-image-generation | só SKILL.md | skills-shell |
| analytics-craft | 1.0.0 | Design and implement gerencial analytics panels - retention, cohort heatmap, health banners, WoW metrics. Turns raw data into executive insight. Anti-chart-soup. Use when building admin analytics or any metrics dashboard. | analytics-craft | só SKILL.md | Abel Odorico |
| archify | 2.11.0 | Generate professional architecture, workflow, sequence, data-flow, and lifecycle diagrams as self-contained HTML files with SVG, dark/light theme toggle, and PNG/JPEG/WebP/SVG export. Accepts plain-language descriptions or pasted Mermaid code. Typed JSON IR + schema validation + layout checks, zero runtime dependencies (Node >=18). | archify | scripts, assets | tt-a1i |
| caveman | 1.0.0 | Ultra-compressed communication mode. Cuts ~75% of tokens while keeping full technical accuracy by speaking like a caveman. | caveman-commit, caveman-help, caveman-review, caveman, compress | scripts, hooks | Julius Brussee |
| fable | 1.4.0 | The Fable Workflow: Claude Fable 5's working method as four skills. Think (fable-method: classify, define done, gather evidence, act surgically, verify by observation, report outcome-first), act (fable-loop), prove (fable-judge: adversarial verification of finished work - weakened tests, false completion, scope creep, unauthorized actions), grow (fable-domain). Ships its own eval scenarios. | fable-domain, fable-judge, fable-loop, fable-method | eval, references | Sahir619 (upstream 88b5cf36b10ee3679e08ee0f0181b9774d481508) |
| fastapi-auth | 1.0.0 | Complete auth system for FastAPI: JWT + bcrypt login/register, forgot/reset-password email flow (antisnoop 202, 60min token, RFC headers), rate limiting, Alembic migrations alongside legacy DDL, and the gotchas that cause prod incidents. | fastapi-auth | só SKILL.md | Abel Odorico |
| find-skills | 1.0.0 | Discover and install agent skills from the open skills ecosystem. | find-skills | só SKILL.md | Vercel Labs |
| forge-agent-loop | 1.0.0 | Projeta loops de agentes verificáveis, retomáveis e portáteis entre Codex, Claude Code e OpenCode. | forge-agent-loop | scripts, references | Abel Odorico |
| frontend-craft | 1.0.0 | Build memorable, production-grade frontend interfaces. Anti-AI-slop. Bold aesthetics + rigorous craft systems. | frontend-craft | references | Abel Odorico |
| gestao-enxuta | 1.0.0 | Cadência de gestão enxuta: pulse diário, planejamento semanal e revisão de sexta. | ritmo-de-gest-o-enxuto | só SKILL.md | Abel Odorico |
| graphify | 0.9.20 | Turn code, schemas, infrastructure and documents into a persistent, queryable knowledge graph. | graphify | references | Graphify Labs |
| impeccable | 3.9.1 | Design fluency for frontend implementation, critique, polish, accessibility and anti-pattern detection. | impeccable | scripts | Paul Bakaus |
| mjolnir | 1.0.0 | Context Operating System for coding agents: loads the right context, not the maximum. Progressive expansion (structure → signatures → single method → file), investigate-don't-search, output compression and secret guard. Ships a zero-dependency Python toolkit. ~68% fewer tokens on broad comprehension tasks. | mjolnir | scripts, references | Antonio Costa Lopes |
| multi-provider-ai | 1.0.0 | Route AI requests across OpenRouter and Google Gemini with automatic fallback. Config stored in DB (no redeploy on key change), per-provider model selection, structured JSON output with repair, token budget per provider. Works with FastAPI, Express, or any Python/Node backend. | multi-provider-ai | só SKILL.md | Abel Odorico |
| notebooklm | 0.8.0-rc.1 | Automate Google NotebookLM research, grounded chat, source management and artifact generation through its CLI. | notebooklm | references | Teng Lin |
| obsidian | 1.0.1 | Create and edit Obsidian Markdown, Bases, JSON Canvas files and clean web content for vaults. | defuddle, json-canvas, obsidian-bases, obsidian-cli, obsidian-markdown | references | Steph Ango |
| passkey-auth | 1.0.0 | Add passkey login (WebAuthn - Face ID, Touch ID, Windows Hello) with zero new dependencies: getPublicKey() gives you SPKI so you never parse CBOR. The 7 server-side checks, discoverable credentials, the sign-count clone check with synced-passkey caveat, and a synthetic test suite that proves the flow without a phone. | passkey-auth | só SKILL.md | Abel Odorico |
| peep-agents | 1.0.0 | Subagentes operacionais da VPS Peep: gestor (validador cético de trabalho concluído, roda o protocolo fable-judge) e deploy (executor de publicação com gate de autorização - só age com citação literal do usuário). | - | só SKILL.md | Abel Odorico |
| peep-email | 1.0.0 | Organize caixas de e-mail, configure filtros do Gmail e mantenha a triagem por projeto. | configurar-filtros-gmail, manter-triagem-email, organizar-caixa-de-email | references | Abel Odorico |
| peep-payments | 1.0.0 | Configure e concilie Pix da Appmax e da Efí, da homologação à baixa no checkout. | integrar-appmax, integrar-efi | references | Abel Odorico |
| ponytail | 4.8.4 | Lazy senior developer mode: YAGNI, standard library first, minimal correct code and over-engineering reviews. | ponytail-audit, ponytail-debt, ponytail-gain, ponytail-help, ponytail-review, ponytail | só SKILL.md | Dietrich Gebert |
| projetos-e-entregas | 1.0.0 | Métodos para mapear processos, revisar interfaces e documentos e preparar entregas visuais reutilizáveis. | `mapear-processos`, `revisar-interface-acessivel`, `contar-historias-com-dados`, `revisar-docx-com-rastreabilidade`, `manter-kit-de-skills`, `organizar-agenda-visual`, `produzir-video-de-treinamento` | só SKILL.md | Abel Odorico |
| pwa-craft | 1.0.0 | Ship a production PWA: service worker with cache versioning, network-first API + cache-first assets, offline fallback page, iOS safe-area support, install prompt (beforeinstallprompt + iOS detection), and the gotchas that break PWAs silently. | pwa-craft | só SKILL.md | Abel Odorico |
| sandeco-loop | 2.0.0 | Forja loops de agente verificáveis, retomáveis e portáteis entre Codex, Claude Code e OpenCode - com check externo, estado em disco, guardrails e parada nomeada. Inspirado na Sandeco Loop original, evoluído para o ecossistema Peep. | sandeco-loop | scripts, references | Abel Odorico |
| scroll-world | 0.3.0 | Build an immersive scroll-scrubbed 'fly through the world' landing page for any industry or brand using Higgsfield. As the visitor scrolls, a pre-rendered camera flies from outside each scene into its interior, then flows on to the next scene with no cuts - one continuous connected flight. | scroll-world | references | cyw |
| security-hardening-loop | 1.0.0 | Loop autônomo de hardening: escaneia vulnerabilidades (metodologia security-review) e as corrige uma a uma com check operacional pós-fix, rollback automático via git, estado retomável e paradas nomeadas. Complemento do security-review: um relata, o outro conserta. | security-hardening-loop | references | Abel Odorico |
| security-review | 1.0.0 | AI-powered codebase security scanner that reasons like a security researcher - traces data flows, audits dependencies, hunts secrets and proposes patches with severity ratings. From github/awesome-copilot. | security-review | references | GitHub |
| seo-mestre | 2.0.0 | Auditoria e arquitetura SEO multiagente: SEO técnico, PageSpeed/Core Web Vitals, acessibilidade, AEO, GEO/AIO, crawlers de LLM, schema, SEO local, WordPress e conversão. Nota 0-100, plano 24h/7d/30d/90d. Framework original de Dante Testa. | seo-mestre | references | Dante Testa |
| shadcn | 1.0.0 | Manage shadcn/ui components and projects: adding, searching, debugging, styling, and composing UI. | shadcn | assets | shadcn |
| skill-creator | 1.0.0 | Create, modify, evaluate, benchmark, and improve agent skills. | skill-creator | scripts, assets, references | Anthropic |
| teia | 1.0.0 | Auditoria de conectividade de um projeto web (PHP, Node, o que for): mapeia todo caminho como grafo, classifica cada página/endpoint/include em conectado, órfão, beco-sem-saída, ilha ou morto, e entrega plano de reconexão ou remoção segura. | teia | references | Abel Odorico |
| telegram-admin-bot | 1.0.0 | Wire up a Telegram bot for SaaS admin: daily reports, interactive webhook menu, new-user notifications, broadcast messages. Covers webhook security (secret token + allowlist), HTML parse_mode (never MarkdownV2), html.escape() for dynamic values, inline keyboard menus with editMessageText, and the common breakage points. | telegram-admin-bot | só SKILL.md | Abel Odorico |
| tv-dashboard | 1.0.0 | TV / presentation dashboards for SaaS: a full-screen panel that runs by itself on a TV, animated D3 indicators in rotation, a stock-ticker strip, per-account data isolation, device tokens with minimal scope, Netflix-style pairing by code + QR, a #fragment direct link, a JSON API from the same data function, and Android TV WebView embedding. | tv-dashboard | references | Abel Odorico |
| using-superpowers | 1.0.0 | Require skill discovery and invocation before agent responses and actions. | using-superpowers | references | Jesse Vincent |
| vercel-react-best-practices | 1.0.0 | React and Next.js performance optimization guidelines from Vercel Engineering. | vercel-react-best-practices | só SKILL.md | Vercel |
| watch | 0.2.0 | Watch video URLs or local files using captions, scene-aware frames and optional Whisper transcription. | watch | scripts | Bradley Bonanno |
| web-push | 1.0.0 | Implement Web Push notifications (VAPID) for PWAs - backend subscription management, per-type routing, service worker integration, tag collision fix. Works with FastAPI, Express, Django. Use when adding push notifications to any web app. | web-push | só SKILL.md | Abel Odorico |
| whatsapp-anti-ban | 1.0.0 | Anti-ban pacing engine for WhatsApp automation (Evolution API, WAHA, any HTTP gateway): quiet hours, throttle+jitter, warm-up caps by number age, daily send cap, STOP-keyword opt-out. Redis/DB-backed shared state, fail-closed by design. | whatsapp-anti-ban | só SKILL.md | Abel Odorico |

Dependências detalhadas (bibliotecas, conectores) estão no README de cada plugin ou skill. Dados de origem vêm dos manifestos plugin.json e, quando existe, do arquivo UPSTREAM-REV.

## Instalação

### Claude Code
```bash
claude plugin marketplace add Abel-Odorico/peep-skills
claude plugin install <plugin>@peep-skills
```
No Claude.ai (web e desktop): compacte a pasta da skill (com o SKILL.md na raiz) e envie em Configurações, Skills.

### Codex
O catálogo `.agents/plugins/marketplace.json` lista os plugins. Instalação local:
```bash
python3 scripts/install-local-skills.py --plugin <plugin>
```
Ou copie a pasta da skill para `~/.codex/skills/<skill>/`.

### ChatGPT
Crie um Projeto, cole o SKILL.md nas instruções do projeto e anexe os arquivos de references/ e assets/ que a tarefa usar. Para um GPT personalizado, use o SKILL.md como instruções e os anexos como conhecimento.

### Antigravity e outros agentes
Aponte o agente para o SKILL.md (no AGENTS.md ou nas regras do workspace) e mantenha a pasta da skill inteira, porque o SKILL.md usa caminhos relativos. Se o ambiente suporta skills por pasta, copie a pasta para o diretório de skills do ambiente.

## Skills privadas

Há skills mantidas fora deste repositório por conterem contexto particular. Quem precisa delas deve pedir acesso ao dono do repositório privado.
