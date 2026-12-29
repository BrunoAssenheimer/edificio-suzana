# Interface web — especificação funcional

## Rotas
- `/login`: e-mail e senha; sem botão de cadastro público.
- `/admin`: painel do síndico, saldo, receitas, despesas, rascunhos e ações administrativas.
- `/admin/lancamentos`: criar/editar lançamento e anexar comprovantes.
- `/admin/moradores`: criar usuários, definir unidade, telefone, consentimento WhatsApp e ativar/desativar.
- `/admin/demonstrativos`: conferir, publicar e consultar histórico.
- `/conselho`: painel de consulta completa, sem controles de edição.
- `/morador`: painel de consulta dos demonstrativos publicados.

## Cálculo do saldo
Saldo final = saldo inicial + soma das receitas − soma das despesas. O sistema deve exibir totais por categoria e por mês, além do extrato detalhado.

## Publicação e WhatsApp
1. Admin confere o mês e confirma a publicação.
2. O backend grava `status='published'`, `published_at` e `published_by`.
3. Só depois do commit, chama `notify-whatsapp`.
4. A função envia template aprovado aos perfis ativos com telefone e consentimento.
5. O resultado de cada envio fica no histórico de notificações; falhas podem ser reenviadas pelo admin.

## Importação do app local
A importação deve ser feita a partir do backup JSON exportado no aplicativo local. Validar datas, valores, tipos e anexos antes de gravar. Importar primeiro como rascunho e conferir os totais; não publicar automaticamente.
