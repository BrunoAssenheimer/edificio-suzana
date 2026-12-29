// Deploy como Supabase Edge Function. Chamada somente pelo backend após publicar demonstrativo.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const cors = { 'Access-Control-Allow-Origin': '*', 'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type' };
Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  try {
    const auth = req.headers.get('Authorization') ?? '';
    const supabase = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);
    const token = auth.replace(/^Bearer\s+/i, '');
    const { data: { user }, error: userError } = await supabase.auth.getUser(token);
    if (userError || !user) return new Response(JSON.stringify({ error: 'Não autorizado' }), { status: 401, headers: cors });
    const { data: profile } = await supabase.from('profiles').select('role,active').eq('id', user.id).single();
    if (!profile?.active || profile.role !== 'admin') return new Response(JSON.stringify({ error: 'Apenas o síndico pode publicar avisos' }), { status: 403, headers: cors });

    const { statement_id } = await req.json();
    const { data: statement, error: statementError } = await supabase.from('statements').select('id,reference_month,status').eq('id', statement_id).single();
    if (statementError || !statement || statement.status !== 'published') throw new Error('Demonstrativo não publicado.');

    const { data: residents, error: residentsError } = await supabase.from('profiles').select('id,phone_e164').eq('active', true).eq('whatsapp_opt_in', true).not('phone_e164', 'is', null);
    if (residentsError) throw residentsError;

    const tokenMeta = Deno.env.get('WHATSAPP_TOKEN');
    const phoneId = Deno.env.get('WHATSAPP_PHONE_NUMBER_ID');
    const template = Deno.env.get('WHATSAPP_TEMPLATE_NAME');
    const language = Deno.env.get('WHATSAPP_TEMPLATE_LANGUAGE') ?? 'pt_BR';
    if (!tokenMeta || !phoneId || !template) throw new Error('Integração WhatsApp não configurada.');

    const month = new Date(statement.reference_month + 'T12:00:00Z').toLocaleDateString('pt-BR', { month: 'long', year: 'numeric', timeZone: 'UTC' });
    const results = await Promise.all((residents ?? []).map(async (resident) => {
      const response = await fetch(`https://graph.facebook.com/v21.0/${phoneId}/messages`, {
        method: 'POST', headers: { Authorization: `Bearer ${tokenMeta}`, 'Content-Type': 'application/json' },
        body: JSON.stringify({ messaging_product: 'whatsapp', to: resident.phone_e164, type: 'template', template: { name: template, language: { code: language }, components: [{ type: 'body', parameters: [{ type: 'text', text: month }] }] } })
      });
      const body = await response.json();
      await supabase.from('notification_log').insert({ statement_id, profile_id: resident.id, status: response.ok ? 'sent' : 'failed', provider_message_id: body?.messages?.[0]?.id ?? null, error_message: response.ok ? null : JSON.stringify(body) });
      return { profile_id: resident.id, sent: response.ok };
    }));
    return new Response(JSON.stringify({ total: results.length, sent: results.filter(x => x.sent).length, failed: results.filter(x => !x.sent).length }), { headers: { ...cors, 'Content-Type': 'application/json' } });
  } catch (e) {
    return new Response(JSON.stringify({ error: e instanceof Error ? e.message : 'Erro interno' }), { status: 400, headers: { ...cors, 'Content-Type': 'application/json' } });
  }
});
