-- Smart Campus schema for Supabase (Postgres). Run once in the SQL editor of a NEW project.
-- Every table has row level security. Clients never get service keys.

create extension if not exists pgcrypto;

create type user_role      as enum ('student','faculty','admin');
create type account_status as enum ('pending','approved','rejected','suspended','graduated');
create type att_status     as enum ('pending','approved','rejected');

create table classes (
  id text primary key,                    -- e.g. 'MCA-3'
  course text not null,
  sem int not null check (sem between 1 and 8),
  size int not null default 0,
  unique (course, sem)
);

create table profiles (
  id uuid primary key references auth.users on delete cascade,
  role user_role not null default 'student',
  status account_status not null default 'pending',
  full_name text not null check (length(full_name) between 3 and 80),
  email text not null unique,
  reg_no text unique,
  phone text, parent_phone text, dob date,
  class_id text references classes(id),
  photo_path text, id_card_path text,
  reject_reason text,
  submitted_at timestamptz not null default now()
);
create index on profiles (class_id, status);

create table subjects (
  id uuid primary key default gen_random_uuid(),
  class_id text not null references classes(id) on delete cascade,
  name text not null, room text,
  start_time time, end_time time,
  faculty_id uuid references profiles(id) on delete set null,
  unique (class_id, name)
);

create table assignments (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references subjects(id) on delete cascade,
  class_id text not null references classes(id),
  title text not null, description text,
  due_at timestamptz not null,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now()
);
create index on assignments (class_id, due_at);

create table assignment_files (
  id uuid primary key default gen_random_uuid(),
  assignment_id uuid not null references assignments(id) on delete cascade,
  path text not null, name text not null, size int, mime text
);

create table submissions (
  id uuid primary key default gen_random_uuid(),
  assignment_id uuid not null references assignments(id) on delete cascade,
  student_id uuid not null references profiles(id) on delete cascade,
  answer_text text,
  submitted_at timestamptz not null default now(),
  unique (assignment_id, student_id)          -- one submission per student
);
create table submission_files (
  id uuid primary key default gen_random_uuid(),
  submission_id uuid not null references submissions(id) on delete cascade,
  path text not null, name text not null, size int, mime text
);

create table devices (                          -- phone binding
  student_id uuid primary key references profiles(id) on delete cascade,
  device_id text not null,
  registered_at timestamptz not null default now()
);

create table attendance_sessions (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references subjects(id) on delete cascade,
  class_id text not null references classes(id),
  started_at timestamptz not null default now(),
  ends_at timestamptz not null
);
create table session_secrets (                  -- QR signing key, readable only by Edge Functions
  session_id uuid primary key references attendance_sessions(id) on delete cascade,
  secret bytea not null default gen_random_bytes(32)
);
create table attendance_requests (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references attendance_sessions(id) on delete cascade,
  student_id uuid not null references profiles(id) on delete cascade,
  status att_status not null default 'pending',
  distance_m int, face_score int, device_id text,
  created_at timestamptz not null default now(),
  decided_by uuid references profiles(id), decided_at timestamptz,
  unique (session_id, student_id)               -- blocks replays and double marks
);
create index on attendance_requests (session_id, status);

create table announcements (
  id uuid primary key default gen_random_uuid(),
  class_id text references classes(id),         -- null means all classes
  title text not null, body text not null,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now()
);
create table complaints (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references profiles(id) on delete cascade,
  class_id text references classes(id),
  category text, description text not null, photo_path text,
  department text, priority text default 'Normal',
  status text not null default 'Submitted',
  created_at timestamptz not null default now()
);
create index on complaints (class_id, status);
create table notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  title text not null, body text, read boolean not null default false,
  created_at timestamptz not null default now()
);
create index on notifications (user_id, created_at desc);
create table audit_log (
  id bigserial primary key,
  actor uuid, action text not null, target text,
  at timestamptz not null default now()
);

-- helper functions (security definer so policies stay fast and non-recursive)
create function my_role() returns user_role language sql stable security definer set search_path = public as
$$ select role from profiles where id = auth.uid() and status = 'approved' $$;
create function my_class() returns text language sql stable security definer set search_path = public as
$$ select class_id from profiles where id = auth.uid() and status = 'approved' and role = 'student' $$;
create function teaches_class(c text) returns boolean language sql stable security definer set search_path = public as
$$ select exists (select 1 from subjects where class_id = c and faculty_id = auth.uid()) $$;
create function teaches_subject(s uuid) returns boolean language sql stable security definer set search_path = public as
$$ select exists (select 1 from subjects where id = s and faculty_id = auth.uid()) $$;
create function is_admin() returns boolean language sql stable security definer set search_path = public as
$$ select coalesce(my_role() = 'admin', false) $$;
create function can_see_class(c text) returns boolean language sql stable security definer set search_path = public as
$$ select is_admin() or c = my_class() or teaches_class(c) $$;

