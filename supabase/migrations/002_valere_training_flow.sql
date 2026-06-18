-- Valere training flow migration.
-- Adds module video, daily task progress rules, task-level reflections, XP events,
-- and module unlock rules without dropping existing data.

create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ==================================================
-- Existing table extensions
-- ==================================================

alter table public.modules
add column if not exists video_url text;

alter table public.modules
add column if not exists minimum_days integer not null default 1;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'modules_minimum_days_check'
  ) then
    alter table public.modules
    add constraint modules_minimum_days_check check (minimum_days >= 1);
  end if;
end $$;

alter table public.module_tasks
add column if not exists instructions text;

alter table public.module_tasks
add column if not exists minimum_feedback_characters integer not null default 0;

alter table public.module_tasks
add column if not exists is_active boolean not null default true;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'module_tasks_minimum_feedback_characters_check'
  ) then
    alter table public.module_tasks
    add constraint module_tasks_minimum_feedback_characters_check check (minimum_feedback_characters >= 0);
  end if;
end $$;

alter table public.user_task_progress
add column if not exists module_id uuid references public.modules(id) on delete cascade;

update public.user_task_progress as user_task_progress
set module_id = module_tasks.module_id
from public.module_tasks as module_tasks
where user_task_progress.task_id = module_tasks.id
  and user_task_progress.module_id is null;

alter table public.user_task_progress
alter column module_id set not null;

alter table public.user_task_progress
add column if not exists feedback text;

alter table public.user_task_progress
add column if not exists feedback_character_count integer not null default 0;

alter table public.user_task_progress
add column if not exists xp_earned integer not null default 0;

alter table public.user_task_progress
add column if not exists progress_date date not null default current_date;

alter table public.user_task_progress
add column if not exists updated_at timestamptz not null default now();

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'user_task_progress_feedback_character_count_check'
  ) then
    alter table public.user_task_progress
    add constraint user_task_progress_feedback_character_count_check check (feedback_character_count >= 0);
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'user_task_progress_xp_earned_check'
  ) then
    alter table public.user_task_progress
    add constraint user_task_progress_xp_earned_check check (xp_earned >= 0);
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'user_task_progress_user_task_unique'
  ) then
    alter table public.user_task_progress
    add constraint user_task_progress_user_task_unique unique (user_id, task_id);
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'user_task_progress_user_module_date_unique'
  ) then
    alter table public.user_task_progress
    add constraint user_task_progress_user_module_date_unique unique (user_id, module_id, progress_date);
  end if;
end $$;

-- ==================================================
-- New training tables
-- ==================================================

create table if not exists public.task_reflection_questions (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.module_tasks(id) on delete cascade,
  question text not null,
  placeholder text,
  minimum_characters integer not null default 0,
  maximum_characters integer,
  reflection_type text not null default 'custom',
  order_index integer not null default 0,
  is_required boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint task_reflection_questions_minimum_characters_check check (minimum_characters >= 0),
  constraint task_reflection_questions_maximum_characters_check check (
    maximum_characters is null or maximum_characters >= minimum_characters
  ),
  constraint task_reflection_questions_reflection_type_check check (
    reflection_type in ('feeling_before', 'feeling_after', 'learning', 'fear', 'gratitude', 'custom')
  ),
  constraint task_reflection_questions_task_order_unique unique (task_id, order_index)
);

create table if not exists public.user_task_reflection_answers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  module_id uuid not null references public.modules(id) on delete cascade,
  task_id uuid not null references public.module_tasks(id) on delete cascade,
  question_id uuid not null references public.task_reflection_questions(id) on delete cascade,
  answer text not null,
  character_count integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint user_task_reflection_answers_character_count_check check (character_count >= 0),
  constraint user_task_reflection_answers_user_question_unique unique (user_id, question_id)
);

create table if not exists public.module_unlock_rules (
  id uuid primary key default gen_random_uuid(),
  module_id uuid not null references public.modules(id) on delete cascade,
  required_previous_module_id uuid references public.modules(id) on delete set null,
  requires_subscription boolean not null default true,
  required_minimum_days integer not null default 1,
  required_tasks_completed integer not null default 0,
  required_reflections_completed integer not null default 0,
  required_level integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint module_unlock_rules_module_unique unique (module_id),
  constraint module_unlock_rules_required_minimum_days_check check (required_minimum_days >= 0),
  constraint module_unlock_rules_required_tasks_completed_check check (required_tasks_completed >= 0),
  constraint module_unlock_rules_required_reflections_completed_check check (required_reflections_completed >= 0),
  constraint module_unlock_rules_required_level_check check (required_level >= 1)
);

