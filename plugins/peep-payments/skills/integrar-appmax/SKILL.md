---
name: integrar-appmax
description: Configure, homologue e diagnostique Appmax para Pix e checkout. Use ao integrar uma loja própria pela API, diferenciar a App Store de credenciais de lojista, configurar webhooks, corrigir divergências de status ou conciliar pagamentos no GestorPeep e sistemas semelhantes.
---

# Integrar Appmax

1. Identifique o cenário antes de criar credenciais. Loja própria usa **API → Credenciais** no painel do lojista. Aplicativo que será instalado por outros lojistas usa o fluxo de desenvolvimento, instalação e homologação da App Store. Não use o status de um aplicativo como diagnóstico de uma integração direta.
2. Confira loja, domínio, ambiente, credenciais e scopes antes de salvar. Não misture pares de credenciais. Use somente o destino aprovado e mantenha chaves, tokens e URLs autenticadas fora de chats, commits e relatórios.
3. Vincule cada pedido criado ao pagamento local e à loja correta. Habilite somente os eventos usados pelo receptor. Leia os contratos oficiais e [webhook e conciliação](references/webhook-e-conciliacao.md) para adaptar o payload observado e validar a baixa.
4. Homologue emissão, pagamento, entrega, processamento e conciliação como etapas separadas. Ao testar em produção, use cobrança avulsa de pequeno valor autorizada; o titular faz o pagamento. Confira o status no gateway, a resposta do webhook e o registro local, inclusive se houve renovação.
5. Quando o Pix já estiver pago no gateway e pendente no sistema, corrija a conciliação e reaproveite a transação paga. Não peça outro pagamento nem reenvie antes de confirmar idempotência.
6. Compare as taxas do contrato e o valor líquido do extrato quando decidir o meio recomendado. Tarifas de processamento, serviços fixos e saque são itens distintos.
