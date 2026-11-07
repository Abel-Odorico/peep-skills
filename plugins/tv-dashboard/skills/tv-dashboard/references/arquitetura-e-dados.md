# Arquitetura e dados

## Arquivos (nomes sugeridos; adapte à stack)

| Peça | Papel |
|---|---|
| `painel_tv.(php|py|ts)` | página + `?ajax=` (dados, pareamento, gestão de TVs) |
| `painel_tv_dados.*` | `montar_dados(tenant, dono, nivel)` — só leitura, sem nome de pessoa |
| `painel_tv_acesso.*` | token de TV, pareamento, revogação, checagem de schema |
| rota da API existente | `GET /api/v1/painel/tv` chamando a MESMA `montar_dados` |
| página de integrações | documentação da rota para o cliente |
| migração | só se faltar coluna/enum; rodar com autorização explícita |

Uma função de dados só. Tela e API nunca calculam número cada uma do seu jeito.

## Contrato do JSON (exemplo que funcionou)

```json
{
  "ok": true, "gerado_em": 1767225600,
  "hoje":   {"v": 420, "n": 9, "cl": 9, "ticket": 46.67, "ontem": 380, "media_14": 395.5,
             "dias14": [{"d": "2026-01-01", "r": "01/01", "dow": "qui", "v": 350, "n": 7, "cl": 7}]},
  "mes":    {"nome": "janeiro", "v": 5200, "n": 110, "cl": 104, "ticket": 47.27, "var": 6.5,
             "a_vencer": 4100, "fechamento": 9300, "dia": 14,
             "dias": [{"d": 1, "v": 350, "acc": 350, "cl": 7}], "dias_ant": [{"d": 1, "acc": 300}]},
  "mensal": [{"m": "2025-12", "r": "dez/25", "v": 8900, "n": 190, "cl": 180, "novos": 22, "parcial": false}],
  "carteira": {"ativos": 210, "inadimplentes": 18, "inativos": 40, "total": 268, "mrr": 9600,
               "ticket_mrr": 45.71, "vence_hoje": 6, "rec_hoje": 270, "vence_7d": 41, "rec_7d": 1850},
  "previsao": {"tendencia": 2.0, "prox3": 29380, "mrr": 9600,
               "meses": [{"r": "jan/26", "tipo": "atual", "v": 9300, "realizado": 5200, "a_vencer": 4100},
                         {"r": "fev/26", "tipo": "estimado", "v": 9792}]},
  "agenda": [{"d": "2026-01-14", "r": "14/01", "dow": "qua", "n": 6, "v": 270}],
  "plataforma": {"clientes": 520, "ativos": 410, "revendas": 7, "clientes_revendas": 250}
}
```

`plataforma` = `null` para quem não é admin. Campos curtos (`v`, `n`, `cl`) porque a TV busca
a cada minuto; documente o significado na página de integrações.

## Consultas

- Toda consulta com `tenant_id = ?` **e** filtro do dono (`c.usuario_id = ?`) — pagamentos via
  `JOIN clientes`. Nada de "admin vê tudo" por padrão no painel de TV.
- Datas por faixa (`BETWEEN 'Y-m-d 00:00:00' AND 'Y-m-d 23:59:59'`) em vez de `DATE(col) = ?`.
- Contagem distinta (`COUNT(DISTINCT cliente_id)`) do mês numa consulta própria — não some
  distintos diários.
- Acumulado do mês atual × mês anterior inteiro (corrida); variação contra o **mesmo período**
  do mês anterior, não contra o mês fechado.
- Cache curto (60 s) por `tenant + dono + dia`; o pedaço "ao vivo" (pendências) pode ir sem cache.
- Status do cliente derivado do vencimento (ativo / vencido ≤ 90 d / vencido > 90 d) se o
  produto já usar essa regra — reaproveite o helper que já existe.

## Série mensal e projeção

```text
máximo = maior receita mensal da janela de 12 meses
começar no primeiro mês com receita ≥ 10% do máximo (mínimo 3 barras)
mês corrente: parcial = true (não calcula variação contra mês fechado)

tendência = média geométrica( v[i] / v[i-1] ) dos 3 últimos meses fechados − 1, limitada a ±10%
estimado(k) = receita_recorrente_ativos × (1 + tendência)^k
mês atual   = recebido até hoje + a vencer até o fim do mês
```

Mostre a fórmula em texto na própria tela de projeção.
