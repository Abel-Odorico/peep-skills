# Operação de Pix: Appmax e Efí

Registro público sanitizado do trabalho de integração em um checkout Peep. Valores de teste são mantidos como contexto; identificadores reais de pagamentos, clientes, servidores e credenciais ficam no ambiente operacional.

| Etapa | Appmax | Efí |
|---|---|---|
| Credenciais | Emissão via painel do lojista para loja própria; publicação na App Store é outro fluxo. | Aplicação dedicada, escopos e certificados distintos para homologação e produção. |
| Emissão | Um Pix real de R$ 5,00 foi criado e aprovado pelo gateway. | Emissão e consulta passaram em homologação; um Pix real avulso de R$ 0,01 foi emitido. |
| Confirmação | Eventos chegaram por webhook, mas o receptor rejeitou o ID presente em `data.id` por esperar `order_id`. | O webhook exigiu mTLS na borda; a conciliação foi implementada consultando a API autenticada. |
| Baixa no sistema | Pendente de corrigir o adaptador, reprocessar o evento já pago e verificar a baixa. | Baixa automática confirmada no pagamento e no extrato, como receita avulsa, sem renovar o plano. |
| Checkout | Um pedido aprovado no gateway não comprova que o método está pronto para a rotina comercial. | Gateway de produção habilitado; ordenação e selo de recomendação implantados e validados no código. O selo não foi observado em uma prévia do cliente nesse teste. |

## Decisões reutilizáveis

1. **Confirme a topologia antes de mexer no TLS.** O proxy terminava o TLS antes do Nginx. Configurar apenas o Nginx não faria o webhook receber a autenticação da Efí. Optou-se pela consulta autenticada para preservar a configuração do checkout.
2. **Não confunda acesso do shell com acesso da aplicação.** O PHP-FPM rodava com usuário próprio e caminhos restritos. A validação correta foi no contexto do pool, com o PEM em uma pasta privada já permitida.
3. **Mesma transação, uma baixa.** Correlacione o ID do gateway com o pagamento local, confira valor e estado no provedor e proteja a aprovação contra corridas. No fluxo avulso corrigido, apenas a execução que muda o status para pago grava a entrada financeira.
4. **Verifique os componentes separadamente.** Pedido aprovado, entrega HTTP, aceite do payload, baixa, lançamento e renovação podem divergir. Agendamento ativo sem pagamentos examinados não prova conciliação. Merge e teste de sintaxe não provam a experiência no navegador.
5. **Planeje a ativação por etapas.** Configure, homologue, valide o pagamento real avulso autorizado, libere o meio e então confira sua posição no checkout. Mantenha o diagnóstico e a recuperação do pagamento existente independentes da emissão de novas cobranças.
6. **Compare o líquido e as condições contratadas.** No teste Appmax, uma venda de R$ 5,00 mostrou R$ 3,96 líquidos antes de eventual saque. Isso é observação da conta testada, não tabela universal. Para Efí, use a tarifa de Pix Cobrança via API, não a de Pix Automático recorrente.

## Materiais operacionais

- [Skill Appmax](../plugins/peep-payments/skills/integrar-appmax/SKILL.md)
- [Skill Efí](../plugins/peep-payments/skills/integrar-efi/SKILL.md)

Atualize este registro quando houver evidência nova da baixa da Appmax ou verificação do checkout no navegador. Não publique payloads reais, QR Codes, URLs autenticadas ou saídas integrais do servidor.
