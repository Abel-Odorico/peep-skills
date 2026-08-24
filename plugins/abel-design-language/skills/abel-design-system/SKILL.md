---
name: abel-design-system
description: Sistema visual do ADL — Abel Design Language, a marca pessoal do Abel — tokens (cor medida em WCAG, tipografia, radius, motion), composição de página (arquétipos que substituem card grid, recusas de default, coreografia) e verificação. Use ao gerar QUALQUER artifact/HTML/dashboard/relatório/apresentação pessoal do Abel. NÃO usar em projetos cliente com tema próprio já definido (Mira=mira-dark, gestorpeep.com, Sinal, PeepNews) — nesses, o tema do projeto manda. Companion de /abel-brand-core (voz/DNA) e /abel-ai-execution (checklist de entrega).
---

# Abel Design System — ADL

Camada visual do **Abel Design Language**. Deriva do manual canônico em `second_brain_abel/notas_abel/GPT/Manual ADL/` — este é a versão executável dele.

## Ordem de leitura — não pular

1. **[references/composicao.md](references/composicao.md)** — PRIMEIRO. Decide modo da superfície, mecanismo do conteúdo e estrutura da página. É onde a entrega deixa de ser genérica.
2. **[references/tokens.md](references/tokens.md)** — cor, tipografia, espaço, profundidade. Cola o `:root` e segue as regras ao lado.
3. **[references/verificacao.md](references/verificacao.md)** — DEPOIS de construir, antes de dizer pronto.

Ler tokens antes de composição é o erro que produz página bonita de cor e genérica de forma.

## O que o sistema entrega

| Camada | Regra de ouro |
|---|---|
| Estrutura | A forma da página é a forma do mecanismo do conteúdo. Card grid nunca é o esqueleto. |
| Cor | 60–30–10 com **um** acento dominante. Contraste calculado, não estimado. |
| Tipografia | Manrope 700/800 em título, Inter 400–600 em corpo. Corpo 65–75ch. |
| Geometria | Grid de 4px, radius 8–14px, assimetria controlada. |
| Profundidade | Uma estratégia só (borda **ou** sombra **ou** tom de superfície). |
| Tema | Dual-theme por padrão: light sofisticado + dark premium. Single-theme só como decisão declarada. |
| Movimento | Um momento coreografado por peça. Nunca spring/bounce. |
| Interação | Peça de leitura ganha toggle de tema, orientação de leitura e âncoras. Estático só pra PDF/slide. |
| Entrega | Self-contained: fonte embutida, zero requisição externa, abre por `file://`. CSS moderno é default. |
| Orçamento | CLS ≤0.02 · 0 requisição externa · 0 overflow horizontal · 0 contraste abaixo de 4.5 · JS ≤4KB. Medido, não estimado. |

## Rotas visuais

Uma rota por peça (detalhe em tokens §8 e §11):

- **Autoridade profissional** — Navy + Graphite + Ivory, Teal só em link. Bio, currículo, artigo executivo.
- **Premium discreto** — Graphite + Ivory + Gold ≤10%. Case, portfólio, proposta, capa.
- **Tecnologia humana** — Navy + Teal + Ivory + Terracota na ação. IA, CX, liderança.
- **Educativo acessível** — Ivory + Graphite + Olive + Teal. Guia, aula, explicador.
- **Arquivo** (`data-route="arquivo"`) — case-file escuro, ouro velho, mono+serifa, radius 2px. Só dossiê interno e relatório investigativo.

## Quando NÃO aplicar

Projeto cliente com identidade validada segue o tema DELE: Mira (`mira-dark`), gestorpeep.com, Sinal, PeepNews. Este sistema é pra output que representa o Abel diretamente — dossiê, relatório de status, apresentação interna, artifact pessoal, explicador autoral.

Co-branding com PeepConnect: uma marca lidera, a outra vira assinatura. Nunca Gold ADL e vermelho Peep como CTAs concorrentes.

## Sincronia

Este sistema é espelhado na skill `brand-aware-artifacts` do perfil jarvis do Hermes (`/root/.hermes/profiles/jarvis/skills/creative/brand-aware-artifacts/references/`). Mudou aqui, espelha lá — as duas precisam dizer a mesma coisa, senão o Hermes e o Claude Code entregam ADLs diferentes.