-- row level security
alter table classes enable row level security;
alter table profiles enable row level security;
alter table subjects enable row level security;
alter table assignments enable row level security;
alter table assignment_files enable row level security;
alter table submissions enable row level security;
alter table submission_files enable row level security;
alter table devices enable row level security;
alter table attendance_sessions enable row level security;
alter table session_secrets enable row level security;     -- no policy: service role only
alter table attendance_requests enable row level security;
alter table announcements enable row level security;
alter table complaints enable row level security;
alter table notifications enable row level security;
alter table audit_log enable row level security;

-- profiles: a student can create only their own PENDING row; after that only the admin can change it
create policy p_sel on profiles for select using (id = auth.uid() or is_admin());
create policy p_ins on profiles for insert with check (id = auth.uid() and role = 'student' and status = 'pending');
create policy p_upd on profiles for update using (is_admin()) with check (is_admin());
create policy p_del on profiles for delete using (is_admin());

create policy c_sel on classes for select using (can_see_class(id));
create policy c_all on classes for all using (is_admin()) with check (is_admin());
create policy s_sel on subjects for select using (can_see_class(class_id));
create policy s_all on subjects for all using (is_admin()) with check (is_admin());

create policy a_sel on assignments for select using (can_see_class(class_id) and (is_admin() or class_id = my_class() or teaches_subject(subject_id)));
create policy a_ins on assignments for insert with check (created_by = auth.uid() and teaches_subject(subject_id));
create policy a_upd on assignments for update using (created_by = auth.uid() or is_admin());
create policy a_del on assignments for delete using (created_by = auth.uid() or is_admin());
create policy af_sel on assignment_files for select using (exists (select 1 from assignments a where a.id = assignment_id));
create policy af_ins on assignment_files for insert with check (exists (select 1 from assignments a where a.id = assignment_id and a.created_by = auth.uid()));

create policy sub_sel on submissions for select using (student_id = auth.uid() or is_admin() or exists (select 1 from assignments a where a.id = assignment_id and teaches_subject(a.subject_id)));
create policy sub_ins on submissions for insert with check (student_id = auth.uid() and exists (select 1 from assignments a where a.id = assignment_id and a.class_id = my_class()));
create policy sf_sel on submission_files for select using (exists (select 1 from submissions s where s.id = submission_id));
create policy sf_ins on submission_files for insert with check (exists (select 1 from submissions s where s.id = submission_id and s.student_id = auth.uid()));

create policy d_sel on devices for select using (student_id = auth.uid() or is_admin());
create policy d_admin on devices for all using (is_admin()) with check (is_admin());

create policy as_sel on attendance_sessions for select using (can_see_class(class_id));
create policy as_ins on attendance_sessions for insert with check (teaches_subject(subject_id) or is_admin());
create policy ar_sel on attendance_requests for select using (student_id = auth.uid() or is_admin() or exists (select 1 from attendance_sessions s where s.id = session_id and teaches_subject(s.subject_id)));

create policy an_sel on announcements for select using (is_admin() or class_id is null or can_see_class(class_id));
create policy an_all on announcements for all using (is_admin()) with check (is_admin() and created_by = auth.uid());

create policy cp_sel on complaints for select using (student_id = auth.uid() or is_admin() or (class_id is not null and teaches_class(class_id)));
create policy cp_ins on complaints for insert with check (student_id = auth.uid());
create policy cp_upd on complaints for update using (is_admin() or (class_id is not null and teaches_class(class_id)));

create policy n_sel on notifications for select using (user_id = auth.uid());
create policy n_upd on notifications for update using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy au_sel on audit_log for select using (is_admin());

-- faculty see a class roster (name, register number, photo path only), never phone or date of birth
create view class_roster as
  select p.id, p.full_name, p.reg_no, p.class_id, p.photo_path
  from profiles p
  where p.role = 'student' and p.status = 'approved' and (is_admin() or teaches_class(p.class_id));
