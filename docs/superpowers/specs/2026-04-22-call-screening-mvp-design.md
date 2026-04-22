# Call Screening MVP Design (Flutter + Android)

## 1. Goal
Android端末への着信時、端末内データを用いて顧客名を通知表示する。データソースはSupabase上の`customers`テーブルで、`customers.phone`を電話番号照合キーとして扱う。テナント分離は必須とし、端末固定`tenant_id`で照合する。

## 2. Scope (MVP)
- 対象OS: Android
- 対象アプリ: Flutter
- 表示: 通知に顧客名のみ表示
- 照合方式: 端末ローカルDB照合（オンライン照合なし）
- 複数候補時: 通知は「候補あり」、タップで候補一覧画面へ遷移

非対象（MVP外）
- 着信中の全画面オーバーレイ表示
- 未ヒット時のリアルタイムAPI照合
- CRM編集機能

## 3. Key Decisions
1. テナント識別は「端末固定`tenant_id`」を採用する。
2. 照合は「あいまい検索あり」を採用する。
3. 複数候補は1件強制表示せず、候補一覧に誘導する。
4. 個人情報露出を抑えるため通知本文は顧客名のみとする。
5. 着信時の応答速度を優先し、着信時はローカルDBのみ参照する。

## 4. Architecture
- Flutter App
  - Call Listener層: Androidの着信イベントを受信
  - Match Engine層: 電話番号正規化・一致判定
  - Notification層: 通知生成・タップ遷移
  - Local Storage層: SQLite/Isar等に顧客ミラーを保持
  - Sync層: Supabase→端末への定期差分同期
- Supabase
  - `customers`（主利用: `phone`, `customer_name`, `tenant_id`, `updated_at`）

## 5. Data Model (Local)
### 5.1 customers_local
- `id` (int/string): サーバー顧客ID
- `tenant_id` (string)
- `customer_name` (string)
- `phone_raw` (string?)
- `phone_normalized` (string?)
- `updated_at` (datetime)

### 5.2 sync_state
- `tenant_id` (string)
- `last_synced_at` (datetime)
- `sync_status` (enum: success/failed/running)
- `last_error` (string?)

### 5.3 call_logs
- `id`
- `tenant_id`
- `incoming_number_raw`
- `incoming_number_normalized`
- `match_type` (none/exact/fuzzy/multi)
- `matched_customer_ids` (json)
- `created_at`

## 6. Number Normalization & Matching
### 6.1 Normalization Rules
- 入力から数字以外を除去する（`+81`判定のため、先頭`+`のみ一時的に許容して判定後に除去）
- 国内形式寄せ:
  - `+81xxxxxxxxx` は先頭`0`形式へ変換
  - 先頭`81`（国番号のみ）も国内形式へ寄せる
- 内線文字列や不正長は照合対象外（`none`）

### 6.2 Matching Priority
1. 完全一致: `phone_normalized == incoming_normalized`
2. あいまい一致: 下4桁一致（候補抽出）
3. 候補0件: 未登録
4. 候補2件以上: `multi`

## 7. Sync Design
- 同期契機:
  - アプリ起動時
  - 定期バックグラウンド（WorkManager相当）
- 同期単位:
  - `tenant_id`一致データのみ
  - `updated_at > last_synced_at` の差分取得
- 同期失敗時:
  - 既存ローカルデータで継続運用
  - `sync_state.last_error`へ記録

## 8. UX Flow
1. 着信イベント受信
2. 番号正規化
3. ローカル照合
4. 通知表示
   - 1件一致: 顧客名を表示
   - 複数一致: 「候補あり」を表示
   - 未一致: 「未登録番号」
5. 通知タップ
   - 複数一致時は候補一覧画面
   - 1件一致時は顧客詳細画面（MVPでは簡易情報）

## 9. Security / Privacy
- テナント越境防止: 端末固定`tenant_id`で必ずフィルタ
- ログ最小化: 通知には顧客名のみ
- 端末紛失リスク対策: MVPではOS標準の端末暗号化を前提とし、アプリ内DB暗号化はPhase 2で導入する

## 10. Error Handling
- 着信番号未取得: 通知は汎用文言＋ログ記録
- DB参照失敗: 通知は「照合失敗」、アプリ再同期を促す
- 同期失敗: 次回同期まで既存キャッシュを使用

## 11. Testing Strategy
- Unit
  - 番号正規化（`+81`, ハイフン混在, 空値）
  - 一致ロジック（exact/fuzzy/multi/none）
- Integration
  - 同期差分反映
  - 着信イベント→照合→通知の一連フロー
- Manual
  - 実機で通知表示確認
  - マルチ候補遷移確認

## 12. Open Items (MVP移行前に確定)
- Flutterプラグイン選定（着信イベント取得の方式）
- ローカルDB実装（SQLite or Isar）
- バックグラウンド同期頻度（運用要件に応じて設定）

## 13. Out-of-Scope Roadmap
- 着信中フルスクリーン表示（Phase 2）
- 未ヒット時のみオンライン補完照合（Phase 2）
- 表示項目追加（会社名・タグ等）（Phase 3）
