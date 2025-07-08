-- Verification script to run after setup
-- This checks if tables and policies were created correctly

-- Check if tables exist
select 
  schemaname,
  tablename,
  tableowner
from pg_tables 
where schemaname = 'public' and tablename in ('profiles', 'api_logs');

-- Check if RLS is enabled
select 
  schemaname,
  tablename,
  rowsecurity
from pg_tables 
where schemaname = 'public' and tablename in ('profiles', 'api_logs');

-- Check if policies exist
select 
  schemaname,
  tablename,
  policyname
from pg_policies 
where schemaname = 'public' and tablename in ('profiles', 'api_logs');

-- Check if functions exist
select 
  routine_name,
  routine_type
from information_schema.routines 
where routine_schema = 'public' and routine_name in ('handle_new_user', 'handle_updated_at');

-- Check if triggers exist
select 
  trigger_name,
  event_object_table
from information_schema.triggers 
where event_object_schema = 'public' and trigger_name in ('on_auth_user_created', 'profiles_updated_at');

-- Test basic table structure
\d public.profiles;
\d public.api_logs;
