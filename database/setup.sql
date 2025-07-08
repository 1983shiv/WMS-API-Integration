-- Note: Supabase manages auth.users table, so we don't need to enable RLS on it
-- alter table auth.users enable row level security; -- This line causes the error, removing it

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

-- Set up RLS policies

-- Profiles: Users can only see their own profile, admins can see all
create policy "Public profiles are viewable by owner" on profiles
  for select using (auth.uid() = id);

create policy "Users can insert their own profile" on profiles
  for insert with check (auth.uid() = id);

create policy "Users can update their own profile" on profiles
  for update using (auth.uid() = id);

-- Allow admins to view all profiles
create policy "Admins can view all profiles" on profiles
  for select using (
    exists (
      select 1 from profiles
      where id = auth.uid() and role = 'admin'
    )
  );

-- Allow admins to insert/update any profile
create policy "Admins can insert any profile" on profiles
  for insert with check (
    exists (
      select 1 from profiles
      where id = auth.uid() and role = 'admin'
    )
  );

create policy "Admins can update any profile" on profiles
  for update using (
    exists (
      select 1 from profiles
      where id = auth.uid() and role = 'admin'
    )
  );

create policy "Admins can delete any profile" on profiles
  for delete using (
    exists (
      select 1 from profiles
      where id = auth.uid() and role = 'admin'
    )
  );

-- API logs: Users can only see their own logs, admins can see all
create policy "Users can view their own API logs" on api_logs
  for select using (auth.uid() = user_id);

create policy "Users can insert their own API logs" on api_logs
  for insert with check (auth.uid() = user_id);

create policy "Admins can view all API logs" on api_logs
  for select using (
    exists (
      select 1 from profiles
      where id = auth.uid() and role = 'admin'
    )
  );

-- Enable RLS on tables
alter table public.profiles enable row level security;
alter table public.api_logs enable row level security;

-- Create function to automatically create profile on user signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email)
  values (new.id, new.email);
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

-- Insert a default admin user (replace with your actual admin email)
-- insert into auth.users (id, email, encrypted_password, email_confirmed_at, created_at, updated_at)
-- values (
--   gen_random_uuid(),
--   'admin@yourcompany.com',
--   crypt('your_admin_password', gen_salt('bf')),
--   now(),
--   now(),
--   now()
-- );

-- Note: The above insert is commented out. You should create the admin user through the Supabase dashboard
-- or use the signup API, then update their role to 'admin' manually.
