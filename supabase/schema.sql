-- Valere Supabase schema
-- Compatible with Supabase/PostgreSQL.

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
-- Tables
-- ==================================================

create table if not exists public.profiles (
  id uuid primary key,
  email text not null,
  display_name text,
  avatar_url text,
  current_xp integer not null default 0 check (current_xp >= 0),
  current_level integer not null default 1 check (current_level >= 1),
  current_streak integer not null default 0 check (current_streak >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_email_unique unique (email)
);

create table if not exists public.modules (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  subtitle text,
  description text,
  order_index integer not null check (order_index >= 0),
  is_active boolean not null default true,
  required_level integer not null default 1 check (required_level >= 1),
  minimum_days integer not null default 1 check (minimum_days >= 1),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint modules_title_unique unique (title),
  constraint modules_order_index_unique unique (order_index)
);

create table if not exists public.module_lessons (
  id uuid primary key default gen_random_uuid(),
  module_id uuid not null references public.modules(id) on delete cascade,
  title text not null,
  content text not null,
  order_index integer not null check (order_index >= 0),
  lesson_type text not null default 'text',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint module_lessons_lesson_type_check check (lesson_type in ('text', 'video', 'audio', 'exercise')),
  constraint module_lessons_module_order_unique unique (module_id, order_index)
);

create table if not exists public.module_tasks (
  id uuid primary key default gen_random_uuid(),
  module_id uuid not null references public.modules(id) on delete cascade,
  day integer not null check (day between 1 and 31),
  title text not null,
  description text not null,
  xp_reward integer not null default 0 check (xp_reward >= 0),
  order_index integer not null check (order_index >= 0),
  is_required boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint module_tasks_module_day_order_unique unique (module_id, day, order_index)
);

create table if not exists public.reflection_questions (
  id uuid primary key default gen_random_uuid(),
  module_id uuid not null references public.modules(id) on delete cascade,
  day integer not null check (day between 1 and 31),
  question text not null,
  order_index integer not null check (order_index >= 0),
  is_required boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint reflection_questions_module_day_order_unique unique (module_id, day, order_index)
);

create table if not exists public.user_module_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  module_id uuid not null references public.modules(id) on delete cascade,
  status text not null default 'locked',
  started_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint user_module_progress_status_check check (status in ('locked', 'unlocked', 'in_progress', 'completed')),
  constraint user_module_progress_user_module_unique unique (user_id, module_id),
  constraint user_module_progress_completed_at_check check (
    status <> 'completed' or completed_at is not null
  )
);

create table if not exists public.user_task_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  module_id uuid not null references public.modules(id) on delete cascade,
  task_id uuid not null references public.module_tasks(id) on delete cascade,
  status text not null default 'locked',
  progress_date date not null default current_date,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint user_task_progress_status_check check (status in ('locked', 'unlocked', 'in_progress', 'completed')),
  constraint user_task_progress_user_task_unique unique (user_id, task_id),
  constraint user_task_progress_user_module_date_unique unique (user_id, module_id, progress_date),
  constraint user_task_progress_completed_at_check check (
    status <> 'completed' or completed_at is not null
  )
);

alter table public.modules
add column if not exists minimum_days integer not null default 1 check (minimum_days >= 1);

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
add column if not exists progress_date date not null default current_date;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'user_task_progress_user_module_date_unique'
  ) then
    alter table public.user_task_progress
    add constraint user_task_progress_user_module_date_unique unique (user_id, module_id, progress_date);
  end if;
end $$;

create table if not exists public.user_reflections (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  module_id uuid not null references public.modules(id) on delete cascade,
  task_day integer not null check (task_day between 1 and 31),
  question_id uuid not null references public.reflection_questions(id) on delete cascade,
  answer text not null,
  created_at timestamptz not null default now(),
  constraint user_reflections_user_question_unique unique (user_id, question_id)
);

