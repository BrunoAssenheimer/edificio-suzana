# Configuração do projeto Supabase — Edifício Suzana

Este projeto já foi preparado com a URL e a chave pública informadas para o Supabase.

- URL: `https://erobvbcxjdjrrznmklnj.supabase.co`
- Chave pública: configurada no arquivo `.env` como `VITE_SUPABASE_ANON_KEY`.

## Situação já concluída
- As tabelas principais foram criadas no Supabase.
- O bucket privado `receipts` foi confirmado no Storage.
- O login por e-mail/senha foi habilitado e o cadastro público foi desativado.
- O perfil inicial do administrador foi inserido na tabela `public.profiles`.

**Não execute novamente a migration `supabase/migrations/001_initial_schema.sql` no projeto atual.** Ela contém comandos de criação de tipos e políticas que já podem existir. Não é necessário recriar as tabelas.

## Segurança
- A chave `sb_publishable_...` é pública e pode ser usada no frontend.
- Nunca coloque `service_role`, `sb_secret_...`, senha do banco ou token do WhatsApp no navegador.
- Não habilite cadastro público. As contas serão criadas pelo administrador.

## Publicação
Consulte `COMO-PUBLICAR-NO-CELULAR.md` e `README.md`. O deploy exige um serviço de hospedagem estática e as variáveis `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY` configuradas no painel do provedor.

## Recursos ainda não concluídos
- A criação de usuários de moradores/conselho pela interface ainda não está automatizada; use Authentication → Users no Supabase e depois crie o perfil correspondente.
- O WhatsApp automático depende da configuração Meta WhatsApp Cloud API, template aprovado e Edge Function com secrets no servidor.
- Testar todos os perfis e fluxos antes de divulgar o endereço aos moradores.
