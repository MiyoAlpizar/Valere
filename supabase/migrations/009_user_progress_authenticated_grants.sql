grant usage on schema public to authenticated;

grant select, update on table public.profiles to authenticated;
grant select, insert, update on table public.user_task_progress to authenticated;
grant select, insert, update on table public.user_module_progress to authenticated;
grant select, insert, update on table public.user_task_reflection_answers to authenticated;
grant select, insert on table public.user_xp_events to authenticated;
grant select on table public.badges to authenticated;
grant select, insert on table public.user_badges to authenticated;

alter table public.user_task_progress enable row level security;
alter table public.user_module_progress enable row level security;
alter table public.user_task_reflection_answers enable row level security;
alter table public.user_xp_events enable row level security;
alter table public.user_badges enable row level security;

drop policy if exists "User task progress is readable by owner" on public.user_task_progress;
create policy "User task progress is readable by owner"
on public.user_task_progress for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "User task progress is insertable by owner" on public.user_task_progress;
create policy "User task progress is insertable by owner"
on public.user_task_progress for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "User task progress is updatable by owner" on public.user_task_progress;
create policy "User task progress is updatable by owner"
on public.user_task_progress for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "User module progress is readable by owner" on public.user_module_progress;
create policy "User module progress is readable by owner"
on public.user_module_progress for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "User module progress is insertable by owner" on public.user_module_progress;
create policy "User module progress is insertable by owner"
on public.user_module_progress for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "User module progress is updatable by owner" on public.user_module_progress;
create policy "User module progress is updatable by owner"
on public.user_module_progress for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "User badges are readable by owner" on public.user_badges;
create policy "User badges are readable by owner"
on public.user_badges for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "User badges are insertable by owner" on public.user_badges;
create policy "User badges are insertable by owner"
on public.user_badges for insert
to authenticated
with check (auth.uid() = user_id);
