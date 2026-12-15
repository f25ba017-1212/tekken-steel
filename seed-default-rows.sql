-- Tekken v2: DEFAULTの初期行を新テーブルへ入れる（マニュアル5件・朝礼5件・熱中症5件）
-- 理由: initializeCloudは旧portal_dataのセクションが存在したためDEFAULT行を採用せず、
-- 旧サンプル行だけを除外した結果、新テーブルが空になった。このSQLでDEFAULT行を補う。
-- 何度実行しても安全（ON CONFLICT DO NOTHING）。
insert into portal_rows (id, section, pos, cells, version, updated_by) values
  ('seed-manual-0', 'manual', 0, '["安全作業の基本（保護具・整理整頓）", "📄 PDF", "2026/12/16", "manuals/safety-basics.pdf"]'::jsonb, 1, 'seed'),
  ('seed-manual-1', 'manual', 1, '["グラインダー安全作業の注意点", "📄 PDF", "2026/12/16", "manuals/grinder-safety.pdf"]'::jsonb, 1, 'seed'),
  ('seed-manual-2', 'manual', 2, '["玉掛け作業の基本手順", "📄 PDF", "2026/12/16", "manuals/slinging-basics.pdf"]'::jsonb, 1, 'seed'),
  ('seed-manual-3', 'manual', 3, '["溶接作業の安全チェックリスト", "📄 PDF", "2026/12/16", "manuals/welding-safety.pdf"]'::jsonb, 1, 'seed'),
  ('seed-manual-4', 'manual', 4, '["熱中症予防の基本と応急処置", "📄 PDF", "2026/12/16", "manuals/heatstroke-prevention.pdf"]'::jsonb, 1, 'seed'),
  ('seed-morning-0', 'morning', 0, '["朝礼担当", "（自動計算）"]'::jsonb, 1, 'seed'),
  ('seed-morning-1', 'morning', 1, '["安全目標（本日）", "「急がず・焦らず・確認してから」熱中症・落下物に注意"]'::jsonb, 1, 'seed'),
  ('seed-morning-2', 'morning', 2, '["本日の作業予定", "第一工場：H鋼柱 溶接仕上げ\n第二工場：ブラケット穴あけ・バリ取り"]'::jsonb, 1, 'seed'),
  ('seed-morning-3', 'morning', 3, '["危険ポイント", "午後のクレーン点検中は立入禁止エリアに注意"]'::jsonb, 1, 'seed'),
  ('seed-morning-4', 'morning', 4, '["次回朝礼担当", "（自動計算）"]'::jsonb, 1, 'seed'),
  ('seed-heat-0', 'heat', 0, '["本日の最高気温", "API自動取得"]'::jsonb, 1, 'seed'),
  ('seed-heat-1', 'heat', 1, '["WBGT（暑さ指数）", "API自動計算\n（25未満:安全 / 25-28:注意 / 28-31:警戒 / 31以上:危険）"]'::jsonb, 1, 'seed'),
  ('seed-heat-2', 'heat', 2, '["気象警報・注意報（気象庁）", "API自動取得"]'::jsonb, 1, 'seed'),
  ('seed-heat-3', 'heat', 3, '["水分補給の目安", "作業中は20〜30分に1回（コップ1杯約200ml）"]'::jsonb, 1, 'seed'),
  ('seed-heat-4', 'heat', 4, '["体調チェック（本日）", "全員異常なし"]'::jsonb, 1, 'seed')
  on conflict (id) do nothing;
