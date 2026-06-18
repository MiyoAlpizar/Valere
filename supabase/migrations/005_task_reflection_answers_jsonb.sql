-- ==================================================
-- Dynamic task reflection answers
-- Safe to run multiple times in Supabase/PostgreSQL.
-- ==================================================

alter table public.task_reflection_questions
add column if not exists type text;

alter table public.task_reflection_questions
add column if not exists options jsonb not null default '[]'::jsonb;

alter table public.task_reflection_questions
add column if not exists min_value numeric;

alter table public.task_reflection_questions
add column if not exists max_value numeric;

alter table public.task_reflection_questions
add column if not exists is_active boolean not null default true;

update public.task_reflection_questions
set type = coalesce(nullif(type, ''), nullif(response_type, ''), 'textarea')
where type is null
   or type = '';

update public.task_reflection_questions
set type = 'textarea'
where type = 'multiline';

update public.task_reflection_questions
set type = 'single_choice'
where type in ('rating', 'choice', 'select');

alter table public.task_reflection_questions
alter column type set default 'textarea';

alter table public.task_reflection_questions
alter column type set not null;

do $$
begin
  if exists (
    select 1
    from pg_constraint
    where conname = 'task_reflection_questions_response_type_check'
      and conrelid = 'public.task_reflection_questions'::regclass
  ) then
    alter table public.task_reflection_questions
    drop constraint task_reflection_questions_response_type_check;
  end if;

  if not exists (
    select 1
    from pg_constraint
    where conname = 'task_reflection_questions_type_check'
      and conrelid = 'public.task_reflection_questions'::regclass
  ) then
    alter table public.task_reflection_questions
    add constraint task_reflection_questions_type_check
    check (type in ('number', 'text', 'textarea', 'boolean', 'single_choice', 'multiple_choice'));
  end if;
end $$;

alter table public.user_task_reflection_answers
alter column answer type jsonb
using to_jsonb(answer);

create index if not exists task_reflection_questions_task_active_order_idx
on public.task_reflection_questions (task_id, is_active, order_index);