create table if not exists public.user_xp_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  module_id uuid references public.modules(id) on delete set null,
  task_id uuid references public.module_tasks(id) on delete set null,
  badge_id uuid references public.badges(id) on delete set null,
  xp integer not null,
  reason text not null,
  created_at timestamptz not null default now(),
  constraint user_xp_events_xp_check check (xp <> 0),
  constraint user_xp_events_reason_check check (
    reason in (
      'task_completed',
      'reflection_completed',
      'badge_unlocked',
      'streak_bonus',
      'module_completed',
      'manual_adjustment'
    )
  )
);

-- ==================================================
-- Triggers
-- ==================================================

drop trigger if exists set_user_task_progress_updated_at on public.user_task_progress;
create trigger set_user_task_progress_updated_at
before update on public.user_task_progress
for each row execute function public.set_updated_at();

drop trigger if exists set_task_reflection_questions_updated_at on public.task_reflection_questions;
create trigger set_task_reflection_questions_updated_at
before update on public.task_reflection_questions
for each row execute function public.set_updated_at();

drop trigger if exists set_user_task_reflection_answers_updated_at on public.user_task_reflection_answers;
create trigger set_user_task_reflection_answers_updated_at
before update on public.user_task_reflection_answers
for each row execute function public.set_updated_at();

drop trigger if exists set_module_unlock_rules_updated_at on public.module_unlock_rules;
create trigger set_module_unlock_rules_updated_at
before update on public.module_unlock_rules
for each row execute function public.set_updated_at();

-- ==================================================
-- Indexes
-- ==================================================

create index if not exists module_tasks_module_day_order_idx
on public.module_tasks (module_id, day, order_index);

create index if not exists task_reflection_questions_task_order_idx
on public.task_reflection_questions (task_id, order_index);

create index if not exists user_task_progress_user_module_date_idx
on public.user_task_progress (user_id, module_id, progress_date);

create index if not exists user_task_progress_user_task_idx
on public.user_task_progress (user_id, task_id);

create index if not exists user_task_reflection_answers_user_task_idx
on public.user_task_reflection_answers (user_id, task_id);

create index if not exists user_xp_events_user_created_at_idx
on public.user_xp_events (user_id, created_at);

create index if not exists module_unlock_rules_module_idx
on public.module_unlock_rules (module_id);

-- ==================================================
-- RLS and grants
-- ==================================================

alter table public.task_reflection_questions enable row level security;
alter table public.module_unlock_rules enable row level security;
alter table public.user_task_reflection_answers enable row level security;
alter table public.user_xp_events enable row level security;

grant select on public.task_reflection_questions to anon, authenticated;
grant select on public.module_unlock_rules to anon, authenticated;

grant select, insert, update on public.user_task_reflection_answers to authenticated;
grant select, insert on public.user_xp_events to authenticated;

drop policy if exists "Task reflection questions are publicly readable" on public.task_reflection_questions;
create policy "Task reflection questions are publicly readable"
on public.task_reflection_questions for select
to anon, authenticated
using (true);

drop policy if exists "Module unlock rules are publicly readable" on public.module_unlock_rules;
create policy "Module unlock rules are publicly readable"
on public.module_unlock_rules for select
to anon, authenticated
using (true);

drop policy if exists "Task reflection answers are readable by owner" on public.user_task_reflection_answers;
create policy "Task reflection answers are readable by owner"
on public.user_task_reflection_answers for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "Task reflection answers are insertable by owner" on public.user_task_reflection_answers;
create policy "Task reflection answers are insertable by owner"
on public.user_task_reflection_answers for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Task reflection answers are updatable by owner" on public.user_task_reflection_answers;
create policy "Task reflection answers are updatable by owner"
on public.user_task_reflection_answers for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "XP events are readable by owner" on public.user_xp_events;
create policy "XP events are readable by owner"
on public.user_xp_events for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "XP events are insertable by owner" on public.user_xp_events;
create policy "XP events are insertable by owner"
on public.user_xp_events for insert
to authenticated
with check (auth.uid() = user_id);

