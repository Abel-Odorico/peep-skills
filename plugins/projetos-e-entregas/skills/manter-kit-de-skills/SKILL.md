---
name: manter-kit-de-skills
description: Organiza e valida coleções de skills distribuídas em mais de uma ferramenta. Use para revisar um ZIP, gerar inventário e catálogo, reconciliar variantes, melhorar instalação e atualização ou preparar uma edição pública.
---

# Manter um kit de skills

1. Liste as entradas de cada distribuição antes de extrair ou rodar instaladores. Identifique a fonte canônica por skill e relacione wrappers, cópias geradas, documentação, referências e licenças. Conte skills únicas pelo nome declarado. Conte cada variante e os nós do mapa em métricas distintas.
2. Mantenha um manifesto com versão, identificador, origem, destinos suportados, dependências e perfis de distribuição. Gere índice e mapa a partir desse manifesto. Aponte links faltantes e divergências com o inventário instalado. Modele variações por ferramenta como adaptações pequenas.
3. Planeje uma prévia de instalação com destino, adições, atualizações e conflitos. Preserve arquivos externos ao kit e use o manifesto da última instalação para reconhecer o que pode ser atualizado. Teste em cópias isoladas instalação limpa, segunda execução, migração, conflitos e reversão.
4. Para a edição pública, revise a lista de inclusão. Escreva conteúdo genérico com exemplos fictícios. Confirme direitos de redistribuição e confira texto, URLs, arquivos compactados aninhados, imagens e metadados. Monte o produto final a partir da seleção aprovada e inspecione seu inventário novamente.
5. Valide o pacote reaberto. Confira versão, referências, presença de recursos e paridade entre manifesto, catálogo e instalação. Registre resultados por ferramenta e declare quais casos dependem de teste adicional.

Exemplo fictício: um pacote exibe 12 arquivos de skill para quatro ferramentas. Se os três nomes se repetirem de forma equivalente nos quatro destinos, o catálogo deve anunciar três skills e quatro destinos. Conte itens extras do mapa como referências externas e explique por que não são instalados.
