-- Final database setup script for Supabase
-- This version ensures proper table creation with error handling

-- First, drop existing functions and triggers (before dropping tables)
drop trigger if exists on_auth_user_created on auth.users;
drop trigger if exists profiles_updated_at on public.profiles;
drop function if exists public.handle_new_user();
drop function if exists public.handle_updated_at();

-- Then drop existing tables if they exist to start fresh
drop table if exists public.api_logs cascade;
drop table if exists public.profiles cascade;

-- Create profiles table
create table public.profiles (
  id uuid references auth.users on delete cascade primary key,
  email text unique not null,
  full_name text,
  role text check (role in ('admin', 'client')) not null default 'client',
  mintsoft_api_key text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Create API logs table for tracking
create table public.api_logs (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  endpoint text not null,
  method text not null,
  status_code integer not null,
  response_time_ms integer not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS on tables
alter table public.profiles enable row level security;
alter table public.api_logs enable row level security;

-- Create simple RLS policies (avoiding recursion)

-- Profiles table policies
create policy "Enable read access for users to their own profile" on public.profiles
  for select using (auth.uid() = id);

create policy "Enable insert access for users to their own profile" on public.profiles
  for insert with check (auth.uid() = id);

create policy "Enable update access for users to their own profile" on public.profiles
  for update using (auth.uid() = id);

create policy "Enable delete access for users to their own profile" on public.profiles
  for delete using (auth.uid() = id);

-- API logs table policies
create policy "Enable read access for users to their own API logs" on public.api_logs
  for select using (auth.uid() = user_id);

create policy "Enable insert access for users to their own API logs" on public.api_logs
  for insert with check (auth.uid() = user_id);

-- Create function to automatically create profile on user signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, role)
  values (new.id, new.email, 'client');
  return new;
end;
$$ language plpgsql security definer;

-- Create trigger to call the function on user creation
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Create function to update updated_at timestamp
create or replace function public.handle_updated_at()
returns trigger as $$
begin
  new.updated_at = timezone('utc'::text, now());
  return new;
end;
$$ language plpgsql;

-- Create trigger for updated_at on profiles
create trigger profiles_updated_at
  before update on public.profiles
  for each row execute procedure public.handle_updated_at();

-- Grant necessary permissions
grant usage on schema public to anon, authenticated;
grant all on public.profiles to anon, authenticated;
grant all on public.api_logs to anon, authenticated;

-- Create admin policies (for service role access)
create policy "Admin full access to profiles" on public.profiles
  for all using (
    current_setting('request.jwt.claims', true)::json->>'role' = 'service_role'
  );

create policy "Admin full access to api_logs" on public.api_logs
  for all using (
    current_setting('request.jwt.claims', true)::json->>'role' = 'service_role'
  );

-- Success message
select 'Database setup completed successfully!' as message;