-- ==================================================
-- Seed/update
-- ==================================================

update public.modules
set minimum_days = 7
where title = 'Rompiendo la Barrera Social';

update public.module_tasks
set
  instructions = case day
    when 1 then 'Observa con calma tus patrones de evitación social durante el día. No necesitas actuar todavía: identifica tres momentos concretos, escribe qué ocurrió y qué impulso tuviste.'
    when 2 then 'Elige una interacción sencilla y saluda de forma clara, con voz audible y contacto visual breve. Manténlo natural, sin buscar una reacción perfecta.'
    when 3 then 'Haz una pregunta breve y contextual a alguien fuera de tu círculo habitual. La meta es iniciar acción, no sostener una conversación larga.'
    when 4 then 'Permite que una conversación dure al menos treinta segundos. Escucha, responde con calma y evita cerrar la interacción demasiado rápido.'
    when 5 then 'Expresa una opinión simple de manera directa y tranquila. Evita justificarte en exceso; practica sostener tu punto con sobriedad.'
    when 6 then 'Toma una pequeña iniciativa social: propón, pregunta o abre una interacción que normalmente esperarías que iniciara alguien más.'
    when 7 then 'Integra lo aprendido repitiendo la acción que más resistencia te generó. Observa el contraste entre anticipación, acción y resultado real.'
    else coalesce(instructions, description)
  end,
  minimum_feedback_characters = 0
where module_id = (
  select id from public.modules where title = 'Rompiendo la Barrera Social' limit 1
);

insert into public.task_reflection_questions (
  task_id,
  question,
  minimum_characters,
  reflection_type,
  order_index,
  is_required
)
select
  module_tasks.id,
  reflection.question,
  reflection.minimum_characters,
  reflection.reflection_type,
  reflection.order_index,
  true
from public.module_tasks
cross join (
  values
    ('¿Qué sentiste antes de hacer esta misión?', 0, 'feeling_before', 1),
    ('¿Qué sentiste después de hacerla?', 50, 'feeling_after', 2),
    ('¿Qué aprendiste hoy sobre ti?', 100, 'learning', 3)
) as reflection(question, minimum_characters, reflection_type, order_index)
where module_tasks.module_id = (
  select id from public.modules where title = 'Rompiendo la Barrera Social' limit 1
)
on conflict (task_id, order_index) do update set
  question = excluded.question,
  minimum_characters = excluded.minimum_characters,
  reflection_type = excluded.reflection_type,
  is_required = excluded.is_required,
  updated_at = now();

insert into public.module_unlock_rules (
  module_id,
  required_previous_module_id,
  requires_subscription,
  required_minimum_days,
  required_tasks_completed,
  required_reflections_completed,
  required_level
)
select
  modules.id,
  null,
  false,
  0,
  0,
  0,
  1
from public.modules
where modules.title = 'Rompiendo la Barrera Social'
on conflict (module_id) do update set
  required_previous_module_id = excluded.required_previous_module_id,
  requires_subscription = excluded.requires_subscription,
  required_minimum_days = excluded.required_minimum_days,
  required_tasks_completed = excluded.required_tasks_completed,
  required_reflections_completed = excluded.required_reflections_completed,
  required_level = excluded.required_level,
  updated_at = now();

insert into public.module_unlock_rules (
  module_id,
  required_previous_module_id,
  requires_subscription,
  required_minimum_days,
  required_tasks_completed,
  required_reflections_completed,
  required_level
)
select
  module_2.id,
  module_1.id,
  true,
  7,
  7,
  21,
  1
from public.modules as module_2
cross join public.modules as module_1
where module_2.title = 'Presencia y Lenguaje Corporal'
  and module_1.title = 'Rompiendo la Barrera Social'
on conflict (module_id) do update set
  required_previous_module_id = excluded.required_previous_module_id,
  requires_subscription = excluded.requires_subscription,
  required_minimum_days = excluded.required_minimum_days,
  required_tasks_completed = excluded.required_tasks_completed,
  required_reflections_completed = excluded.required_reflections_completed,
  required_level = excluded.required_level,
  updated_at = now();
