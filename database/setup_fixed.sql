-- Simplified setup script for Supabase
-- This version avoids permission issues with auth.users table

-- Create profiles table
create table if not exists public.profiles (
  id uuid references auth.users on delete cascade primary key,
  email text unique not null,
  full_name text,
  role text check (role in ('admin', 'client')) not null default 'client',
  mintsoft_api_key text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Create API logs table for tracking
create table if not exists public.api_logs (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  endpoint text not null,
  method text not null,
  status_code integer not null,
  response_time_ms integer not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS on our tables
alter table public.profiles enable row level security;
alter table public.api_logs enable row level security;

-- Drop existing policies if they exist (to avoid conflicts)
drop policy if exists "Public profiles are viewable by owner" on profiles;
drop policy if exists "Users can insert their own profile" on profiles;
drop policy if exists "Users can update their own profile" on profiles;
drop policy if exists "Admins can view all profiles" on profiles;
drop policy if exists "Admins can insert any profile" on profiles;
drop policy if exists "Admins can update any profile" on profiles;
drop policy if exists "Admins can delete any profile" on profiles;

drop policy if exists "Users can view their own API logs" on api_logs;
drop policy if exists "Users can insert their own API logs" on api_logs;
drop policy if exists "Admins can view all API logs" on api_logs;

-- Create RLS policies for profiles table

-- Users can view their own profile
create policy "Users can view their own profile" on profiles
  for select using (auth.uid() = id);

-- Users can insert their own profile
create policy "Users can insert their own profile" on profiles
  for insert with check (auth.uid() = id);

-- Users can update their own profile
create policy "Users can update their own profile" on profiles
  for update using (auth.uid() = id);

-- Admins can view all profiles (using service role bypass)
create policy "Admins can view all profiles" on profiles
  for select using (
    (select role from profiles where id = auth.uid() limit 1) = 'admin'
  );

-- Admins can insert any profile (using service role bypass)
create policy "Admins can insert any profile" on profiles
  for insert with check (
    (select role from profiles where id = auth.uid() limit 1) = 'admin'
  );

-- Admins can update any profile (using service role bypass)
create policy "Admins can update any profile" on profiles
  for update using (
    (select role from profiles where id = auth.uid() limit 1) = 'admin'
  );

-- Admins can delete any profile (using service role bypass)
create policy "Admins can delete any profile" on profiles
  for delete using (
    (select role from profiles where id = auth.uid() limit 1) = 'admin'
  );

-- Create RLS policies for api_logs table

-- Users can view their own API logs
create policy "Users can view their own API logs" on api_logs
  for select using (auth.uid() = user_id);

-- Users can insert their own API logs
create policy "Users can insert their own API logs" on api_logs
  for insert with check (auth.uid() = user_id);

-- Admins can view all API logs (using service role bypass)
create policy "Admins can view all API logs" on api_logs
  for select using (
    (select role from profiles where id = auth.uid() limit 1) = 'admin'
  );

-- Create function to automatically create profile on user signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email)
  values (new.id, new.email);
  return new;
end;
$$ language plpgsql security definer;

-- Drop existing trigger if it exists
drop trigger if exists on_auth_user_created on auth.users;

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

-- Drop existing trigger if it exists
drop trigger if exists profiles_updated_at on public.profiles;

-- Create trigger for updated_at on profiles
create trigger profiles_updated_at
  before update on public.profiles
  for each row execute procedure public.handle_updated_at();

-- Success message
select 'Database setup completed successfully!' as message;
