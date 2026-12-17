-- Автоочистка архива планов: проекты, удалённые более 30 дней назад, стираются навсегда.
-- Выполнить один раз в Supabase → SQL Editor.
create extension if not exists pg_cron;

select cron.unschedule('purge-floor-plans') where exists (select 1 from cron.job where jobname = 'purge-floor-plans');

select cron.schedule(
  'purge-floor-plans',
  '15 3 * * *',
  $$ delete from public.sportpro_floor_plans where deleted_at is not null and deleted_at < now() - interval '30 days' $$
);
