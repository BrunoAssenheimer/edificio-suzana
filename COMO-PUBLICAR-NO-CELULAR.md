# Como publicar o Edifício Suzana

O ZIP contém a interface web, mas a publicação precisa ser feita em um serviço de hospedagem. O caminho mais simples é usar Vercel ou Netlify. Você pode continuar pelo celular, mas a etapa de importar o projeto e configurar as variáveis pode ser mais confortável em um computador.

## Antes de publicar
1. Confirme que o login do administrador funciona no Supabase.
2. No projeto de hospedagem, importe este projeto (a pasta `edificio-suzana-online`).
3. Configure o comando de build como `npm run build` e a pasta de saída como `dist`.
4. Adicione estas variáveis de ambiente no painel do serviço:
   - `VITE_SUPABASE_URL` = URL do projeto Supabase.
   - `VITE_SUPABASE_ANON_KEY` = chave `sb_publishable_...` do projeto.
5. Publique e abra o endereço gerado para testar o login.

## Testes obrigatórios antes de divulgar
- Login do administrador.
- Login de uma conta de morador.
- Morador não deve visualizar rascunhos.
- Admin cria demonstrativo e lançamento.
- Admin envia comprovante e consegue abri-lo.
- Admin publica demonstrativo e morador passa a visualizá-lo.

## Limitações desta versão
- A tela de moradores lista os perfis existentes, mas a criação de contas de outras pessoas ainda é feita pelo painel Supabase. Não compartilhe a chave secreta para automatizar isso no navegador.
- O envio automático de WhatsApp ainda não está conectado. É necessário configurar Meta WhatsApp Cloud API, template aprovado e secrets na Edge Function.
- Não divulgue o endereço aos moradores antes de concluir os testes com contas de diferentes perfis.
