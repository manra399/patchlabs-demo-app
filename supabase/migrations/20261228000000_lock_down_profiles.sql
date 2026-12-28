-- Security fix for public.profiles.
--
-- The init migration created "Profiles are viewable by everyone" (USING (true)),
-- which let any visitor holding the public anon key read every user's full name,
-- email and phone number. This migration removes that policy and tightens access.
-- The init migration is already applied, so this change lives in its own file.

-- 1. Remove the public read policy.
DROP POLICY IF EXISTS "Profiles are viewable by everyone" ON public.profiles;

-- 2. Signed-in users may read only their own profile row.
DROP POLICY IF EXISTS "Users see own profile" ON public.profiles;
CREATE POLICY "Users see own profile" ON public.profiles
  FOR SELECT TO authenticated
  USING (auth.uid() = user_id);

-- 3. Update: only your own row, and the row must still belong to you afterwards
--    (stops a user from reassigning a profile row to another account).
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- 4. Insert: only signed-in users, only for themselves.
DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;
CREATE POLICY "Users can insert own profile" ON public.profiles
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);

-- 5. Table privileges (defence in depth on top of RLS).
--    Anonymous visitors get no access at all.
REVOKE ALL ON public.profiles FROM anon;
--    Signed-in users may change only the fields the app edits. The email
--    column stays read-only for them, so a user cannot rewrite the contact
--    address stored on their profile.
REVOKE UPDATE ON public.profiles FROM authenticated;
GRANT UPDATE (full_name, phone) ON public.profiles TO authenticated;

-- 6. Bookings: anonymous visitors get no access; signed-in users keep the
--    existing own-row policies from the init migration.
REVOKE ALL ON public.bookings FROM anon;
