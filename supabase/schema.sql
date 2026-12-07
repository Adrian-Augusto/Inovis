-- Rode no Supabase: SQL Editor > New query > Run
-- Antes de rodar, troque COLOQUE_O_EMAIL_DO_ADMIN pelo e-mail do usuário admin.

create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  nome text not null check (char_length(nome) between 2 and 120),
  whatsapp text not null check (char_length(whatsapp) between 10 and 20),
  email text not null check (char_length(email) between 5 and 200),
  solucoes text check (char_length(solucoes) <= 300),
  detalhes text check (char_length(detalhes) <= 2000),
  status text not null default 'novo' check (status in ('novo','contatado','fechado'))
);

alter table public.leads enable row level security;

-- Qualquer visitante pode ENVIAR um orçamento (somente inserir).
create policy "visitante envia lead" on public.leads
  for insert to anon, authenticated
  with check (status = 'novo');

-- Somente o admin lê, atualiza e apaga.
create policy "admin le" on public.leads
  for select to authenticated
  using ((auth.jwt() ->> 'email') = 'COLOQUE_O_EMAIL_DO_ADMIN');

create policy "admin atualiza" on public.leads
  for update to authenticated
  using ((auth.jwt() ->> 'email') = 'COLOQUE_O_EMAIL_DO_ADMIN')
  with check ((auth.jwt() ->> 'email') = 'COLOQUE_O_EMAIL_DO_ADMIN');

create policy "admin apaga" on public.leads
  for delete to authenticated
  using ((auth.jwt() ->> 'email') = 'COLOQUE_O_EMAIL_DO_ADMIN');
