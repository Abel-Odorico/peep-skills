---
name: mapear-processos
description: Descobre e documenta processos operacionais a partir de entrevistas, arquivos ou observação. Use para montar briefing, mapear fluxo atual e futuro, desenhar Mermaid ou BPMN, organizar responsabilidades e criar plano de implantação ou playbook.
---

# Mapear processos

1. Delimite gatilho, resultado e público. Registre dono, fontes, amostra e exceções conhecidas. Pergunte em rodadas de até três perguntas quando faltar uma decisão relevante. Marque cada ponto como observado, relatado ou a validar.
2. Modele o fluxo atual. Use um registro por atividade, com ID estável, ator, entrada, ação, saída, prazo, controle e fonte. Registre para cada decisão a condição de cada saída, inclusive exceção ou devolução. Separe trabalho paralelo de caminhos mutuamente exclusivos.
3. Compare prática, documentação e necessidade do usuário. Registre lacuna, impacto observado, evidência e hipótese de melhoria. Reuse os IDs das atividades que permanecerem no fluxo futuro e dê novos IDs às atividades novas.
4. Planeje as mudanças com ação, responsável, dependência, indicador e critério de aceite. Priorize automação quando a regra e o tratamento das exceções estiverem claros. Registre a condição de retorno ao procedimento manual quando necessário.
5. Derive diagrama, tabela e playbook do mesmo registro. Confirme que os IDs, conexões, condições e responsáveis coincidem nas saídas. Percorra o cenário frequente e ao menos a exceção material. Valide com o dono e marque divergências pendentes.

## Modelo mínimo

| ID | Ator | Entrada | Ação | Saída ou transição | Fonte |
|---|---|---|---|---|---|
| A1 | Recepção | Pedido | Conferir campos | Completo → A2. Incompleto → A3. | Demonstração |
| A2 | Operação | Pedido completo | Agendar retirada | Retirada agendada | Demonstração |
| A3 | Recepção | Pedido incompleto | Solicitar complemento | Resposta recebida → A1. Prazo vencido → encerramento. | Entrevista, a validar |

No diagrama, mantenha A1, A2 e A3 como IDs e use rótulos nas condições. Em BPMN, explicite os eventos de início e fim, o ponto de decisão e o vencimento do prazo. Se houver dados pessoais, use identificadores fictícios em exemplos de treinamento.
