---
name: manter-triagem-email
description: Mantém a fila de Ação, a classificação anual, as estatísticas e os estados de rotinas de e-mail. Use para conciliar envios e processamentos, evitar lembretes duplicados, monitorar filas, aplicar marcadores por ano ou verificar automações recorrentes do Gmail e de outros provedores.
---

# Manter a triagem de e-mail

## Fila de ação

- Reserve **Responder** para pedidos direcionados e **Revisar e aprovar** para uma decisão ou revisão explícita. Encaminhe alertas que exigem correção, verificação ou renovação para **Providência necessária**. Uma mensagem automática de atividades ou um lembrete publicitário é insuficiente para classificar uma pendência.
- Verifique conversas e sinais objetivos de resolução, prazo e repetição antes de classificar o histórico. Preserve um marcador de acompanhamento manual quando envio, resposta ou resolução não puderem ser confirmados. Na revisão semanal, remova a subpasta de ação e também o marcador principal, se não restar outro estado de ação.

## Estados de automação e arquivo

1. Identifique a origem de verdade para cada estado. Por exemplo, uma rotina aplica `Capturas/Processado` quando conclui. Preserve esse marcador técnico e espelhe o estado em um marcador visível do projeto. Classifique **Sem confirmação** como ausência de evidência. Uma execução de organização não envia, reenvia, encaminha nem reprocessa o conteúdo.
2. Em cada execução autorizada, liste os nomes e IDs, leia todas as páginas relevantes e compare conjuntos. Aplique apenas diferenças. Para um envio confirmado, acrescente **Processados** e remova apenas **Sem confirmação** quando estiver presente. Em busca incompleta, deixe o estado intacto.
3. Para o arquivo anual, mantenha o ano como uma dimensão paralela aos temas. No preenchimento inicial use o intervalo histórico autorizado. Na manutenção, use uma janela recente com sobreposição para recuperar atrasos e teste a virada de ano no fuso escolhido. Oculte os marcadores anuais na lista de mensagens se a preferência for uma barra de leitura limpa.
4. Use agendamento ou gatilho apenas quando solicitado. Escolha o recurso conforme o sinal real. Um evento de novo e-mail pode não capturar uma mudança posterior de marcador. Use reconciliação periódica nesse caso. Reduza notificações de rotina e reporte falha persistente segundo a preferência do usuário.

## Prestar contas

Registre quantas mensagens únicas foram examinadas, modificadas, mantidas e excluídas da seleção, por janela e destino. Mantenha à parte contagens por marcador, por conversa, por ano e por estado; informe sobreposições e necessidades de validação. Compare amostras positivas e negativas e verifique que uma segunda execução não repete mutações já realizadas.
