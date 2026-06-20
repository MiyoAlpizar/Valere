create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (
    id,
    email,
    display_name,
    current_xp,
    current_level,
    current_streak,
    access_status,
    trial_started_at,
    trial_ends_at
  )
  values (
    new.id,
    new.email,
    nullif(new.raw_user_meta_data ->> 'display_name', ''),
    0,
    1,
    0,
    'trial',
    now(),
    now() + interval '7 days'
  )
  on conflict (id) do update
  set
    email = excluded.email,
    display_name = coalesce(public.profiles.display_name, excluded.display_name),
    access_status = case
      when public.profiles.access_status = 'guest' then excluded.access_status
      else public.profiles.access_status
    end,
    trial_started_at = coalesce(public.profiles.trial_started_at, excluded.trial_started_at),
    trial_ends_at = coalesce(public.profiles.trial_ends_at, excluded.trial_ends_at);

  return new;
end;
$$;

drop trigger if exists on_auth_user_created_create_profile on auth.users;

create trigger on_auth_user_created_create_profile
after insert on auth.users
for each row execute function public.handle_new_auth_user();
