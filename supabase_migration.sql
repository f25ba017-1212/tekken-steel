-- =====================================================================
-- 鐵建 現場ポータル：行単位保存（テーブル分割）マイグレーション
-- Supabase ダッシュボード → SQL Editor に貼り付けて「Run」してください。
-- 何度実行しても安全です（if not exists / drop policy if exists）。
-- 旧テーブル portal_data は削除しません（初回アクセス時に自動移行されます）。
-- =====================================================================

-- 1) 一覧系機能（ヒヤリハット・マニュアル・校正・製造ミス・資格・工具・改善提案 など）
--    「1行 = 1レコード」。version で同じ行の同時編集を検出します。
create table if not exists portal_rows (
  id          text primary key,
  section     text   not null,
  pos         bigint not null default 0,
  cells       jsonb  not null,
  version     int    not null default 1,
  updated_by  text,
  updated_at  timestamptz not null default now()
);
create index if not exists portal_rows_section_pos on portal_rows (section, pos);

-- 2) 掲示板：「1投稿 = 1レコード」。リアクションは portal_react() で加算
create table if not exists portal_board (
  id          text primary key,
  data        jsonb not null,
  reactions   jsonb not null default '{"smile":0,"thanks":0,"nice":0}',
  version     int   not null default 1,
  updated_by  text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists portal_board_created on portal_board (created_at desc);

-- 3) 設定：メニュー(cards)・お知らせ(notices)・朝礼ローテーション(rotation)・各機能の説明文(sec:xxx)
create table if not exists portal_config (
  key         text primary key,
  value       jsonb not null,
  version     int   not null default 1,
  updated_by  text,
  updated_at  timestamptz not null default now()
);

-- updated_at を自動更新
create or replace function portal_touch() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
drop trigger if exists portal_rows_touch   on portal_rows;
drop trigger if exists portal_board_touch  on portal_board;
drop trigger if exists portal_config_touch on portal_config;
create trigger portal_rows_touch   before update on portal_rows   for each row execute function portal_touch();
create trigger portal_board_touch  before update on portal_board  for each row execute function portal_touch();
create trigger portal_config_touch before update on portal_config for each row execute function portal_touch();

-- リアクションを「サーバー側で」加算（同時に押されても数が消えない）
create or replace function portal_react(p_id text, p_type text, p_delta int)
returns jsonb language sql security invoker as $$
  update portal_board
     set reactions = jsonb_set(
           reactions, array[p_type],
           to_jsonb(greatest(0, coalesce((reactions->>p_type)::int, 0) + p_delta)))
   where id = p_id and p_type in ('smile','thanks','nice')
  returning reactions;
$$;

-- 4) ログイン済みの人だけ読み書き可能（RLS）
alter table portal_rows   enable row level security;
alter table portal_board  enable row level security;
alter table portal_config enable row level security;

do $$
declare t text;
begin
  foreach t in array array['portal_rows','portal_board','portal_config'] loop
    execute format('drop policy if exists "auth all" on %I', t);
    execute format('create policy "auth all" on %I for all using (auth.role() = ''authenticated'') with check (auth.role() = ''authenticated'')', t);
  end loop;
end $$;

-- 5) リアルタイム反映
do $$
declare t text;
begin
  foreach t in array array['portal_rows','portal_board','portal_config'] loop
    if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and tablename=t) then
      execute format('alter publication supabase_realtime add table %I', t);
    end if;
  end loop;
end $$;

-- ※ 旧 portal_data の RLS は変更しません（既に「ログイン済みのみ」の設定のはずです）。
