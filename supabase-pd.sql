-- FBA Hub: shares the Need to buy list with the deal bot. "Share PD list.command" copies this with the bot's
-- fingerprint filled in. Paste it into Supabase > SQL Editor and press Run. Running it again is safe.
--
-- The website and the bot only share this one small table. Orders, costs and bank records are not in it, and the
-- bot's key opens nothing else. Only the key's fingerprint is kept here. The key cannot be worked out from it.
do $$ begin
  if (select count(*) from public.hub) <> 1 then raise exception 'Expected one set of records in the hub. Nothing was changed.'; end if;
  if 'FINGERPRINT' !~ '^[0-9a-f]{64}$' then raise exception 'Open "Share PD list.command" and paste what it copies.'; end if;
end $$;

create table if not exists public.pd (
  user_id uuid primary key references auth.users (id),
  items jsonb check (jsonb_typeof(items) = 'array' and octet_length(items::text) < 300000),
  results jsonb check (jsonb_typeof(results) = 'object' and octet_length(results::text) < 300000)
);
alter table public.pd enable row level security;

-- the website may read its own row and change the list. Only the bot can change the results
revoke all on public.pd from public, anon, authenticated;
grant select, update (items) on public.pd to authenticated;
do $$ begin
  if not exists (select from pg_policies where schemaname = 'public' and tablename = 'pd' and policyname = 'read own list') then
    create policy "read own list" on public.pd for select to authenticated using ((select auth.uid()) = user_id);
  end if;
  if not exists (select from pg_policies where schemaname = 'public' and tablename = 'pd' and policyname = 'change own list') then
    create policy "change own list" on public.pd for update to authenticated
      using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
  end if;
  -- the phone code is needed here too, when the records need it
  if exists (select from pg_policies where schemaname = 'public' and tablename = 'hub' and policyname = 'two-step sign-in required')
    and not exists (select from pg_policies where schemaname = 'public' and tablename = 'pd' and policyname = 'two-step sign-in required') then
    create policy "two-step sign-in required" on public.pd as restrictive for all to authenticated
      using ((select auth.jwt() ->> 'aal') = 'aal2') with check ((select auth.jwt() ->> 'aal') = 'aal2');
  end if;
end $$;

-- kept in a schema the website cannot reach at all
create schema if not exists private;
create table if not exists private.pd_key (
  user_id uuid primary key references public.pd (user_id),
  fingerprint text not null unique
);
alter table private.pd_key enable row level security;
revoke all on private.pd_key from public, anon, authenticated;

insert into public.pd (user_id) select user_id from public.hub on conflict (user_id) do nothing;
insert into private.pd_key (user_id, fingerprint) select user_id, 'FINGERPRINT' from public.hub
  on conflict (user_id) do update set fingerprint = excluded.fingerprint;

-- the only two things the bot's key can do: read the list, and save what it found
create or replace function public.pd_read(bot_key text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare found_user uuid;
begin
  select k.user_id into found_user from private.pd_key k where k.fingerprint = encode(sha256(convert_to(bot_key, 'UTF8')), 'hex');
  if found_user is null then raise exception 'key not accepted'; end if;
  return (select jsonb_build_object('items', p.items) from public.pd p where p.user_id = found_user);
end $$;

create or replace function public.pd_write(bot_key text, new_results jsonb) returns boolean
language plpgsql security definer set search_path = '' as $$
declare found_user uuid;
begin
  select k.user_id into found_user from private.pd_key k where k.fingerprint = encode(sha256(convert_to(bot_key, 'UTF8')), 'hex');
  if found_user is null then raise exception 'key not accepted'; end if;
  if new_results is null then raise exception 'no results'; end if;
  update public.pd p set results = new_results where p.user_id = found_user;
  return found;
end $$;
revoke all on function public.pd_read(text), public.pd_write(text, jsonb) from public, anon, authenticated;
grant execute on function public.pd_read(text), public.pd_write(text, jsonb) to anon;
notify pgrst, 'reload schema';
