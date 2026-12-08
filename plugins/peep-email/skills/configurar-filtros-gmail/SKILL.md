---
name: configurar-filtros-gmail
description: Cria, corrige e valida filtros e marcadores do Gmail, testa critérios com buscas reais e aplica classificação retroativa por IDs. Use para regras de entrada, hierarquia pai e filho, correção de falsos positivos, verificação de automações e migração segura de marcadores.
---

# Configurar filtros do Gmail

## Preparar

- Confirme a conta, o destino e o efeito de cada regra. Registre filtros existentes, critérios, ações, nomes e IDs. Verifique se algum fluxo depende dos marcadores envolvidos.
- Use o conector para buscas, inventário, criação, visibilidade inicial, cores e rotulagem se essas operações estiverem disponíveis. Descubra se ele também lê e edita filtros. Se faltar essa capacidade, use as configurações do Gmail na sessão autorizada. Confira a conta após trocar de aba ou superfície.
- Construa cada consulta a partir de sinais reais. Combine remetente confirmado, frase específica e exclusões justificadas. Compare resultados de cada alternativa com o OR combinado. Consulte [padrões de consulta e verificação](references/consultas-gmail.md) para exemplos.
- Teste uma amostra positiva e outra negativa. Um comentário automatizado pode usar a expressão que também aparece num pedido de revisão. Uma mensagem de verificação pode vir de um gateway de pagamentos sem representar cobrança. Com zero amostras, registre regra futura sem validação histórica.

## Aplicar

1. Crie ou reutilize os marcadores. Abra `Configurações → Ver todas as configurações → Filtros e endereços bloqueados` quando usar a interface. Edite filtros equivalentes para evitar duplicidade. Confira os critérios e todas as ações antes de salvar.
2. Quando a navegação exigir que um e-mail apareça tanto no grupo quanto na subpasta, aplique os dois marcadores. Se a criação de filtro oferecer um único destino, use critérios idênticos em duas regras e valide ambos.
3. Separe regras de entrada da classificação retroativa. Para o histórico, faça uma busca delimitada, pagine até o fim, desconte IDs já rotulados e trate itens simultaneamente. Para triagem, escolha apenas sinais recentes ainda úteis e descarte lembretes repetidos, encerramentos explícitos e prazos claramente vencidos.
4. Aplique somente os marcadores necessários. Use atualização em lote por IDs e preserve rótulos de sistema. Mantenha a Caixa de entrada como padrão. Ao ativar arquivamento para uma lista autorizada de baixo valor imediato, aplique-o só no escopo e na janela autorizados. Marcar a opção retroativa da interface também executa as outras ações selecionadas.
5. Leia de volta a lista de filtros e confirme critérios e destinos reais. Valide contagens e interseções por marcador. Teste o pai e o filho, a ausência de falsos positivos conhecidos e a preservação das rotinas do projeto. Informe quais critérios revisou, quantas mensagens alterou e o que a evidência não permitiu confirmar.
