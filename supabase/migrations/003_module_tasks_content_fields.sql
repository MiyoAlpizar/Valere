-- Valere module task content fields migration.
-- Adds the new structured content fields while preserving legacy instructions.

alter table public.module_tasks
add column if not exists objective text;

alter table public.module_tasks
add column if not exists how_to_complete text;

alter table public.module_tasks
add column if not exists examples text;

-- Keep old data available through the new field.
-- This is intentionally non-destructive and can be run more than once.
update public.module_tasks
set how_to_complete = instructions
where how_to_complete is null
  and instructions is not null;
