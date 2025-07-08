-- Diagnostic script to check your Supabase environment
-- Run this to understand the current state

-- Check what schema we're in
SELECT current_schema();

-- Check if public schema exists
SELECT schema_name FROM information_schema.schemata WHERE schema_name = 'public';

-- Check existing tables in public schema
SELECT table_name, table_type 
FROM information_schema.tables 
WHERE table_schema = 'public';

-- Check if auth schema exists and if users table is there
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'auth' AND table_name = 'users';

-- Check current user and permissions
SELECT current_user;
SELECT session_user;

-- Check if we can create tables
SELECT has_schema_privilege('public', 'CREATE') as can_create_in_public;

-- Check available extensions
SELECT extname FROM pg_extension WHERE extname IN ('uuid-ossp', 'pgcrypto');

-- Show any existing profiles-related objects
SELECT table_name, column_name, data_type 
FROM information_schema.columns 
WHERE table_schema = 'public' AND table_name = 'profiles';

SELECT routine_name, routine_type
FROM information_schema.routines 
WHERE routine_schema = 'public' AND routine_name LIKE '%profile%';

-- Check for any policies
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual
FROM pg_policies 
WHERE schemaname = 'public' AND tablename = 'profiles';
