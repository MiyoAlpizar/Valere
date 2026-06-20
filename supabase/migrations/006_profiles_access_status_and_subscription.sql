alter table public.profiles
add column if not exists access_status text not null default 'guest',
add column if not exists trial_started_at timestamptz null,
add column if not exists trial_ends_at timestamptz null,
add column if not exists apple_original_transaction_id text null,
add column if not exists apple_latest_transaction_id text null,
add column if not exists apple_product_id text null,
add column if not exists subscription_synced_at timestamptz null;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'profiles_access_status_check'
      and conrelid = 'public.profiles'::regclass
  ) then
    alter table public.profiles
    add constraint profiles_access_status_check
    check (access_status in ('guest', 'trial', 'active', 'expired', 'cancelled'));
  end if;
end $$;
