# Organização de e-mails por projeto

Use este roteiro para organizar uma caixa compartilhada ou pessoal, estruturar uma migração ou acrescentar triagem a um projeto sem interferir nas rotinas que já processam mensagens.

## Escolha a etapa

| Objetivo | Skill | Resultado |
|---|---|---|
| Mapear a caixa, remover duplicidade visual e desenhar a organização | [organizar-caixa-de-email](../plugins/peep-email/skills/organizar-caixa-de-email/SKILL.md) | Inventário, mapa de marcadores e dependências |
| Ativar critérios no Gmail e classificar mensagens anteriores | [configurar-filtros-gmail](../plugins/peep-email/skills/configurar-filtros-gmail/SKILL.md) | Filtros verificados, histórico rotulado e contagem de execução |
| Manter prioridades, arquivo anual e estados de processamento | [manter-triagem-email](../plugins/peep-email/skills/manter-triagem-email/SKILL.md) | Reconciliação por diferenças, operação semanal e métricas |

## Comece pequeno

1. Identifique de três a cinco fontes de alto volume, os tipos de mensagem mais úteis e as rotinas que já dependem de marcadores e filtros.
2. Defina uma estrutura curta, por exemplo **01 ⚡ Ação**, **02 💳 Financeiro**, **03 🧩 Projetos** e **04 🗄️ Arquivo**. Use nome e ícone junto da cor. Se houver histórico para decisão posterior, use um grupo final claramente nomeado.
3. Valide cada regra com uma pequena amostra antes de publicar. Use [consultas de referência](../plugins/peep-email/skills/configurar-filtros-gmail/references/consultas-gmail.md) como ponto de partida.
4. Aplique o histórico em janela aprovada. Quando o usuário precisar acessar o grupo e a subpasta separadamente, confira a presença dos dois marcadores.
5. Confirme o comportamento com os IDs de origem e destino e com a lista de regras persistidas. Respeite o estado de leitura e a Caixa de entrada. Só use ações adicionais se fizerem parte do escopo.

## Checklist de implantação

| Verificação | Evidência esperada |
|---|---|
| Não há duplicatas visíveis | Lista de rótulos de usuário antes e depois e ordem verificada na barra lateral |
| Um filtro não captura falsos positivos conhecidos | Busca com amostras positivas e negativas, incluindo mensagens de conta e promoções disfarçadas de confirmação |
| As automações continuam funcionando | Identificadores, nomes e filtros técnicos preservados e destinos conferidos |
| Ação reúne as prioridades | Pai e subpasta aparecem juntos e comentários de atividade ficam fora da fila de revisão |
| Pedidos se distinguem de cobrança e relatórios | Confirmações e entregas ficam em Pedidos, cobranças em Financeiro e métricas no tema de origem |
| O arquivo anual tem fronteiras corretas | Mensagens vizinhas da virada de ano confirmadas usando o fuso definido |
| A repetição é segura | Uma nova execução encontra zero diferenças para dados já tratados |

## Métricas úteis

| Indicador | Como calcular |
|---|---|
| Cobertura | Mensagens únicas classificadas divididas pelas elegíveis no período |
| Volume por tema | Mensagens com cada marcador, com indicação de sobreposição |
| Fila de ação | Mensagens ou conversas por estado, com idade e sinal de resolução quando disponível |
| Confiabilidade da regra | Proporção de acertos na amostra revisada, com tamanho da amostra e exemplos de falsos positivos |
| Pendências de automação | Envios elegíveis menos processados confirmados, usando IDs distintos |
| Mudança por execução | Mensagens alteradas e diferenças pendentes de verificação |

Em caso de classificação errada, pause a regra responsável, preserve o inventário e compare os IDs recém-rotulados com a amostra correta. Remova apenas as associações criadas pela regra no intervalo afetado. Teste a revisão antes de reativá-la.
