# Android 10+ Incoming Call Integration Design

## Goal
Android 10+ 端末で着信イベントを取得し、Flutter側の既存照合ロジックへ接続する。再起動後も自動復帰する。

## Decisions
- 検知主軸: Android `CallScreeningService`
- Flutter連携: `EventChannel` (`call_screening_service/incoming_calls`)
- 受信後処理: Flutterで `normalize -> match -> IncomingCallController`
- 復帰: `BOOT_COMPLETED` / `MY_PACKAGE_REPLACED` 受信
- 対象OS: Android 10+

## Android Components
- `CallScreeningBridgeService`: 着信番号を取得してアプリ内Broadcast＋SharedPreferencesへ保存
- `IncomingCallBootReceiver`: 端末起動/再配置時の復帰フック
- `MainActivity`: Broadcastを `EventChannel` で Flutterへ中継

## Flutter Components
- `CallEventChannel`: EventChannel wrapper
- `IncomingCallUseCase`: tenant取得、正規化、照合、通知分岐
- `CustomerDirectory` abstraction: tenant単位で照合対象顧客を取得

## Permissions
- `READ_PHONE_STATE`
- `RECEIVE_BOOT_COMPLETED`
- `POST_NOTIFICATIONS` (Android 13+)
- Service permission: `android.permission.BIND_SCREENING_SERVICE`

## Risks
- Call screening role未付与時は着信イベントを受け取れない
- 背景起動制約により、通知表示の詳細は端末設定依存
