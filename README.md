# Edifício Suzana — aplicativo web

Interface web inicial conectada ao projeto Supabase configurado. Inclui login por e-mail/senha, painel, demonstrativos, receitas/despesas, upload privado de comprovantes e consulta de moradores cadastrados.

## Requisitos
- Node.js 20 ou superior
- Projeto Supabase com as tabelas e políticas RLS da migration já executadas
- Bucket privado `receipts`

## Configuração
1. Copie `.env.example` para `.env`.
2. Preencha `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY` com a URL e a chave pública (publishable) do Supabase.
3. Nunca coloque `service_role`, `sb_secret` ou token do WhatsApp no frontend.

## Executar no computador
```bash
npm install
npm run dev
```

## Gerar versão para hospedagem
```bash
npm install
npm run build
```
Envie o conteúdo da pasta `dist` para um host estático (por exemplo, Vercel ou Netlify). Configure as mesmas variáveis `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY` no painel do host antes de publicar.

## Observações importantes
- O cadastro de moradores ainda é feito em Authentication → Users no Supabase e depois deve receber uma linha correspondente em `public.profiles`. O frontend não cria usuários de terceiros porque isso exige uma Edge Function segura com `service_role` no servidor.
- A notificação automática por WhatsApp ainda não está ativada. Exige Meta WhatsApp Cloud API, template aprovado e Edge Function implantada com secrets no servidor.
- Antes de publicar para todos os moradores, teste login, permissões, lançamento, upload/download de comprovante e publicação com contas de admin, conselho e morador.
- A chave `publishable` é pública e pode estar no frontend. Não use a chave `secret` ou `service_role` no navegador.
