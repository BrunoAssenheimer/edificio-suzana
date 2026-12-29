-- Corrige os privilégios de acesso às tabelas do Edifício Suzana.
-- As políticas RLS existentes continuam controlando o que cada perfil pode fazer.
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT USAGE ON TYPE public.member_role, public.entry_kind, public.statement_status TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE
  public.profiles,
  public.statements,
  public.entries,
  public.receipts
TO authenticated;

GRANT SELECT ON TABLE
  public.audit_log,
  public.notification_log
TO authenticated;

-- O bucket continua privado; as políticas de storage.objects limitam as operações ao administrador.
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE storage.objects TO authenticated;
