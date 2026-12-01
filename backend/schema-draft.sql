-- KINETRA ONE v0.2: proposed schema for a dedicated, empty Supabase project.
-- Review and test before deployment. No production data or credentials.
begin;
create table public.one_profiles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 display_name text not null check (char_length(display_name) between 2 and 80),
 category text not null check (char_length(category) between 2 and 80),
 locality text not null check (char_length(locality) between 2 and 80),
 description text not null default '' check (char_length(description)<=1000),
 visible boolean not null default false,
 created_at timestamptz not null default now()
);
create table public.one_jobs (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 title text not null check (char_length(title) between 5 and 100),
 category text not null check (char_length(category) between 2 and 80),
 locality text not null check (char_length(locality) between 2 and 80),
 description text not null check (char_length(description) between 10 and 2000),
 status text not null default 'open' check (status in ('open','closed')),
 created_at timestamptz not null default now()
);
create table public.one_applications (
 id uuid primary key default gen_random_uuid(),
 job_id uuid not null references public.one_jobs(id) on delete cascade,
 applicant_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 introduction text not null check (char_length(introduction) between 10 and 1000),
 created_at timestamptz not null default now(),
 unique(job_id,applicant_id)
);
create table public.one_messages (
 id uuid primary key default gen_random_uuid(),
 application_id uuid not null references public.one_applications(id) on delete cascade,
 sender_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 body text not null check (char_length(body) between 1 and 2000),
 created_at timestamptz not null default now()
);
create table public.one_reports (
 id uuid primary key default gen_random_uuid(),
 reporter_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 job_id uuid references public.one_jobs(id) on delete set null,
 reported_user uuid references auth.users(id) on delete set null,
 reason text not null check (char_length(reason) between 5 and 1000),
 created_at timestamptz not null default now()

);
-- A report remains private; access for moderation requires a separate trusted backend.
create index one_jobs_search on public.one_jobs(status,locality,category,created_at desc);
create index one_jobs_owner on public.one_jobs(owner_id);
create index one_applications_applicant on public.one_applications(applicant_id);
create index one_messages_thread on public.one_messages(application_id,created_at);
create index one_reports_reporter on public.one_reports(reporter_id);
alter table public.one_profiles enable row level security;
alter table public.one_jobs enable row level security;
alter table public.one_applications enable row level security;
alter table public.one_messages enable row level security;
alter table public.one_reports enable row level security;
revoke all on public.one_profiles,public.one_jobs,public.one_applications,public.one_messages,public.one_reports from public,anon,authenticated;
grant select on public.one_profiles,public.one_jobs,public.one_applications,public.one_messages to authenticated;
grant insert(user_id,display_name,category,locality,description,visible) on public.one_profiles to authenticated;
grant update(display_name,category,locality,description,visible) on public.one_profiles to authenticated;
grant delete on public.one_profiles to authenticated;
grant insert(title,category,locality,description,status) on public.one_jobs to authenticated;
grant update(title,category,locality,description,status) on public.one_jobs to authenticated;
grant insert(job_id,introduction) on public.one_applications to authenticated;
grant insert(application_id,body) on public.one_messages to authenticated;
grant insert(job_id,reported_user,reason) on public.one_reports to authenticated;
create policy profiles_read on public.one_profiles for select to authenticated using (visible or user_id=(select auth.uid()));
create policy profiles_insert on public.one_profiles for insert to authenticated with check (user_id=(select auth.uid()));
create policy profiles_update on public.one_profiles for update to authenticated using (user_id=(select auth.uid())) with check (user_id=(select auth.uid()));
create policy profiles_delete on public.one_profiles for delete to authenticated using (user_id=(select auth.uid()));
-- Closed jobs remain readable by authenticated users so applications and messages remain accessible.
create policy jobs_read on public.one_jobs for select to authenticated using (true);
create policy jobs_insert on public.one_jobs for insert to authenticated with check (owner_id=(select auth.uid()));
create policy jobs_update on public.one_jobs for update to authenticated using (owner_id=(select auth.uid())) with check (owner_id=(select auth.uid()));
create policy applications_read on public.one_applications for select to authenticated using (
 applicant_id=(select auth.uid()) or exists (select 1 from public.one_jobs j where j.id=job_id and j.owner_id=(select auth.uid()))
);
create policy applications_insert on public.one_applications for insert to authenticated with check (
 applicant_id=(select auth.uid()) and exists (select 1 from public.one_jobs j where j.id=job_id and j.status='open' and j.owner_id<>(select auth.uid()))
);
create policy messages_read on public.one_messages for select to authenticated using (
 exists (select 1 from public.one_applications a join public.one_jobs j on j.id=a.job_id
 where a.id=application_id and (a.applicant_id=(select auth.uid()) or j.owner_id=(select auth.uid())))
);
create policy messages_insert on public.one_messages for insert to authenticated with check (
 sender_id=(select auth.uid()) and exists (select 1 from public.one_applications a join public.one_jobs j on j.id=a.job_id
 where a.id=application_id and (a.applicant_id=(select auth.uid()) or j.owner_id=(select auth.uid())))
);
create policy reports_insert on public.one_reports for insert to authenticated with check (
 reporter_id=(select auth.uid()) and (job_id is not null or reported_user is not null)
);
commit;
