-- ============================================================
--  SCHOOL1 – Complete Supabase Schema
--  Run this in: Supabase Dashboard → SQL Editor → New Query
-- ============================================================

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- ── SCHOOLS ──────────────────────────────────────────────────
create table schools (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  address text,
  city text,
  state text,
  phone text,
  email text,
  principal_name text,
  created_at timestamptz default now()
);

-- ── PROFILES (all users) ─────────────────────────────────────
create table profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  school_id uuid references schools(id),
  role text not null check (role in ('admin','teacher','parent')),
  full_name text not null,
  phone text,
  email text,
  is_approved boolean default false,
  avatar_initials text,
  created_at timestamptz default now()
);

-- ── CLASSES ──────────────────────────────────────────────────
create table classes (
  id uuid primary key default uuid_generate_v4(),
  school_id uuid references schools(id) not null,
  name text not null,         -- e.g. "Class 3 - Section A"
  grade text not null,        -- e.g. "3"
  section text default 'A',
  is_nursery boolean default false,
  created_at timestamptz default now()
);

-- ── TEACHERS ─────────────────────────────────────────────────
create table teachers (
  id uuid primary key default uuid_generate_v4(),
  profile_id uuid references profiles(id) on delete cascade,
  school_id uuid references schools(id),
  employee_id text,
  subjects text[],            -- e.g. ARRAY['Math','Science']
  access_level text default 'subject' check (access_level in ('class','subject','admin_staff')),
  class_id uuid references classes(id),  -- assigned homeroom class
  created_at timestamptz default now()
);

-- ── STUDENTS ─────────────────────────────────────────────────
create table students (
  id uuid primary key default uuid_generate_v4(),
  school_id uuid references schools(id),
  class_id uuid references classes(id),
  roll_number int,
  full_name text not null,
  date_of_birth date,
  age int,
  gender text check (gender in ('male','female','other')),
  blood_group text,
  aadhaar_last4 text,
  admission_date date,
  is_active boolean default true,
  avatar_initials text,
  avatar_gradient text,
  created_at timestamptz default now()
);

-- ── PARENT-STUDENT LINK ───────────────────────────────────────
create table student_parents (
  id uuid primary key default uuid_generate_v4(),
  student_id uuid references students(id) on delete cascade,
  profile_id uuid references profiles(id) on delete cascade,
  relationship text not null check (relationship in ('father','mother','guardian','other')),
  is_primary boolean default false,
  phone text,
  created_at timestamptz default now(),
  unique(student_id, profile_id)
);

-- ── FEES ─────────────────────────────────────────────────────
create table fee_records (
  id uuid primary key default uuid_generate_v4(),
  student_id uuid references students(id),
  school_id uuid references schools(id),
  annual_fee numeric default 0,
  bus_fee numeric default 0,
  total_paid numeric default 0,
  balance_due numeric generated always as (annual_fee + bus_fee - total_paid) stored,
  last_payment_date date,
  last_payment_amount numeric,
  academic_year text default '2024-25',
  created_at timestamptz default now()
);

-- ── ATTENDANCE ───────────────────────────────────────────────
create table attendance (
  id uuid primary key default uuid_generate_v4(),
  school_id uuid references schools(id),
  student_id uuid references students(id),
  class_id uuid references classes(id),
  teacher_id uuid references teachers(id),
  subject text,
  date date not null default current_date,
  period int default 1,
  status text not null check (status in ('present','absent','leave')),
  marked_at timestamptz default now(),
  unique(student_id, date, period)
);

-- ── MESSAGES ─────────────────────────────────────────────────
create table messages (
  id uuid primary key default uuid_generate_v4(),
  school_id uuid references schools(id),
  sender_id uuid references profiles(id),
  class_id uuid references classes(id),
  student_id uuid references students(id),  -- null = whole class
  type text check (type in ('homework','announcement','urgent','event','absence_enquiry')),
  title text,
  body text not null,
  sent_at timestamptz default now()
);

-- ── MESSAGE RECEIPTS ──────────────────────────────────────────
create table message_receipts (
  id uuid primary key default uuid_generate_v4(),
  message_id uuid references messages(id) on delete cascade,
  parent_profile_id uuid references profiles(id),
  is_read boolean default false,
  read_at timestamptz
);

-- ── LEAVE REQUESTS ───────────────────────────────────────────
create table leave_requests (
  id uuid primary key default uuid_generate_v4(),
  school_id uuid references schools(id),
  student_id uuid references students(id),
  requested_by uuid references profiles(id),  -- parent profile
  from_date date not null,
  to_date date not null,
  reason_type text check (reason_type in ('medical','family_function','emergency','travel','other')),
  reason_detail text,
  status text default 'pending' check (status in ('pending','approved','rejected')),
  reviewed_by uuid references profiles(id),
  reviewed_at timestamptz,
  created_at timestamptz default now()
);

-- ── PICKUP LOG (Nursery) ─────────────────────────────────────
create table pickup_logs (
  id uuid primary key default uuid_generate_v4(),
  school_id uuid references schools(id),
  student_id uuid references students(id),
  recorded_by uuid references profiles(id),   -- teacher
  pickup_person text not null check (pickup_person in ('father','mother','grandfather','grandmother','other')),
  other_name text,
  other_phone text,
  pickup_time timestamptz default now(),
  notification_sent boolean default false
);

