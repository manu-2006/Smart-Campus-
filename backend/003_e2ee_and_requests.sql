-- End-to-end encrypted messages, requests, grading. Run after 001 and 002.
-- The server only ever stores public keys and ciphertext. It cannot read messages.

create table public_keys (
  user_id uuid primary key references profiles(id) on delete cascade,
  jwk jsonb not null,                       -- ECDH P-256 public key; the private key stays on the device
  created_at timestamptz not null default now()
);
alter table public_keys enable row level security;
create policy pk_read on public_keys for select to authenticated using (true);          -- needed to start a chat
create policy pk_write on public_keys for insert with check (user_id = auth.uid());
create policy pk_rotate on public_keys for update using (user_id = auth.uid()) with check (user_id = auth.uid());

create table messages (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references profiles(id) on delete cascade,
  faculty_id uuid not null references profiles(id) on delete cascade,
  subject_id uuid not null references subjects(id) on delete cascade,
  sender uuid not null references profiles(id),
  iv text not null, ciphertext text not null,   -- AES-256-GCM; key derived on each device with ECDH
  created_at timestamptz not null default now(),
  read_at timestamptz
);
create index on messages (student_id, faculty_id, created_at);
alter table messages enable row level security;
create policy m_sel on messages for select using (auth.uid() in (student_id, faculty_id));
create policy m_ins on messages for insert with check (
  sender = auth.uid() and auth.uid() in (student_id, faculty_id)
  and exists (select 1 from subjects s join profiles p on p.id = student_id
              where s.id = subject_id and s.faculty_id = faculty_id and s.class_id = p.class_id));
-- No update or delete policies: messages cannot be edited. HOD and admin have no read access by design.

alter table submissions add column grade_marks numeric, add column grade_comment text, add column graded_by uuid references profiles(id);
alter table assignments add column max_marks int not null default 20;

create table resubmit_requests (
  id uuid primary key default gen_random_uuid(),
  submission_id uuid not null references submissions(id) on delete cascade,
  student_id uuid not null references profiles(id) on delete cascade,
  reason text not null, status text not null default 'open' check (status in ('open','approved','declined')),
  created_at timestamptz not null default now()
);
create table leave_requests (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references profiles(id) on delete cascade,
  class_id text references classes(id),
  kind text not null, from_date date not null, to_date date not null check (to_date >= from_date),
  note text, status text not null default 'pending' check (status in ('pending','approved','declined')),
  created_at timestamptz not null default now()
);
create table certificate_requests (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references profiles(id) on delete cascade,
  kind text not null, code text not null unique default upper(substr(md5(random()::text), 1, 6)),
  status text not null default 'pending' check (status in ('pending','ready','declined')),
  created_at timestamptz not null default now()
);
alter table resubmit_requests enable row level security;
alter table leave_requests enable row level security;
alter table certificate_requests enable row level security;
create policy rr_sel on resubmit_requests for select using (student_id = auth.uid() or is_admin() or exists (select 1 from submissions s join assignments a on a.id = s.assignment_id where s.id = submission_id and teaches_subject(a.subject_id)));
create policy rr_ins on resubmit_requests for insert with check (student_id = auth.uid());
create policy lr_sel on leave_requests for select using (student_id = auth.uid() or is_admin() or (class_id is not null and teaches_class(class_id)));
create policy lr_ins on leave_requests for insert with check (student_id = auth.uid());
create policy lr_upd on leave_requests for update using (is_admin() or (class_id is not null and teaches_class(class_id)));
create policy cr_sel on certificate_requests for select using (student_id = auth.uid() or is_admin());
create policy cr_ins on certificate_requests for insert with check (student_id = auth.uid());
create policy cr_upd on certificate_requests for update using (is_admin());
