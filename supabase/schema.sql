-- 나의 일본어 단어장: 별표와 보기 설정 저장용 테이블
-- Supabase 대시보드 > SQL Editor에 전체를 붙여넣고 Run 하세요.

create table if not exists public.vocab_stars (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  word_id text not null,
  created_at timestamptz not null default now(),
  primary key (user_id, word_id)
);

create table if not exists public.vocab_settings (
  user_id uuid primary key default auth.uid() references auth.users on delete cascade,
  concealed boolean not null default true,
  kana_concealed boolean not null default true,
  updated_at timestamptz not null default now()
);

alter table public.vocab_stars enable row level security;
alter table public.vocab_settings enable row level security;

-- 로그인한 본인 데이터만 읽고 쓸 수 있음
drop policy if exists "own stars" on public.vocab_stars;
create policy "own stars" on public.vocab_stars
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "own settings" on public.vocab_settings;
create policy "own settings" on public.vocab_settings
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- 로그인한 사용자(authenticated)에게 테이블 사용 권한 부여 (익명 사용자는 접근 불가)
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.vocab_stars to authenticated;
grant select, insert, update, delete on public.vocab_settings to authenticated;
