-- ==================================================
-- Task reflection questions dynamic UI fields
-- Safe to run multiple times in Supabase/PostgreSQL.
-- ==================================================

alter table public.task_reflection_questions
add column if not exists response_type text not null default 'multiline';

alter table public.task_reflection_questions
alter column response_type set default 'multiline';

alter table public.task_reflection_questions
add column if not exists icon text;

alter table public.task_reflection_questions
add column if not exists helper_text text;

alter table public.task_reflection_questions
add column if not exists is_global boolean not null default false;

alter table public.task_reflection_questions
alter column is_global set default false;

update public.task_reflection_questions
set response_type = 'multiline'
where response_type is null
   or response_type not in ('number', 'text', 'multiline', 'rating', 'boolean');

update public.task_reflection_questions
set is_global = false
where is_global is null;

alter table public.task_reflection_questions
alter column response_type set not null;

alter table public.task_reflection_questions
alter column is_global set not null;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'task_reflection_questions_response_type_check'
      and conrelid = 'public.task_reflection_questions'::regclass
  ) then
    alter table public.task_reflection_questions
    add constraint task_reflection_questions_response_type_check
    check (response_type in ('number', 'text', 'multiline', 'rating', 'boolean'));
  end if;
end $$;

create index if not exists task_reflection_questions_task_global_order_idx
on public.task_reflection_questions (task_id, is_global, order_index);
