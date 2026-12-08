# Consultas e verificações no Gmail

Use os endereços abaixo apenas como exemplos. Extraia remetentes reais de mensagens autorizadas antes de aplicar qualquer regra.

| Caso | Exemplo |
|---|---|
| Atualização de pedido | `{from:pedidos@example.com from:rastreio@example.com} {subject:pedido subject:entrega} -{subject:oferta subject:cupom subject:avaliação}` |
| Providência operacional | `from:alertas@example.com {subject:"ação necessária" subject:"pagamento falhou"} -{subject:"verificação concluída" subject:"código de acesso"}` |
| Revisão | `from:revisoes@example.com {subject:"revisão solicitada" subject:"approval required"} -{subject:"revisão concluída" subject:"aviso automático"}` |
| Retroativo | `newer_than:30d -in:spam -in:trash -in:drafts` combinado com a consulta validada |
| Exclusão de lembretes repetidos | Reúna por conversa ou identificador do evento e preserve apenas a ocorrência que representa a ação atual. |

Aspas buscam frases. Chaves e `OR` representam alternativas. Parênteses tornam explícitos os grupos em expressões compostas. Compare as listas de IDs de cada expressão isolada com a união obtida no provedor. Reconfirme os resultados se fizer a pesquisa em outra superfície. Gmail na web e API podem diferir na expansão de aliases e no alcance da busca entre mensagens da mesma conversa.

Para uma regra de recebimento, prefira remetente, destinatário, assunto e conteúdo verificável. Datas, itens enviados, estados atuais e marcadores existentes são critérios úteis de busca retroativa ou de reconciliação. Sempre confirme que um operador funciona na superfície escolhida antes de transformá-lo em regra de entrada.

Em um marcador anual, derive os limites do ano no fuso acordado e use segundos desde a época Unix se a integração oferecer essa opção. A API interpreta datas de calendário de pesquisa à meia-noite do fuso documentado pelo Gmail. Valide a virada com mensagens imediatamente antes e depois da fronteira e cruze a janela recente com cada ano. Use metadados da mensagem para resolver eventual ambiguidade de fronteira.

Na validação de um filtro, confira a ação persistida e reaplique a mesma busca como simulação. Confirme se a mensagem esperada tem os dois marcadores quando houver grupo e subpasta. Elimine duplicidades por ID de mensagem nas estatísticas globais e mantenha separadas as contagens por conversa e por rótulo.

## Fontes oficiais

- [Operadores de pesquisa do Gmail](https://support.google.com/mail/answer/7190)
- [Criar regras para filtrar e-mails](https://support.google.com/mail/answer/6579)
- [Pesquisar e filtrar mensagens na API Gmail](https://developers.google.com/workspace/gmail/api/guides/filtering?hl=pt-br)
- [Gerenciar filtros na API Gmail](https://developers.google.com/workspace/gmail/api/guides/filter_settings)
