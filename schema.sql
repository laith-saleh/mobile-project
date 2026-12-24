begin;
create table public.courses (
 id integer generated always as identity primary key,
 user_id uuid not null default auth.uid() references auth.users on delete cascade,
 name text not null check (trim(name) <> ''),
 code text not null check (trim(code) <> ''),
 instructor text not null check (trim(instructor) <> ''),
 description text not null default '',
 color integer not null default 0 check (color between 0 and 3)
);
create index courses_owner on public.courses(user_id);
create table public.entries (
 id integer generated always as identity primary key,
 course_id integer not null references public.courses on delete cascade,
 title text not null check (trim(title) <> ''),
 content text not null check (trim(content) <> ''),
 type text not null check (type in ('Lecture note','Important date','Announcement','Resource','General note')),
 created_at timestamptz not null default now(),
 event_date date,
 is_bookmarked boolean not null default false,
 attachment_path text,
 check (type <> 'Important date' or event_date is not null)
);
create index entries_course on public.entries(course_id);
alter table public.courses enable row level security;
alter table public.entries enable row level security;
revoke all on public.courses, public.entries from anon, public;
grant select, insert, update, delete on public.courses, public.entries to authenticated;
grant usage on sequence public.courses_id_seq, public.entries_id_seq to authenticated;
create policy own_courses on public.courses for all to authenticated
 using (user_id = (select auth.uid()))
 with check (user_id = (select auth.uid()));
create policy own_entries on public.entries for all to authenticated
 using (exists (select 1 from public.courses c where c.id = course_id and c.user_id = (select auth.uid())))
 with check (exists (select 1 from public.courses c where c.id = course_id and c.user_id = (select auth.uid()))
 and (attachment_path is null or split_part(attachment_path,'/',1) = (select auth.uid())::text));

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('notebook-images','notebook-images',false,5242880,array['image/jpeg','image/png','image/webp']);
create policy own_images on storage.objects for all to authenticated
 using (bucket_id = 'notebook-images' and (storage.foldername(name))[1] = (select auth.uid())::text)
 with check (bucket_id = 'notebook-images' and (storage.foldername(name))[1] = (select auth.uid())::text);
commit;
