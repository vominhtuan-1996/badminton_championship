-- ─────────────────────────────────────────────────────────────────────────────
-- Migration 003: Auto-save user + RLS + JWT 8h
-- Trigger: mỗi khi user đăng ký/đăng nhập OAuth → upsert vào public."user"
-- ─────────────────────────────────────────────────────────────────────────────

-- ── Row Level Security ────────────────────────────────────────────────────────
alter table "user" enable row level security;

-- User chỉ đọc được profile của mình
create policy "user_select_own"
  on "user" for select
  using (auth.uid() = id);

-- User chỉ cập nhật được profile của mình
create policy "user_update_own"
  on "user" for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Service role (backend) có full quyền
create policy "service_role_all"
  on "user" for all
  to service_role
  using (true)
  with check (true);

-- ── Function: upsert user vào public."user" khi auth.users INSERT ─────────────
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_provider  user_provider;
  v_display   text;
begin
  -- Map Supabase provider string → enum
  v_provider := case new.app_metadata->>'provider'
    when 'google'    then 'google'::user_provider
    when 'apple'     then 'apple'::user_provider
    when 'microsoft' then 'microsoft'::user_provider
    else                   'email'::user_provider
  end;

  -- Display name: full_name > name > email prefix
  v_display := coalesce(
    nullif(trim(new.raw_user_meta_data->>'full_name'), ''),
    nullif(trim(new.raw_user_meta_data->>'name'), ''),
    split_part(coalesce(new.email, ''), '@', 1),
    'Người dùng'
  );

  insert into public."user" (id, email, display_name, provider, role, created_at)
  values (
    new.id,
    coalesce(new.email, ''),
    v_display,
    v_provider,
    'fan',
    now()
  )
  on conflict (id) do update set
    email        = excluded.email,
    display_name = case
                     when public."user".display_name = split_part(public."user".email, '@', 1)
                     then excluded.display_name   -- cập nhật nếu vẫn là default
                     else public."user".display_name  -- giữ nguyên nếu đã custom
                   end,
    provider     = excluded.provider;

  return new;
end;
$$;

-- ── Trigger trên auth.users ───────────────────────────────────────────────────
drop trigger if exists on_auth_user_created on auth.users;

create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();