create table if not exists public.badges (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null,
  icon_name text not null,
  unlock_condition text not null,
  xp_reward integer not null default 0 check (xp_reward >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint badges_title_unique unique (title)
);

create table if not exists public.user_badges (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  badge_id uuid not null references public.badges(id) on delete cascade,
  unlocked_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  constraint user_badges_user_badge_unique unique (user_id, badge_id)
);

create table if not exists public.levels (
  id uuid primary key default gen_random_uuid(),
  level_number integer not null check (level_number >= 1),
  title text not null,
  min_xp integer not null check (min_xp >= 0),
  max_xp integer check (max_xp is null or max_xp >= min_xp),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint levels_level_number_unique unique (level_number),
  constraint levels_title_unique unique (title)
);

-- ==================================================
-- Updated-at triggers
-- ==================================================

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists set_modules_updated_at on public.modules;
create trigger set_modules_updated_at
before update on public.modules
for each row execute function public.set_updated_at();

drop trigger if exists set_module_lessons_updated_at on public.module_lessons;
create trigger set_module_lessons_updated_at
before update on public.module_lessons
for each row execute function public.set_updated_at();

drop trigger if exists set_module_tasks_updated_at on public.module_tasks;
create trigger set_module_tasks_updated_at
before update on public.module_tasks
for each row execute function public.set_updated_at();

drop trigger if exists set_reflection_questions_updated_at on public.reflection_questions;
create trigger set_reflection_questions_updated_at
before update on public.reflection_questions
for each row execute function public.set_updated_at();

drop trigger if exists set_user_module_progress_updated_at on public.user_module_progress;
create trigger set_user_module_progress_updated_at
before update on public.user_module_progress
for each row execute function public.set_updated_at();

drop trigger if exists set_user_task_progress_updated_at on public.user_task_progress;
create trigger set_user_task_progress_updated_at
before update on public.user_task_progress
for each row execute function public.set_updated_at();

drop trigger if exists set_badges_updated_at on public.badges;
create trigger set_badges_updated_at
before update on public.badges
for each row execute function public.set_updated_at();

drop trigger if exists set_levels_updated_at on public.levels;
create trigger set_levels_updated_at
before update on public.levels
for each row execute function public.set_updated_at();

-- ==================================================
-- Indexes
-- ==================================================

create index if not exists profiles_email_idx on public.profiles (email);

create index if not exists modules_is_active_order_idx on public.modules (is_active, order_index);
create index if not exists modules_required_level_idx on public.modules (required_level);

create index if not exists module_lessons_module_order_idx on public.module_lessons (module_id, order_index);

create index if not exists module_tasks_module_day_order_idx on public.module_tasks (module_id, day, order_index);

create index if not exists reflection_questions_module_day_order_idx on public.reflection_questions (module_id, day, order_index);

create index if not exists user_module_progress_user_idx on public.user_module_progress (user_id);
create index if not exists user_module_progress_module_idx on public.user_module_progress (module_id);
create index if not exists user_module_progress_status_idx on public.user_module_progress (status);

create index if not exists user_task_progress_user_idx on public.user_task_progress (user_id);
create index if not exists user_task_progress_task_idx on public.user_task_progress (task_id);
create index if not exists user_task_progress_user_module_date_idx on public.user_task_progress (user_id, module_id, progress_date);
create index if not exists user_task_progress_status_idx on public.user_task_progress (status);

create index if not exists user_reflections_user_idx on public.user_reflections (user_id);
create index if not exists user_reflections_module_day_idx on public.user_reflections (module_id, task_day);
create index if not exists user_reflections_question_idx on public.user_reflections (question_id);

create index if not exists user_badges_user_idx on public.user_badges (user_id);
create index if not exists user_badges_badge_idx on public.user_badges (badge_id);

create index if not exists levels_xp_range_idx on public.levels (min_xp, max_xp);

-- ==================================================
-- Row Level Security
-- ==================================================

alter table public.profiles enable row level security;
alter table public.user_module_progress enable row level security;
alter table public.user_task_progress enable row level security;
alter table public.user_reflections enable row level security;
alter table public.user_badges enable row level security;

-- Content/catalog tables are readable by authenticated users.
alter table public.modules enable row level security;
alter table public.module_lessons enable row level security;
alter table public.module_tasks enable row level security;
alter table public.reflection_questions enable row level security;
alter table public.badges enable row level security;
alter table public.levels enable row level security;

drop policy if exists "Profiles are readable by owner" on public.profiles;
create policy "Profiles are readable by owner"
on public.profiles for select
using (auth.uid() = id);

drop policy if exists "Profiles are insertable by owner" on public.profiles;
create policy "Profiles are insertable by owner"
on public.profiles for insert
with check (auth.uid() = id);

drop policy if exists "Profiles are updatable by owner" on public.profiles;
create policy "Profiles are updatable by owner"
on public.profiles for update
using (auth.uid() = id)
with check (auth.uid() = id);

drop policy if exists "Modules are readable by authenticated users" on public.modules;
create policy "Modules are readable by authenticated users"
on public.modules for select
to authenticated
using (is_active = true);

drop policy if exists "Module lessons are readable by authenticated users" on public.module_lessons;
create policy "Module lessons are readable by authenticated users"
on public.module_lessons for select
to authenticated
using (
  exists (
    select 1
    from public.modules
    where modules.id = module_lessons.module_id
      and modules.is_active = true
  )
);

drop policy if exists "Module tasks are readable by authenticated users" on public.module_tasks;
create policy "Module tasks are readable by authenticated users"
on public.module_tasks for select
to authenticated
using (
  exists (
    select 1
    from public.modules
    where modules.id = module_tasks.module_id
      and modules.is_active = true
  )
);

drop policy if exists "Reflection questions are readable by authenticated users" on public.reflection_questions;
create policy "Reflection questions are readable by authenticated users"
on public.reflection_questions for select
to authenticated
using (
  exists (
    select 1
    from public.modules
    where modules.id = reflection_questions.module_id
      and modules.is_active = true
  )
);

drop policy if exists "Badges are readable by authenticated users" on public.badges;
create policy "Badges are readable by authenticated users"
on public.badges for select
to authenticated
using (true);

drop policy if exists "Levels are readable by authenticated users" on public.levels;
create policy "Levels are readable by authenticated users"
on public.levels for select
to authenticated
using (true);

drop policy if exists "User module progress is readable by owner" on public.user_module_progress;
create policy "User module progress is readable by owner"
on public.user_module_progress for select
using (auth.uid() = user_id);

drop policy if exists "User module progress is insertable by owner" on public.user_module_progress;
create policy "User module progress is insertable by owner"
on public.user_module_progress for insert
with check (auth.uid() = user_id);

drop policy if exists "User module progress is updatable by owner" on public.user_module_progress;
create policy "User module progress is updatable by owner"
on public.user_module_progress for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "User task progress is readable by owner" on public.user_task_progress;
create policy "User task progress is readable by owner"
on public.user_task_progress for select
using (auth.uid() = user_id);

drop policy if exists "User task progress is insertable by owner" on public.user_task_progress;
create policy "User task progress is insertable by owner"
on public.user_task_progress for insert
with check (auth.uid() = user_id);

drop policy if exists "User task progress is updatable by owner" on public.user_task_progress;
create policy "User task progress is updatable by owner"
on public.user_task_progress for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "User reflections are readable by owner" on public.user_reflections;
create policy "User reflections are readable by owner"
on public.user_reflections for select
using (auth.uid() = user_id);

drop policy if exists "User reflections are insertable by owner" on public.user_reflections;
create policy "User reflections are insertable by owner"
on public.user_reflections for insert
with check (auth.uid() = user_id);

drop policy if exists "User reflections are updatable by owner" on public.user_reflections;
create policy "User reflections are updatable by owner"
on public.user_reflections for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "User badges are readable by owner" on public.user_badges;
create policy "User badges are readable by owner"
on public.user_badges for select
using (auth.uid() = user_id);

drop policy if exists "User badges are insertable by owner" on public.user_badges;
create policy "User badges are insertable by owner"
on public.user_badges for insert
with check (auth.uid() = user_id);

-- ==================================================
-- Seed data
-- ==================================================

insert into public.modules (
  id,
  title,
  subtitle,
  description,
  order_index,
  is_active,
  required_level,
  minimum_days
) values
(
  '11111111-1111-4111-8111-111111111111',
  'Rompiendo la Barrera Social',
  'Primeras acciones para salir de la inercia social.',
  'Un módulo de 7 días para entrenar presencia, iniciativa y acción social desde ejercicios simples, medibles y realistas.',
  1,
  true,
  1,
  7
),
(
  '22222222-2222-4222-8222-222222222222',
  'Presencia y Lenguaje Corporal',
  'Postura, mirada y energía sin sobreactuar.',
  'Entrenamiento para proyectar seguridad con un lenguaje corporal sobrio, natural y congruente.',
  2,
  true,
  1,
  7
)
on conflict (id) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  description = excluded.description,
  order_index = excluded.order_index,
  is_active = excluded.is_active,
  required_level = excluded.required_level,
  minimum_days = excluded.minimum_days,
  updated_at = now();

insert into public.module_tasks (
  id,
  module_id,
  day,
  title,
  description,
  xp_reward,
  order_index,
  is_required
) values
(
  'a1111111-1111-4111-8111-111111111111',
  '11111111-1111-4111-8111-111111111111',
  1,
  'Observa sin intervenir',
  'Durante el día, identifica tres momentos sociales donde normalmente evitarías actuar. Sólo observa el patrón.',
  20,
  1,
  true
),
(
  'a2222222-2222-4222-8222-222222222222',
  '11111111-1111-4111-8111-111111111111',
  2,
  'Saludo directo',
  'Saluda con claridad a una persona con la que normalmente usarías una señal mínima o evitarías contacto.',
  25,
  1,
  true
),
(
  'a3333333-3333-4333-8333-333333333333',
  '11111111-1111-4111-8111-111111111111',
  3,
  'Pregunta simple',
  'Haz una pregunta breve y natural a alguien fuera de tu círculo habitual.',
  30,
  1,
  true
),
(
  'a4444444-4444-4444-8444-444444444444',
  '11111111-1111-4111-8111-111111111111',
  4,
  'Micro conversación',
  'Mantén una conversación de al menos 30 segundos sin apresurar el cierre.',
  35,
  1,
  true
),
(
  'a5555555-5555-4555-8555-555555555555',
  '11111111-1111-4111-8111-111111111111',
  5,
  'Opinión honesta',
  'Expresa una opinión simple sin justificarte de más ni suavizarla innecesariamente.',
  35,
  1,
  true
),
(
  'a6666666-6666-4666-8666-666666666666',
  '11111111-1111-4111-8111-111111111111',
  6,
  'Iniciativa social',
  'Propón una interacción: invitar, coordinar, sugerir un plan o abrir una conversación.',
  45,
  1,
  true
),
(
  'a7777777-7777-4777-8777-777777777777',
  '11111111-1111-4111-8111-111111111111',
  7,
  'Cierre con intención',
  'Elige una acción social que repetirás la próxima semana y define cuándo la harás.',
  50,
  1,
  true
)
on conflict (id) do update set
  module_id = excluded.module_id,
  day = excluded.day,
  title = excluded.title,
  description = excluded.description,
  xp_reward = excluded.xp_reward,
  order_index = excluded.order_index,
  is_required = excluded.is_required,
  updated_at = now();

insert into public.reflection_questions (
  id,
  module_id,
  day,
  question,
  order_index,
  is_required
) values
(
  'b1111111-1111-4111-8111-111111111111',
  '11111111-1111-4111-8111-111111111111',
  1,
  '¿Qué situación social evitaste hoy y qué emoción apareció antes de evitarla?',
  1,
  true
),
(
  'b2222222-2222-4222-8222-222222222222',
  '11111111-1111-4111-8111-111111111111',
  2,
  '¿Qué cambió cuando saludaste de forma más clara?',
  1,
  true
),
(
  'b3333333-3333-4333-8333-333333333333',
  '11111111-1111-4111-8111-111111111111',
  3,
  '¿Qué aprendiste al hacer una pregunta simple sin buscar una respuesta perfecta?',
  1,
  true
),
(
  'b4444444-4444-4444-8444-444444444444',
  '11111111-1111-4111-8111-111111111111',
  4,
  '¿En qué momento quisiste cerrar la conversación y por qué?',
  1,
  true
),
(
  'b5555555-5555-4555-8555-555555555555',
  '11111111-1111-4111-8111-111111111111',
  5,
  '¿Qué sentiste al expresar una opinión sin justificarla demasiado?',
  1,
  true
),
(
  'b6666666-6666-4666-8666-666666666666',
  '11111111-1111-4111-8111-111111111111',
  6,
  '¿Qué parte de tomar iniciativa te pareció más incómoda?',
  1,
  true
),
(
  'b7777777-7777-4777-8777-777777777777',
  '11111111-1111-4111-8111-111111111111',
  7,
  '¿Qué acción social repetirás y qué señal te dirá que estás progresando?',
  1,
  true
)
on conflict (id) do update set
  module_id = excluded.module_id,
  day = excluded.day,
  question = excluded.question,
  order_index = excluded.order_index,
  is_required = excluded.is_required,
  updated_at = now();

insert into public.levels (
  id,
  level_number,
  title,
  min_xp,
  max_xp
) values
(
  'c1111111-1111-4111-8111-111111111111',
  1,
  'Iniciado',
  0,
  199
),
(
  'c2222222-2222-4222-8222-222222222222',
  2,
  'Disciplinado',
  200,
  499
),
(
  'c3333333-3333-4333-8333-333333333333',
  3,
  'Resiliente',
  500,
  999
),
(
  'c4444444-4444-4444-8444-444444444444',
  4,
  'Maestro',
  1000,
  null
)
on conflict (id) do update set
  level_number = excluded.level_number,
  title = excluded.title,
  min_xp = excluded.min_xp,
  max_xp = excluded.max_xp,
  updated_at = now();

insert into public.badges (
  id,
  title,
  description,
  icon_name,
  unlock_condition,
  xp_reward
) values
(
  'd1111111-1111-4111-8111-111111111111',
  'Primer Paso',
  'Completaste tu primera tarea en Valere.',
  'sparkles',
  'complete_first_task',
  25
)
on conflict (id) do update set
  title = excluded.title,
  description = excluded.description,
  icon_name = excluded.icon_name,
  unlock_condition = excluded.unlock_condition,
  xp_reward = excluded.xp_reward,
  updated_at = now();
