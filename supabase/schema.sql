-- Já aplicado no projeto Supabase da Inovis. Mantido aqui como documentação.
-- Tabelas: inovis_leads (pedidos de orçamento) e inovis_admins (e-mails autorizados no /admin.html).
-- A tabela "leads" do funil Lunads NÃO é usada nem alterada por este site.

create table public.inovis_admins (email text primary key);
alter table public.inovis_admins enable row level security;
revoke all on public.inovis_admins from anon, authenticated;

create or replace function public.is_inovis_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.inovis_admins
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', '')));
$$;
revoke all on function public.is_inovis_admin() from public, anon;
grant execute on function public.is_inovis_admin() to authenticated;

create table public.inovis_leads (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  nome text not null check (char_length(nome) between 2 and 120),
  whatsapp text not null check (char_length(whatsapp) between 10 and 20),
  email text not null check (char_length(email) between 5 and 200),
  solucoes text check (char_length(solucoes) <= 300),
  detalhes text check (char_length(detalhes) <= 2000),
  status text not null default 'novo' check (status in ('novo','contatado','fechado'))
);
alter table public.inovis_leads enable row level security;

create policy "visitante envia lead" on public.inovis_leads
  for insert to anon, authenticated with check (status = 'novo');
create policy "admin le" on public.inovis_leads
  for select to authenticated using (public.is_inovis_admin());
create policy "admin atualiza" on public.inovis_leads
  for update to authenticated using (public.is_inovis_admin()) with check (public.is_inovis_admin());
create policy "admin apaga" on public.inovis_leads
  for delete to authenticated using (public.is_inovis_admin());

-- Para autorizar o admin (depois de criá-lo em Authentication > Users):
-- insert into public.inovis_admins (email) values ('SEU_EMAIL_ADMIN');
