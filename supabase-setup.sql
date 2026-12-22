-- Supabase > SQL Editor: is poori file mein sirf ek jagah badlav karna hai:
-- neeche  PUT-YOUR-PASSWORD-HERE  ki jagah apna mazboot password likhen (8+ characters), phir Run.
-- Dobara chalane se koi nuqsan nahin.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.records (
  owner uuid not null default auth.uid() references auth.users(id) on delete cascade,
  store text not null, k text not null, d text, v jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (owner, store, k)
);
create index if not exists records_owner_store_d on public.records (owner, store, d);
alter table public.records enable row level security;
drop policy if exists "own rows only" on public.records;
create policy "own rows only" on public.records for all to authenticated
  using (owner = auth.uid()) with check (owner = auth.uid());
revoke all on public.records from anon;

-- Developer ke kaam: sirf imtiazkh2@gmail.com chala sakta hai. Sirf account list aur ginti, school ka data nahin.
create or replace function public.is_dev() returns boolean language sql stable as
$$ select lower(coalesce(auth.jwt()->>'email','')) = 'imtiazkh2@gmail.com' $$;

create or replace function public.dev_users()
returns table(id uuid, email text, created_at timestamptz, last_sign_in_at timestamptz, students bigint, teachers bigint)
language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_dev() then raise exception 'not allowed'; end if;
  return query select u.id, u.email::text, u.created_at, u.last_sign_in_at,
    (select count(*) from public.records r where r.owner = u.id and r.store = 'people' and r.v->>'type' = 'student'),
    (select count(*) from public.records r where r.owner = u.id and r.store = 'people' and r.v->>'type' = 'teacher')
  from auth.users u order by u.created_at desc;
end $$;

create or replace function public.dev_delete_user(uid uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_dev() then raise exception 'not allowed'; end if;
  if uid = auth.uid() then raise exception 'cannot delete yourself'; end if;
  delete from auth.users where id = uid;
end $$;

revoke execute on function public.dev_users(), public.dev_delete_user(uuid) from public, anon;
grant execute on function public.dev_users(), public.dev_delete_user(uuid) to authenticated;

-- Developer account (pehle se bana kar rakhte hain taake koi aur ye email le na sake)
do $$
declare uid uuid := gen_random_uuid(); pw text := 'PUT-YOUR-PASSWORD-HERE';
begin
  if pw = 'PUT-YOUR-PASSWORD-HERE' or length(pw) < 8 then
    raise exception 'Pehle SQL mein PUT-YOUR-PASSWORD-HERE ki jagah apna password (8+ characters) likhen';
  end if;
  if not exists (select 1 from auth.users where email = 'imtiazkh2@gmail.com') then
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
      raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
      confirmation_token, recovery_token, email_change_token_new, email_change)
    values ('00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated', 'imtiazkh2@gmail.com',
      extensions.crypt(pw, extensions.gen_salt('bf')), now(),
      '{"provider":"email","providers":["email"]}', '{}', now(), now(), '', '', '', '');
    insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
    values (gen_random_uuid(), uid, uid::text,
      jsonb_build_object('sub', uid::text, 'email', 'imtiazkh2@gmail.com', 'email_verified', true),
      'email', now(), now(), now());
  end if;
end $$;

-- Purana demo user (admin@example.com) hatana chahen to ye line chalayen (uska data bhi ud jayega):
-- delete from auth.users where email = 'admin@example.com';
