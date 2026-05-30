-- ─────────────────────────────────────────────────────────────────────────────
-- Migration 004: RPC upsert_current_user
-- Flutter gọi sau mỗi lần login thành công để đảm bảo user luôn được lưu
-- (trigger chỉ chạy lần đầu INSERT, RPC này chạy mỗi lần login)
-- ─────────────────────────────────────────────────────────────────────────────

create or replace function public.upsert_current_user()
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id    uuid;
  v_email      text;
  v_provider   user_provider;
  v_display    text;
  v_meta       json;
  v_app_meta   json;
  v_result     json;
begin
  -- Lấy thông tin từ JWT của caller
  v_user_id  := auth.uid();
  if v_user_id is null then
    raise exception 'Not authenticated';
  end if;

  -- Lấy metadata từ auth.users
  select
    email,
    raw_user_meta_data,
    raw_app_meta_data
  into v_email, v_meta, v_app_meta
  from auth.users
  where id = v_user_id;

  -- Map provider
  v_provider := case v_app_meta->>'provider'
    when 'google'    then 'google'::user_provider
    when 'apple'     then 'apple'::user_provider
    when 'microsoft' then 'microsoft'::user_provider
    else                   'email'::user_provider
  end;

  -- Display name
  v_display := coalesce(
    nullif(trim(v_meta->>'full_name'), ''),
    nullif(trim(v_meta->>'name'), ''),
    split_part(coalesce(v_email, ''), '@', 1),
    'Người dùng'
  );

  -- Upsert vào public.user
  insert into public."user" (id, email, display_name, provider, role, created_at)
  values (v_user_id, coalesce(v_email, ''), v_display, v_provider, 'fan', now())
  on conflict (id) do update set
    email        = excluded.email,
    display_name = case
                     when public."user".display_name = split_part(public."user".email, '@', 1)
                          or public."user".display_name = 'Người dùng'
                     then excluded.display_name
                     else public."user".display_name
                   end,
    provider     = excluded.provider;

  -- Trả về user data
  select json_build_object(
    'id',           u.id,
    'email',        u.email,
    'display_name', u.display_name,
    'provider',     u.provider,
    'role',         u.role,
    'avatar_url',   v_meta->>'avatar_url'
  )
  into v_result
  from public."user" u
  where u.id = v_user_id;

  return v_result;
end;
$$;

-- Cho phép authenticated users gọi RPC này
grant execute on function public.upsert_current_user() to authenticated;
