-- Jalankan di Supabase > SQL Editor sebagai project owner.
create extension if not exists pgcrypto;
create type public.user_role as enum ('admin','guru','siswa');
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null,
 role public.user_role not null default 'siswa',
 class_name text,
 created_at timestamptz default now()
);
create table public.exams (
 id uuid primary key default gen_random_uuid(),
 title text not null, subject text, duration_minutes int not null default 60 check(duration_minutes>0),
 token text not null, start_at timestamptz,
 created_by uuid references public.profiles(id),
 created_at timestamptz default now()
);
create table public.questions (
 id uuid primary key default gen_random_uuid(),
 exam_id uuid not null references public.exams(id) on delete cascade,
 prompt text not null, options jsonb not null,
 correct_answer text not null check(correct_answer in ('A','B','C','D')),
 points numeric not null default 1
);
create table public.attempts (
 id uuid primary key default gen_random_uuid(),
 exam_id uuid not null references public.exams(id),
 student_id uuid not null references public.profiles(id),
 status text not null default 'berlangsung',
 answers jsonb default '{}'::jsonb, score numeric,
 violations int not null default 0,
 started_at timestamptz default now(), submitted_at timestamptz
);
create or replace function public.my_role() returns text language sql stable security definer set search_path=public as $$
 select role::text from public.profiles where id=auth.uid()
$$;
alter table public.profiles enable row level security;
alter table public.exams enable row level security;
alter table public.questions enable row level security;
alter table public.attempts enable row level security;
create policy "profile self or staff read" on public.profiles for select to authenticated using(id=auth.uid() or public.my_role() in ('admin','guru'));
create policy "admin manage profiles" on public.profiles for all to authenticated using(public.my_role()='admin') with check(public.my_role()='admin');
create policy "signed in read exams" on public.exams for select to authenticated using(true);
create policy "staff create exams" on public.exams for insert to authenticated with check(public.my_role() in ('admin','guru') and created_by=auth.uid());
create policy "staff update exams" on public.exams for update to authenticated using(public.my_role() in ('admin','guru')) with check(public.my_role() in ('admin','guru'));
create policy "staff delete exams" on public.exams for delete to authenticated using(public.my_role() in ('admin','guru'));
create policy "read questions signed in" on public.questions for select to authenticated using(true);
create policy "staff manage questions" on public.questions for all to authenticated using(public.my_role() in ('admin','guru')) with check(public.my_role() in ('admin','guru'));
create policy "student own attempts read" on public.attempts for select to authenticated using(student_id=auth.uid() or public.my_role() in ('admin','guru'));
create policy "student start own attempt" on public.attempts for insert to authenticated with check(student_id=auth.uid() and public.my_role()='siswa');
create policy "student update own attempt" on public.attempts for update to authenticated using(student_id=auth.uid() or public.my_role() in ('admin','guru')) with check(student_id=auth.uid() or public.my_role() in ('admin','guru'));
-- Catatan: kebijakan ini adalah starter. Untuk produksi, pindahkan pemeriksaan token,
-- penilaian, dan akses kunci jawaban ke Edge Functions agar jawaban benar tidak terbaca browser.
