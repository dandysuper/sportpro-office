-- SPORTPRO OFFICE: планировщик залов. Выполнить один раз в Supabase → SQL Editor.
-- Все участники рабочего пространства (sportpro_workspace_members) видят и правят все планы.

create table if not exists public.sportpro_floor_plans (
  workspace_id text not null,
  id text not null,
  name text not null default '',
  plan jsonb not null,
  version integer not null default 1,
  updated_by text,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (workspace_id, id)
);

create index if not exists sportpro_floor_plans_ws_updated_idx
  on public.sportpro_floor_plans (workspace_id, updated_at desc);

alter table public.sportpro_floor_plans enable row level security;

drop policy if exists "sportpro floor plans member read" on public.sportpro_floor_plans;
drop policy if exists "sportpro floor plans member insert" on public.sportpro_floor_plans;
drop policy if exists "sportpro floor plans member update" on public.sportpro_floor_plans;

create policy "sportpro floor plans member read"
  on public.sportpro_floor_plans for select to authenticated
  using (exists (select 1 from public.sportpro_workspace_members m
    where m.workspace_id = sportpro_floor_plans.workspace_id and m.user_id = auth.uid()));

create policy "sportpro floor plans member insert"
  on public.sportpro_floor_plans for insert to authenticated
  with check (exists (select 1 from public.sportpro_workspace_members m
    where m.workspace_id = sportpro_floor_plans.workspace_id and m.user_id = auth.uid()));

create policy "sportpro floor plans member update"
  on public.sportpro_floor_plans for update to authenticated
  using (exists (select 1 from public.sportpro_workspace_members m
    where m.workspace_id = sportpro_floor_plans.workspace_id and m.user_id = auth.uid()))
  with check (exists (select 1 from public.sportpro_workspace_members m
    where m.workspace_id = sportpro_floor_plans.workspace_id and m.user_id = auth.uid()));

revoke all on public.sportpro_floor_plans from anon;
grant select, insert, update on public.sportpro_floor_plans to authenticated;

-- Схемы помещений (фото, сканы, PDF → PNG/JPG). Путь файла: <workspace_id>/<имя>
insert into storage.buckets (id, name, public)
values ('plan-assets', 'plan-assets', false)
on conflict (id) do nothing;

drop policy if exists "plan assets member read" on storage.objects;
drop policy if exists "plan assets member insert" on storage.objects;

create policy "plan assets member read"
  on storage.objects for select to authenticated
  using (bucket_id = 'plan-assets' and exists (select 1 from public.sportpro_workspace_members m
    where m.workspace_id = (storage.foldername(name))[1] and m.user_id = auth.uid()));

create policy "plan assets member insert"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'plan-assets' and exists (select 1 from public.sportpro_workspace_members m
    where m.workspace_id = (storage.foldername(name))[1] and m.user_id = auth.uid()));
