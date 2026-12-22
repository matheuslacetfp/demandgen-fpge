-- ============================================================
-- DemandGen FPGE — setup do Supabase
-- Cole este arquivo inteiro no SQL Editor do Supabase e rode.
-- É idempotente: pode rodar de novo sem apagar dados.
--
-- ATENÇÃO (v1 sem login): as policies abaixo liberam leitura e
-- escrita para o papel "anon" (qualquer pessoa com o link da
-- página e a anon key, que é pública por design). É um projeto
-- interno de equipe e os dados são só checklist/status — sem
-- dado pessoal de aluno. Se um dia isso mudar, troque as
-- policies por autenticação (Supabase Auth) antes de guardar
-- qualquer informação sensível aqui.
-- ============================================================

create table if not exists public.dg_takes (
  id           text primary key,          -- ex.: V1_01A__principal, V1_01A__reserva
  fonte        text not null default '',
  tc_in        text not null default '',
  tc_out       text not null default '',
  autorizacao  text not null default 'pendente',  -- sim | não | pendente
  vertical_ok  text not null default 'pendente',  -- sim | não | pendente
  status       text not null default 'a separar', -- a separar | separado | aprovado | descartado
  responsavel  text not null default '',
  observacao   text not null default '',
  updated_at   timestamptz not null default now()
);

create table if not exists public.dg_entregas (
  id         text primary key,            -- ex.: FPGE_DG_V1_9x16
  status     text not null default 'a fazer', -- a fazer | em edição | em aprovação | aprovado | entregue
  updated_at timestamptz not null default now()
);

create table if not exists public.dg_etapas (
  id         text primary key,            -- etapa1 .. etapa6
  feito      boolean not null default false,
  updated_at timestamptz not null default now()
);

create table if not exists public.dg_pendencias (
  id         text primary key,            -- ex.: pend_v1_nota_mil
  status     text not null default 'pendente', -- pendente | confirmado | ajustar texto
  updated_at timestamptz not null default now()
);

alter table public.dg_takes      enable row level security;
alter table public.dg_entregas   enable row level security;
alter table public.dg_etapas     enable row level security;
alter table public.dg_pendencias enable row level security;

-- Policies anon (leitura + escrita). drop antes de criar = idempotente.
drop policy if exists "dg_takes anon select"      on public.dg_takes;
drop policy if exists "dg_takes anon insert"      on public.dg_takes;
drop policy if exists "dg_takes anon update"      on public.dg_takes;
drop policy if exists "dg_entregas anon select"   on public.dg_entregas;
drop policy if exists "dg_entregas anon insert"   on public.dg_entregas;
drop policy if exists "dg_entregas anon update"   on public.dg_entregas;
drop policy if exists "dg_etapas anon select"     on public.dg_etapas;
drop policy if exists "dg_etapas anon insert"     on public.dg_etapas;
drop policy if exists "dg_etapas anon update"     on public.dg_etapas;
drop policy if exists "dg_pendencias anon select" on public.dg_pendencias;
drop policy if exists "dg_pendencias anon insert" on public.dg_pendencias;
drop policy if exists "dg_pendencias anon update" on public.dg_pendencias;

create policy "dg_takes anon select"      on public.dg_takes      for select to anon using (true);
create policy "dg_takes anon insert"      on public.dg_takes      for insert to anon with check (true);
create policy "dg_takes anon update"      on public.dg_takes      for update to anon using (true) with check (true);
create policy "dg_entregas anon select"   on public.dg_entregas   for select to anon using (true);
create policy "dg_entregas anon insert"   on public.dg_entregas   for insert to anon with check (true);
create policy "dg_entregas anon update"   on public.dg_entregas   for update to anon using (true) with check (true);
create policy "dg_etapas anon select"     on public.dg_etapas     for select to anon using (true);
create policy "dg_etapas anon insert"     on public.dg_etapas     for insert to anon with check (true);
create policy "dg_etapas anon update"     on public.dg_etapas     for update to anon using (true) with check (true);
create policy "dg_pendencias anon select" on public.dg_pendencias for select to anon using (true);
create policy "dg_pendencias anon insert" on public.dg_pendencias for insert to anon with check (true);
create policy "dg_pendencias anon update" on public.dg_pendencias for update to anon using (true) with check (true);

-- Seed: entregas, etapas e pendências já nascem criadas.
-- (Os takes não precisam de seed: a página faz upsert ao editar,
--  e plano sem linha no banco aparece como "a separar".)
insert into public.dg_entregas (id) values
  ('FPGE_DG_V1_9x16'),('FPGE_DG_V1_1x1'),('FPGE_DG_V1_16x9'),
  ('FPGE_DG_V2_9x16'),('FPGE_DG_V2_1x1'),('FPGE_DG_V2_16x9'),
  ('FPGE_DG_V3_9x16'),('FPGE_DG_V3_1x1'),('FPGE_DG_V3_16x9'),
  ('FPGE_DG_V4_9x16'),('FPGE_DG_V4_1x1'),('FPGE_DG_V4_16x9'),
  ('FPGE_DG_V5_9x16'),('FPGE_DG_V5_1x1'),('FPGE_DG_V5_16x9')
on conflict (id) do nothing;

insert into public.dg_etapas (id) values
  ('etapa1'),('etapa2'),('etapa3'),('etapa4'),('etapa5'),('etapa6')
on conflict (id) do nothing;

insert into public.dg_pendencias (id) values
  ('pend_v1_nota_mil'),('pend_v1_registro'),('pend_v1_numero'),
  ('pend_v2_planejamento'),('pend_v3_professores'),('pend_v4_audio'),
  ('pend_v5_frequencia'),('pend_v5_correcao'),('pend_botao')
on conflict (id) do nothing;
