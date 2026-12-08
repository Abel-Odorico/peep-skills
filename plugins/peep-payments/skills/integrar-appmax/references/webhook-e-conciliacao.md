# Appmax: webhook e conciliação

- [Credenciais de loja própria](https://docs.appmax.com.br/guides/meus-tokens)
- [Eventos e contratos de webhooks](https://docs.appmax.com.br/guides/webhooks)
- [Tarifas publicadas](https://appmax.com.br/taxas/)

## Preparar e validar

- Confirme se a integração é para uma loja própria ou instalação por terceiros. Para loja própria, consulte a documentação atual de credenciais, OAuth e webhook do painel do lojista. Não gere novas chaves nem altere as permissões de uma instalação usada por outra aplicação sem verificar o impacto.
- Use HTTPS e valide a assinatura da Appmax quando configurada, conforme a documentação aplicável à origem do evento. Confira autenticação, evento esperado e vínculo entre pedido, loja e pagamento local. Antes da baixa, consulte a API autenticada e confirme status, valor e moeda.
- Assuma que o mesmo Pix pode gerar mais de um evento. Faça a aprovação e os efeitos financeiros de modo idempotente por pagamento. Receber o evento, renovar o plano e lançar receita são resultados separados.
- Registre metadados operacionais suficientes para cruzar os sistemas, como ambiente, tipo de evento, código HTTP e resultado interno. Não registre dados pessoais do pagador, segredos, URLs autenticadas nem o payload bruto fora do ambiente autorizado.

## Incidente reproduzido

Um Pix real foi aprovado na Appmax. O painel mostrou HTTP 200 para os eventos de pedido pago, Pix pago e pedido aprovado. O GestorPeep continuou pendente porque o corpo da resposta declarava “Payload inválido (sem order_id)”. No evento Pix pago observado, o ID estava em `data.id`. HTTP 200 confirmou entrega, não processamento.

Exemplo sintético mínimo para um teste do adaptador:

```json
{"event":"OrderPaidByPix","data":{"id":123456}}
```

Confirme o contrato e a origem do evento antes de adotar campos alternativos. Restrinja a leitura de `data.id` a eventos de pedido reconhecidos e não interprete esse campo como ID de pedido em eventos de cliente ou de outros recursos.

A correção proposta é aceitar os formatos documentados, correlacionar o pedido e revalidar pela API. Teste evento duplicado, pedido desconhecido, divergência de valor e tentativas concorrentes antes de reenviar o evento já pago. A correção da baixa Appmax não foi validada no caso documentado.
