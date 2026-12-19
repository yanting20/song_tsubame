-- Supabase SQL Editor: create the anonymous public guestbook table.
create table if not exists public.guestbook_messages (
  id uuid primary key default gen_random_uuid(),
  nickname text not null default '匿名訪客',
  message text not null,
  created_at timestamptz not null default now(),
  constraint guestbook_nickname_length check (char_length(nickname) between 1 and 30),
  constraint guestbook_message_length check (char_length(btrim(message)) between 1 and 500)
);

create index if not exists guestbook_messages_created_at_idx
  on public.guestbook_messages (created_at desc);

alter table public.guestbook_messages enable row level security;
revoke all on table public.guestbook_messages from anon, authenticated;
grant select, insert on table public.guestbook_messages to anon;

drop policy if exists "Anyone can read guestbook" on public.guestbook_messages;
create policy "Anyone can read guestbook"
  on public.guestbook_messages for select to anon
  using (true);

drop policy if exists "Anyone can post anonymous messages" on public.guestbook_messages;
create policy "Anyone can post anonymous messages"
  on public.guestbook_messages for insert to anon
  with check (
    nickname = '匿名訪客'
    and char_length(btrim(message)) between 1 and 500
  );