grant select on class_roster to authenticated;

-- actions go through functions so every rule is checked on the server
create function mark_attendance(p_session uuid, p_device text, p_distance int, p_face int)
returns uuid language plpgsql security definer set search_path = public as $$
declare me profiles; s attendance_sessions; rid uuid;
begin
  select * into me from profiles where id = auth.uid() and role = 'student' and status = 'approved';
  if not found then raise exception 'not allowed'; end if;
  select * into s from attendance_sessions where id = p_session and now() between started_at and ends_at;
  if not found then raise exception 'session closed'; end if;
  if s.class_id <> me.class_id then raise exception 'wrong class'; end if;
  if not exists (select 1 from devices d where d.student_id = me.id and d.device_id = p_device) then raise exception 'unregistered phone'; end if;
  -- NOTE: distance and face score must come from a trusted Edge Function in production, not from the app.
  if p_distance > 50 or p_face < 85 then raise exception 'checks failed'; end if;
  insert into attendance_requests (session_id, student_id, device_id, distance_m, face_score)
  values (p_session, me.id, p_device, p_distance, p_face) returning id into rid;
  return rid;
end $$;

create function decide_attendance(p_id uuid, p_ok boolean) returns void
language plpgsql security definer set search_path = public as $$
declare r attendance_requests; s attendance_sessions;
begin
  select * into r from attendance_requests where id = p_id;
  if not found then raise exception 'not found'; end if;
  select * into s from attendance_sessions where id = r.session_id;
  if not (is_admin() or teaches_subject(s.subject_id)) then raise exception 'not allowed'; end if;
  update attendance_requests
     set status = case when p_ok then 'approved'::att_status else 'rejected'::att_status end,
         decided_by = auth.uid(), decided_at = now()
   where id = p_id;
  insert into audit_log (actor, action, target) values (auth.uid(), case when p_ok then 'attendance_approved' else 'attendance_rejected' end, p_id::text);
end $$;

create function promote_class(p_class text) returns int
language plpgsql security definer set search_path = public as $$
declare c classes; n int; nx text; mx int;
begin
  if not is_admin() then raise exception 'not allowed'; end if;
  select * into c from classes where id = p_class;
  if not found then raise exception 'unknown class'; end if;
  mx := case when c.course = 'BCA' then 6 else 4 end;
  if c.sem >= mx then
    update profiles set status = 'graduated' where class_id = p_class and role = 'student' and status = 'approved';
  else
    nx := c.course || '-' || (c.sem + 1);
    insert into classes (id, course, sem) values (nx, c.course, c.sem + 1) on conflict do nothing;
    update profiles set class_id = nx where class_id = p_class and role = 'student' and status = 'approved';
  end if;
  get diagnostics n = row_count;
  insert into audit_log (actor, action, target) values (auth.uid(), 'promote_class', p_class);
  return n;
end $$;

-- audit every account decision automatically
create function audit_profile() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.status is distinct from old.status or new.class_id is distinct from old.class_id or new.role is distinct from old.role then
    insert into audit_log (actor, action, target) values (auth.uid(), 'profile_changed', new.id::text || ' ' || old.status || '>' || new.status);
  end if;
  return new;
end $$;
create trigger trg_audit_profile after update on profiles for each row execute function audit_profile();

-- private storage: files live in a folder named after the owner's user id
insert into storage.buckets (id, name, public) values
  ('photos','photos',false), ('id-cards','id-cards',false),
  ('assignment-files','assignment-files',false), ('complaint-photos','complaint-photos',false)
on conflict do nothing;

create policy st_own_ins on storage.objects for insert to authenticated
  with check (bucket_id in ('photos','id-cards','complaint-photos','assignment-files') and (storage.foldername(name))[1] = auth.uid()::text);
create policy st_own_sel on storage.objects for select to authenticated
  using (bucket_id in ('photos','id-cards','complaint-photos') and ((storage.foldername(name))[1] = auth.uid()::text or is_admin()));
create policy st_faculty_photos on storage.objects for select to authenticated
  using (bucket_id = 'photos' and exists (select 1 from profiles p where p.id::text = (storage.foldername(name))[1] and teaches_class(p.class_id)));
create policy st_class_files on storage.objects for select to authenticated
  using (bucket_id = 'assignment-files' and (is_admin() or exists (select 1 from assignment_files f join assignments a on a.id = f.assignment_id where f.path = name)));
