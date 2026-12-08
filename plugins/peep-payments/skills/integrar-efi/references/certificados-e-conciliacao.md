# Efí: certificados e conciliação

- [Credenciais, certificados e escopos](https://dev.efipay.com.br/docs/api-pix/credenciais/)
- [Cobranças imediatas e cenários de homologação](https://dev.efipay.com.br/docs/api-pix/cobrancas-imediatas/)
- [Webhooks e cadeias TLS oficiais](https://dev.efipay.com.br/docs/api-pix/webhooks/)
- [Tarifas Efí](https://sejaefi.com.br/tarifas/)

## Instalar e diagnosticar

| Sintoma | Conferir |
|---|---|
| Certificado emitido, arquivo ausente | Baixe na tela de emissão; evite regenerar ou desativar o existente sem avaliar dependências. |
| O Terminal lê o PEM, mas o painel rejeita o caminho | Teste com o usuário do pool PHP-FPM e com o `open_basedir` efetivo. Use um diretório privado já autorizado. |
| HTTP 403 na criação, mas consulta autorizada | Confira `cob.write` no ambiente escolhido e obtenha novo token para evitar o cache anterior à permissão. |
| Webhook não encontrado | Consulte a configuração da chave e a resposta estruturada da API. Código HTTP isolado não identifica a causa. |
| A Efí exige mTLS no retorno | Identifique o ponto em que termina o TLS, inclusive CDN/proxy. O certificado privado do lojista não substitui a cadeia pública da Efí usada para autenticar chamadas do banco. |

Converta o P12 para o PEM exigido pela aplicação em uma pasta temporária protegida. Verifique validade e legibilidade da chave sem imprimir seu conteúdo. Transfira por canal administrado e configure o caminho no painel. Nunca envie P12, PEM privado, Client Secret, token ou QR de autenticação em chat ou repositório. Informe somente diagnóstico, tipo de ambiente e resultados sanitizados.

## Operar por API

- Faça consultas autenticadas por TXID. Separe emissão, status no banco, aprovação no sistema e apresentação no checkout. Não aprove por recebimento de HTTP 200, quantidade de eventos ou status `ATIVA`.
- Conforme a política de negócio, compare valor original e valor recebido em centavos, descarte resultados ambíguos e encaminhe divergências para revisão. No caso GestorPeep, a rotina verifica IDs Pix duplicados e devoluções, exige coincidência de valor e usa a aprovação existente para registrar receita uma única vez.
- Agende conforme o volume e as cotas da API. No caso documentado, a produção usou conciliação a cada minuto, janela de sete dias e consulta manual direcionada pelo ID do pagamento para casos antigos. A operação não cria cobranças por conta própria e impede execuções simultâneas da mesma rotina.
- Confira se a rotina roda com o usuário do serviço. Zero consultados e zero falhas valida a execução, mas não comprova a baixa. Valide com pagamento real autorizado e confira status pago, categoria de receita e efeito sobre o plano.
- Alterar a aparência do checkout pode exigir um deploy distinto da configuração do gateway. Compare a configuração salva, a revisão em produção e a página efetivamente entregue. Se não conseguir abrir uma prévia autorizada, informe essa limitação.

**Distinção comercial:** Pix Cobrança com confirmação automatizada pelo sistema não equivale ao produto Pix Automático recorrente. Consulte a tarifa do contrato que realmente se aplica ao fluxo.
