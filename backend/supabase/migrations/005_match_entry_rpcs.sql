-- ─────────────────────────────────────────────────────────────
-- Migration 005: Match Entry RPCs
-- Cung cấp API cho màn hình lên lịch trận đấu
-- ─────────────────────────────────────────────────────────────

-- ─── 1. Mở rộng bảng match thêm các trường từ design ───────
ALTER TABLE public.match
  ADD COLUMN IF NOT EXISTS best_of        smallint  NOT NULL DEFAULT 3,
  ADD COLUMN IF NOT EXISTS points_per_set smallint  NOT NULL DEFAULT 21,
  ADD COLUMN IF NOT EXISTS hawkeye        boolean   NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS broadcast      boolean   NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS coaching       boolean   NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS session        text      NOT NULL DEFAULT 'afternoon' CHECK (session IN ('morning','afternoon','evening')),
  ADD COLUMN IF NOT EXISTS duration_min   smallint  NOT NULL DEFAULT 75,
  ADD COLUMN IF NOT EXISTS referee        text,
  ADD COLUMN IF NOT EXISTS line_judge     text,
  ADD COLUMN IF NOT EXISTS notes          text,
  ADD COLUMN IF NOT EXISTS published_at   timestamptz;

-- ─── 2. RPC: Lấy danh sách cầu thủ để search ────────────────
CREATE OR REPLACE FUNCTION public.get_players_list(search_query text DEFAULT '')
RETURNS TABLE (
  id          uuid,
  full_name   text,
  country     text,
  seed        int,
  world_rank  int,
  handedness  text,
  age         int
)
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
  SELECT
    p.id,
    p.full_name,
    p.country,
    p.seed,
    p.world_rank,
    p.handedness::text,
    p.age
  FROM public.player p
  WHERE
    search_query = ''
    OR p.full_name ILIKE '%' || search_query || '%'
    OR p.country   ILIKE '%' || search_query || '%'
    OR p.seed::text = search_query
  ORDER BY p.seed ASC NULLS LAST, p.world_rank ASC
  LIMIT 50;
$$;

GRANT EXECUTE ON FUNCTION public.get_players_list(text) TO authenticated, anon;

-- ─── 3. RPC: Lấy danh sách sân ───────────────────────────────
CREATE OR REPLACE FUNCTION public.get_courts_list()
RETURNS TABLE (
  id        uuid,
  name      text,
  capacity  int,
  is_centre boolean
)
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
  SELECT id, name, capacity, is_centre
  FROM public.court
  ORDER BY is_centre DESC, capacity DESC;
$$;

GRANT EXECUTE ON FUNCTION public.get_courts_list() TO authenticated, anon;

-- ─── 4. RPC: Tạo trận đấu mới ────────────────────────────────
CREATE OR REPLACE FUNCTION public.create_match(
  p_player_a_id     uuid,
  p_player_b_id     uuid,
  p_court_id        uuid,
  p_discipline      text,
  p_round           text,
  p_scheduled_at    timestamptz,
  p_best_of         smallint  DEFAULT 3,
  p_points_per_set  smallint  DEFAULT 21,
  p_hawkeye         boolean   DEFAULT true,
  p_broadcast       boolean   DEFAULT true,
  p_coaching        boolean   DEFAULT false,
  p_session         text      DEFAULT 'afternoon',
  p_duration_min    smallint  DEFAULT 75,
  p_referee         text      DEFAULT NULL,
  p_line_judge      text      DEFAULT NULL,
  p_notes           text      DEFAULT NULL,
  p_publish         boolean   DEFAULT false
)
RETURNS TABLE (match_id uuid, status text)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_id uuid;
BEGIN
  -- Kiểm tra 2 cầu thủ không trùng
  IF p_player_a_id = p_player_b_id THEN
    RETURN QUERY SELECT NULL::uuid, 'error:same_player';
    RETURN;
  END IF;

  INSERT INTO public.match (
    player_a_id, player_b_id, court_id,
    discipline, round, scheduled_at,
    best_of, points_per_set,
    hawkeye, broadcast, coaching,
    session, duration_min,
    referee, line_judge, notes,
    status, published_at
  ) VALUES (
    p_player_a_id, p_player_b_id, p_court_id,
    p_discipline::discipline_enum,
    p_round::match_round_enum,
    p_scheduled_at,
    p_best_of, p_points_per_set,
    p_hawkeye, p_broadcast, p_coaching,
    p_session, p_duration_min,
    p_referee, p_line_judge, p_notes,
    CASE WHEN p_publish THEN 'scheduled'::match_status_enum ELSE 'draft'::match_status_enum END,
    CASE WHEN p_publish THEN now() ELSE NULL END
  )
  RETURNING id INTO v_id;

  RETURN QUERY SELECT v_id, CASE WHEN p_publish THEN 'published' ELSE 'draft' END;
END;
$$;

GRANT EXECUTE ON FUNCTION public.create_match TO authenticated;

-- ─── 5. RPC: Lấy thống kê dashboard ─────────────────────────
CREATE OR REPLACE FUNCTION public.get_schedule_stats()
RETURNS TABLE (
  total_players  bigint,
  total_courts   bigint,
  matches_week   bigint,
  draft_count    bigint
)
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
  SELECT
    (SELECT count(*) FROM public.player)                                             AS total_players,
    (SELECT count(*) FROM public.court)                                              AS total_courts,
    (SELECT count(*) FROM public.match
      WHERE scheduled_at >= date_trunc('week', now())
        AND scheduled_at <  date_trunc('week', now()) + interval '7 days')           AS matches_week,
    (SELECT count(*) FROM public.match WHERE status = 'draft')                      AS draft_count;
$$;

GRANT EXECUTE ON FUNCTION public.get_schedule_stats() TO authenticated, anon;
