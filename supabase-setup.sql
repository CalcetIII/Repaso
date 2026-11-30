create table if not exists public.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  username text not null unique check (username ~ '^[A-Za-z0-9_]{3,20}$'),
  best_score integer not null default 0 check (best_score between 0 and 1750),
  updated_at timestamptz not null default now()
);

create unique index if not exists profiles_username_case_insensitive_idx
  on public.profiles (lower(username));

alter table public.profiles enable row level security;

drop policy if exists "Public can read leaderboard profiles" on public.profiles;
create policy "Public can read leaderboard profiles"
  on public.profiles for select
  to anon, authenticated
  using (true);

revoke all on public.profiles from anon, authenticated;
grant select (username, best_score, updated_at) on public.profiles to anon;
grant select (user_id, username, best_score, updated_at) on public.profiles to authenticated;

create or replace function public.create_profile(p_username text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Sign in is required';
  end if;
  if p_username is null or p_username !~ '^[A-Za-z0-9_]{3,20}$' then
    raise exception 'Username must be 3-20 letters, numbers, or underscores';
  end if;

  insert into public.profiles (user_id, username)
  values (auth.uid(), p_username);
end;
$$;

create or replace function public.save_best_score(p_score integer)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  saved_score integer;
begin
  if auth.uid() is null then
    raise exception 'Sign in is required';
  end if;
  if p_score is null or p_score < 0 or p_score > 1750 then
    raise exception 'Score is outside the permitted range';
  end if;

  update public.profiles
  set best_score = greatest(best_score, p_score),
      updated_at = case when p_score > best_score then now() else updated_at end
  where user_id = auth.uid()
  returning best_score into saved_score;

  if saved_score is null then
    raise exception 'Create a profile before saving a score';
  end if;
  return saved_score;
end;
$$;

revoke all on function public.create_profile(text) from public, anon, authenticated;
revoke all on function public.save_best_score(integer) from public, anon, authenticated;
grant execute on function public.create_profile(text) to authenticated;
grant execute on function public.save_best_score(integer) to authenticated;
