-- FBA Hub: run once in Supabase > SQL Editor.
-- One row of records per login. Nobody can read or change a row that is not theirs,
-- and visitors who are not signed in have no access at all.

create table public.hub (
  user_id uuid primary key default auth.uid() references auth.users (id),
  data jsonb not null,
  version integer not null default 1
);

alter table public.hub enable row level security;

revoke all on public.hub from public, anon, authenticated;
grant select on public.hub to authenticated;
grant insert (data, version), update (data, version) on public.hub to authenticated;

create policy "read own records" on public.hub for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "add own records" on public.hub for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "change own records" on public.hub for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
