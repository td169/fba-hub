-- FBA Hub: run once in Supabase > SQL Editor, AFTER two-step sign-in is on (Home > Two-step sign-in).
-- The database then refuses every read and change unless the sign-in also used the code from your phone.
drop policy if exists "two-step sign-in required" on public.hub;
create policy "two-step sign-in required" on public.hub
  as restrictive for all to authenticated
  using ((select auth.jwt() ->> 'aal') = 'aal2')
  with check ((select auth.jwt() ->> 'aal') = 'aal2');
