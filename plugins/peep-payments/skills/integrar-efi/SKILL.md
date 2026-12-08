---
name: integrar-efi
description: Configure, teste e opere Pix Cobrança na API da Efí ou Gerencianet, inclusive OAuth, certificado p12 ou PEM, homologação, HTTP 403, mTLS de webhook e conciliação por consulta autenticada no GestorPeep e sistemas semelhantes.
---

# Integrar Efí

1. Reaproveite a aplicação dedicada quando existir. Separe Client ID, Client Secret e certificado de homologação dos de produção. Em homologação, habilite os escopos mínimos para o fluxo testado. Para Pix imediato via consulta, são necessários `cob.write` e `cob.read`; para webhook, confira os escopos correspondentes.
2. Guarde o certificado na instalação do servidor, fora da raiz pública, com permissão de leitura apenas para os usuários autorizados. Confira leitura pelo usuário real do PHP, o isolamento por `open_basedir` e o ambiente escolhido. Consulte [certificados e conciliação](references/certificados-e-conciliacao.md) para instalação e diagnóstico.
3. Valide a criação e a consulta de um Pix de homologação sem expor o método no checkout público. Renove o token OAuth após modificar escopos. `ATIVA` confirma emissão, não pagamento.
4. Escolha a confirmação conforme a infraestrutura. Use webhook se for possível validar o certificado do banco no ponto em que termina o TLS. Se esse caminho exigir reduzir a proteção do checkout, use consulta autenticada da cobrança pela API.
5. Na conciliação, exija correspondência entre cobrança e pagamento local, status `CONCLUIDA`, transação Pix e valor em centavos. Recuse divergências e use o fluxo idempotente de aprovação e registro financeiro.
6. Valide produção com uma cobrança de pequeno valor autorizada, vinculada ao cadastro de teste e do tipo avulso quando o plano não deve renovar. O titular realiza o pagamento. Confira a baixa e o lançamento no extrato antes de liberar ou recomendar o método no checkout.
