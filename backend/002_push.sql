-- Push notification support. Run after 001_smart_campus.sql.
create table notification_prefs (
  user_id uuid primary key references profiles(id) on delete cascade,
  enabled boolean not null default false,
  assignments boolean not null default true,
  announcements boolean not null default true,
  attendance boolean not null default true,
  updated_at timestamptz not null default now()
);
create table push_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  token text not null unique,
  platform text not null check (platform in ('android','ios','web')),
  created_at timestamptz not null default now()
);
create index on push_tokens (user_id);
alter table notification_prefs enable row level security;
alter table push_tokens enable row level security;
create policy np_own on notification_prefs for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy pt_own on push_tokens for all using (user_id = auth.uid()) with check (user_id = auth.uid());
-- Sending: add a database webhook on INSERT into notifications that calls an Edge Function "send-push".
-- The function reads the user's prefs and tokens with the service role and sends through Firebase Cloud Messaging (HTTP v1).
-- For a whole class, publish to an FCM topic named after the class id so one call reaches every student.