-- ── REPORT CARDS ─────────────────────────────────────────────
create table report_cards (
  id uuid primary key default uuid_generate_v4(),
  school_id uuid references schools(id),
  student_id uuid references students(id),
  academic_year text default '2024-25',
  term text check (term in ('term1','term2','term3','final')),
  teacher_remarks text,
  total_marks int,
  max_marks int,
  percentage numeric generated always as (round((total_marks::numeric/nullif(max_marks,0))*100,1)) stored,
  grade text,
  sent_to_parent boolean default false,
  created_at timestamptz default now()
);

create table report_subjects (
  id uuid primary key default uuid_generate_v4(),
  report_card_id uuid references report_cards(id) on delete cascade,
  subject text not null,
  max_marks int default 100,
  scored int,
  grade text
);

-- ── EXAM TIMETABLE ───────────────────────────────────────────
create table exam_timetable (
  id uuid primary key default uuid_generate_v4(),
  school_id uuid references schools(id),
  class_id uuid references classes(id),
  subject text not null,
  exam_date date not null,
  start_time time,
  end_time time,
  hall text,
  term text,
  created_at timestamptz default now()
);

-- ── NOTIFICATIONS ─────────────────────────────────────────────
create table notifications (
  id uuid primary key default uuid_generate_v4(),
  recipient_id uuid references profiles(id),
  type text not null,
  title text not null,
  body text not null,
  is_read boolean default false,
  data jsonb,
  created_at timestamptz default now()
);

-- ============================================================
--  ROW LEVEL SECURITY (RLS)
-- ============================================================
alter table profiles        enable row level security;
alter table students        enable row level security;
alter table attendance      enable row level security;
alter table messages        enable row level security;
alter table leave_requests  enable row level security;
alter table pickup_logs     enable row level security;
alter table report_cards    enable row level security;
alter table notifications   enable row level security;
alter table fee_records     enable row level security;

-- Profiles: users see own row; admins see all in their school
create policy "own profile" on profiles for select using (auth.uid() = id);
create policy "admin sees school profiles" on profiles for select
  using (exists (select 1 from profiles p where p.id = auth.uid() and p.role = 'admin' and p.school_id = school_id));

-- Students: teachers & admins in same school can see
create policy "school staff see students" on students for select
  using (exists (select 1 from profiles p where p.id = auth.uid() and p.school_id = students.school_id and p.role in ('admin','teacher')));
create policy "parents see their children" on students for select
  using (exists (select 1 from student_parents sp where sp.student_id = students.id and sp.profile_id = auth.uid()));

-- Attendance: teachers can insert/update for their school
create policy "teachers manage attendance" on attendance for all
  using (exists (select 1 from profiles p where p.id = auth.uid() and p.school_id = attendance.school_id and p.role in ('admin','teacher')));
create policy "parents view child attendance" on attendance for select
  using (exists (select 1 from student_parents sp where sp.student_id = attendance.student_id and sp.profile_id = auth.uid()));

-- Notifications: own only
create policy "own notifications" on notifications for all using (recipient_id = auth.uid());

-- Messages: school staff insert, parents read their own
create policy "staff send messages" on messages for insert
  with check (exists (select 1 from profiles p where p.id = auth.uid() and p.school_id = messages.school_id and p.role in ('admin','teacher')));
create policy "read class messages" on messages for select using (true);

-- Leave: parents insert, teachers manage
create policy "parents submit leave" on leave_requests for insert with check (requested_by = auth.uid());
create policy "staff manage leave" on leave_requests for all
  using (exists (select 1 from profiles p where p.id = auth.uid() and p.school_id = leave_requests.school_id and p.role in ('admin','teacher')));
create policy "parents view own leave" on leave_requests for select
  using (requested_by = auth.uid());

-- Pickup logs: nursery teachers insert, parents select
create policy "teachers record pickup" on pickup_logs for insert
  with check (exists (select 1 from profiles p where p.id = auth.uid() and p.role in ('admin','teacher')));
create policy "parents view pickup" on pickup_logs for select
  using (exists (select 1 from student_parents sp where sp.student_id = pickup_logs.student_id and sp.profile_id = auth.uid()));

-- Report cards: teachers manage, parents view their child
create policy "teachers manage reports" on report_cards for all
  using (exists (select 1 from profiles p where p.id = auth.uid() and p.role in ('admin','teacher')));
create policy "parents view report" on report_cards for select
  using (exists (select 1 from student_parents sp where sp.student_id = report_cards.student_id and sp.profile_id = auth.uid()));

-- Fee: admin manages, parents view their child
create policy "admin manage fees" on fee_records for all
  using (exists (select 1 from profiles p where p.id = auth.uid() and p.role = 'admin'));
create policy "parents view fees" on fee_records for select
  using (exists (select 1 from student_parents sp where sp.student_id = fee_records.student_id and sp.profile_id = auth.uid()));

-- ============================================================
--  REALTIME: enable for live attendance & notifications
-- ============================================================
alter publication supabase_realtime add table attendance;
alter publication supabase_realtime add table notifications;
alter publication supabase_realtime add table leave_requests;

-- ============================================================
--  SAMPLE DATA (delete after testing)
-- ============================================================
insert into schools (id, name, city, state, principal_name)
values ('11111111-1111-1111-1111-111111111111', 'Delhi Public School Sector 14', 'Delhi', 'Delhi', 'Dr. Anita Sharma');

insert into classes (id, school_id, name, grade, section, is_nursery) values
  ('aaaa0001-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'Class 3 - Section A', '3', 'A', false),
  ('aaaa0001-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', 'Class 5 - Section B', '5', 'B', false),
  ('aaaa0001-0000-0000-0000-000000000003', '11111111-1111-1111-1111-111111111111', 'Nursery - Section A', 'N', 'A', true);
