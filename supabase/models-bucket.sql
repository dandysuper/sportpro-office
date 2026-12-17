-- Публичное хранилище для HQ 3D-моделей тренажёров (файлы <артикул>.glb, например E6237.glb).
-- Модели не секретны, чтение открыто всем; загружать файлы могут только вы через панель Supabase.
insert into storage.buckets (id, name, public)
values ('models', 'models', true)
on conflict (id) do update set public = true;
