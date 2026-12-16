-- Fix: adding a family profile failed with "new row violates row-level security policy".
-- The app inserts and reads the new row back in one statement (insert ... returning).
-- The SELECT policy called can_view_member(id), a STABLE function that cannot see a row
-- being inserted in the same statement, so the read-back was refused.
-- The extra conditions repeat member_role()'s own 'manage' rules inline, so nobody
-- gains access they did not already have.
drop policy if exists "view shared profiles" on public.members;
create policy "view shared profiles" on public.members for select using (
  public.can_view_member(id)
  or user_id = auth.uid()
  or (user_id is null and owner = auth.uid())
);
