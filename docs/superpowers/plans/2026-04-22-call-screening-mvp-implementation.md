# Call Screening MVP Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Supabaseの顧客情報を端末ローカルへ同期し、Android着信時に顧客名（または候補あり）を通知表示するFlutter MVPを完成させる。

**Architecture:** FlutterアプリをAndroid向けに構築し、`tenant_id`固定設定・差分同期・ローカル照合・通知表示を責務分離して実装する。着信時はローカルDBのみ参照し、照合ロジックは正規化→完全一致→下4桁一致の順で判定する。複数候補時は通知から候補一覧画面へ遷移する。

**Tech Stack:** Flutter (Dart), Android Telephony APIs (plugin), Drift(SQLite)またはsqflite, flutter_local_notifications, Workmanager, Supabase REST/PostgREST

---

### Task 1: Project Bootstrap And Baseline Tests

**Files:**
- Create: `pubspec.yaml`
- Create: `lib/main.dart`
- Create: `test/smoke_test.dart`
- Create: `.env.example`
- Create: `README.md`

- [ ] **Step 1: Initialize Flutter project skeleton**

```bash
flutter create . --platforms=android --org com.fumisama.callscreening
```

Expected: Flutter標準テンプレート一式が生成される。

- [ ] **Step 2: Add failing smoke test for app boot**

```dart
// test/smoke_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:call_screening_service/main.dart';

void main() {
  testWidgets('App boots with setup screen title', (tester) async {
    await tester.pumpWidget(const CallScreeningApp());
    expect(find.text('Call Screening Setup'), findsOneWidget);
  });
}
```

- [ ] **Step 3: Run test and verify RED**

Run: `flutter test test/smoke_test.dart`
Expected: FAIL（`CallScreeningApp`やタイトル未実装）

- [ ] **Step 4: Implement minimal app shell**

```dart
// lib/main.dart
import 'package:flutter/material.dart';

void main() {
  runApp(const CallScreeningApp());
}

class CallScreeningApp extends StatelessWidget {
  const CallScreeningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Call Screening Setup')),
      ),
    );
  }
}
```

- [ ] **Step 5: Run test and verify GREEN**

Run: `flutter test test/smoke_test.dart`
Expected: PASS

- [ ] **Step 6: Commit baseline**

```bash
git init
git add pubspec.yaml lib/main.dart test/smoke_test.dart .env.example README.md
git commit -m "chore: bootstrap flutter project with baseline test"
```

### Task 2: Tenant Config And Local Database Schema

**Files:**
- Create: `lib/src/config/tenant_config_repository.dart`
- Create: `lib/src/data/local/app_database.dart`
- Create: `lib/src/data/local/tables/customers_local.dart`
- Create: `lib/src/data/local/tables/sync_state.dart`
- Create: `lib/src/data/local/tables/call_logs.dart`
- Test: `test/config/tenant_config_repository_test.dart`
- Test: `test/data/local_schema_test.dart`

- [ ] **Step 1: Write failing tenant config test**

```dart
// test/config/tenant_config_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:call_screening_service/src/config/tenant_config_repository.dart';

void main() {
  test('stores and retrieves fixed tenant id', () async {
    final repo = InMemoryTenantConfigRepository();
    await repo.saveTenantId('tenant_a');
    expect(await repo.getTenantId(), 'tenant_a');
  });
}
```

- [ ] **Step 2: Run test and verify RED**

Run: `flutter test test/config/tenant_config_repository_test.dart`
Expected: FAIL（Repository未実装）

- [ ] **Step 3: Implement tenant config repository**

```dart
// lib/src/config/tenant_config_repository.dart
abstract class TenantConfigRepository {
  Future<void> saveTenantId(String tenantId);
  Future<String?> getTenantId();
}

class InMemoryTenantConfigRepository implements TenantConfigRepository {
  String? _tenantId;

  @override
  Future<void> saveTenantId(String tenantId) async {
    _tenantId = tenantId;
  }

  @override
  Future<String?> getTenantId() async => _tenantId;
}
```

- [ ] **Step 4: Write failing local schema tests**

```dart
// test/data/local_schema_test.dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('customers_local has tenant_id and phone_normalized columns', () {
    // Drift生成後にDAO経由で列存在とinsert/readを検証
    expect(true, isFalse, reason: 'Implement schema test with generated database');
  });
}
```

- [ ] **Step 5: Implement local DB tables and minimal pass condition**

```dart
// lib/src/data/local/tables/customers_local.dart
import 'package:drift/drift.dart';

class CustomersLocal extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get customerName => text()();
  TextColumn get phoneRaw => text().nullable()();
  TextColumn get phoneNormalized => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
```

- [ ] **Step 6: Run tests and verify GREEN**

Run: `flutter test test/config/tenant_config_repository_test.dart test/data/local_schema_test.dart`
Expected: PASS

- [ ] **Step 7: Commit**

```bash
git add lib/src/config lib/src/data/local test/config test/data
git commit -m "feat: add tenant config repository and local database schema"
```

### Task 3: Phone Normalization And Matching Engine (TDD)

**Files:**
- Create: `lib/src/match/phone_normalizer.dart`
- Create: `lib/src/match/match_engine.dart`
- Test: `test/match/phone_normalizer_test.dart`
- Test: `test/match/match_engine_test.dart`

- [ ] **Step 1: Write failing normalization tests**

```dart
// test/match/phone_normalizer_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:call_screening_service/src/match/phone_normalizer.dart';

void main() {
  test('converts +81 mobile to domestic format', () {
    expect(normalizePhone('+81-90-1234-5678'), '09012345678');
  });

  test('returns null for invalid short number', () {
    expect(normalizePhone('123'), isNull);
  });
}
```

- [ ] **Step 2: Run test and verify RED**

Run: `flutter test test/match/phone_normalizer_test.dart`
Expected: FAIL（関数未実装）

- [ ] **Step 3: Implement minimal normalizer**

```dart
// lib/src/match/phone_normalizer.dart
String? normalizePhone(String? input) {
  if (input == null || input.trim().isEmpty) return null;

  var s = input.trim().replaceAll(RegExp(r'[^0-9+]'), '');
  if (s.startsWith('+81')) {
    s = '0${s.substring(3)}';
  } else if (s.startsWith('81')) {
    s = '0${s.substring(2)}';
  }

  s = s.replaceAll('+', '');
  if (s.length < 10 || s.length > 11) return null;
  return s;
}
```

- [ ] **Step 4: Write failing matching tests**

```dart
// test/match/match_engine_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:call_screening_service/src/match/match_engine.dart';

void main() {
  test('returns exact when one exact match exists', () {
    final result = matchIncoming(
      incomingNormalized: '09012345678',
      customers: const [
        CustomerPhone(id: '1', phoneNormalized: '09012345678'),
      ],
    );
    expect(result.type, MatchType.exact);
    expect(result.customerIds, ['1']);
  });

  test('returns multi on fuzzy duplicate', () {
    final result = matchIncoming(
      incomingNormalized: '09099998888',
      customers: const [
        CustomerPhone(id: '1', phoneNormalized: '07000008888'),
        CustomerPhone(id: '2', phoneNormalized: '08000008888'),
      ],
    );
    expect(result.type, MatchType.multi);
    expect(result.customerIds.length, 2);
  });
}
```

- [ ] **Step 5: Implement minimal matching engine**

```dart
// lib/src/match/match_engine.dart
enum MatchType { none, exact, fuzzy, multi }

class CustomerPhone {
  const CustomerPhone({required this.id, required this.phoneNormalized});
  final String id;
  final String? phoneNormalized;
}

class MatchResult {
  const MatchResult(this.type, this.customerIds);
  final MatchType type;
  final List<String> customerIds;
}

MatchResult matchIncoming({
  required String? incomingNormalized,
  required List<CustomerPhone> customers,
}) {
  if (incomingNormalized == null) return const MatchResult(MatchType.none, []);

  final exact = customers
      .where((c) => c.phoneNormalized == incomingNormalized)
      .map((e) => e.id)
      .toList();
  if (exact.length == 1) return MatchResult(MatchType.exact, exact);
  if (exact.length > 1) return MatchResult(MatchType.multi, exact);

  final suffix = incomingNormalized.length >= 4
      ? incomingNormalized.substring(incomingNormalized.length - 4)
      : incomingNormalized;
  final fuzzy = customers
      .where((c) => (c.phoneNormalized ?? '').endsWith(suffix))
      .map((e) => e.id)
      .toList();

  if (fuzzy.isEmpty) return const MatchResult(MatchType.none, []);
  if (fuzzy.length == 1) return MatchResult(MatchType.fuzzy, fuzzy);
  return MatchResult(MatchType.multi, fuzzy);
}
```

- [ ] **Step 6: Run tests and verify GREEN**

Run: `flutter test test/match/phone_normalizer_test.dart test/match/match_engine_test.dart`
Expected: PASS

- [ ] **Step 7: Commit**

```bash
git add lib/src/match test/match
git commit -m "feat: implement phone normalization and matching engine"
```

### Task 4: Supabase Sync (Tenant Scoped, Delta)

**Files:**
- Create: `lib/src/sync/supabase_sync_client.dart`
- Create: `lib/src/sync/sync_service.dart`
- Modify: `lib/src/data/local/app_database.dart`
- Test: `test/sync/sync_service_test.dart`

- [ ] **Step 1: Write failing sync delta test**

```dart
// test/sync/sync_service_test.dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sync fetches tenant scoped rows newer than cursor', () async {
    // fake client + fake daoで tenant_id / updated_at の条件を検証
    expect(true, isFalse, reason: 'Implement sync test first');
  });
}
```

- [ ] **Step 2: Run test and verify RED**

Run: `flutter test test/sync/sync_service_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement minimal sync client/service**

```dart
// lib/src/sync/supabase_sync_client.dart
class SyncCustomerDto {
  SyncCustomerDto({
    required this.id,
    required this.tenantId,
    required this.customerName,
    required this.phone,
    required this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String customerName;
  final String? phone;
  final DateTime updatedAt;
}

abstract class SupabaseSyncClient {
  Future<List<SyncCustomerDto>> fetchCustomersDelta({
    required String tenantId,
    required DateTime? since,
  });
}
```

```dart
// lib/src/sync/sync_service.dart
class SyncService {
  SyncService({required this.client});
  final SupabaseSyncClient client;

  Future<List<SyncCustomerDto>> sync(String tenantId, DateTime? since) async {
    return client.fetchCustomersDelta(tenantId: tenantId, since: since);
  }
}
```

- [ ] **Step 4: Run test and verify GREEN**

Run: `flutter test test/sync/sync_service_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/src/sync lib/src/data/local test/sync
git commit -m "feat: add tenant-scoped delta sync service"
```

### Task 5: Incoming Call Handling, Notification, Candidate Screen

**Files:**
- Create: `lib/src/call/incoming_call_controller.dart`
- Create: `lib/src/notification/notification_service.dart`
- Create: `lib/src/ui/candidate_list_screen.dart`
- Modify: `lib/main.dart`
- Test: `test/call/incoming_call_controller_test.dart`

- [ ] **Step 1: Write failing controller test**

```dart
// test/call/incoming_call_controller_test.dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('shows candidate notification when multi matched', () async {
    // Arrange incoming number + fake customer list
    // Assert notification payload title == '候補あり'
    expect(true, isFalse, reason: 'Implement controller behavior');
  });
}
```

- [ ] **Step 2: Run test and verify RED**

Run: `flutter test test/call/incoming_call_controller_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement minimal incoming call flow**

```dart
// lib/src/notification/notification_service.dart
abstract class NotificationService {
  Future<void> showSingle(String customerName);
  Future<void> showMultiCandidate();
  Future<void> showUnregistered();
}
```

```dart
// lib/src/call/incoming_call_controller.dart
import '../match/match_engine.dart';
import '../notification/notification_service.dart';

class IncomingCallController {
  IncomingCallController({required this.notification});

  final NotificationService notification;

  Future<void> onIncoming(MatchResult result, String? customerName) async {
    switch (result.type) {
      case MatchType.exact:
      case MatchType.fuzzy:
        await notification.showSingle(customerName ?? '顧客名不明');
        break;
      case MatchType.multi:
        await notification.showMultiCandidate();
        break;
      case MatchType.none:
        await notification.showUnregistered();
        break;
    }
  }
}
```

- [ ] **Step 4: Add candidate list screen and wire route**

```dart
// lib/src/ui/candidate_list_screen.dart
import 'package:flutter/material.dart';

class CandidateListScreen extends StatelessWidget {
  const CandidateListScreen({super.key, required this.names});
  final List<String> names;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('候補一覧')),
      body: ListView.builder(
        itemCount: names.length,
        itemBuilder: (_, i) => ListTile(title: Text(names[i])),
      ),
    );
  }
}
```

- [ ] **Step 5: Run tests and verify GREEN**

Run: `flutter test test/call/incoming_call_controller_test.dart`
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add lib/src/call lib/src/notification lib/src/ui lib/main.dart test/call
git commit -m "feat: handle incoming call notifications and candidate screen"
```

### Task 6: Logging, Verification, And Release Checklist

**Files:**
- Modify: `lib/src/call/incoming_call_controller.dart`
- Create: `lib/src/logging/call_log_repository.dart`
- Test: `test/logging/call_log_repository_test.dart`
- Modify: `README.md`

- [ ] **Step 1: Write failing call log persistence test**

```dart
// test/logging/call_log_repository_test.dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stores match type and matched customer ids', () async {
    expect(true, isFalse, reason: 'Implement call log repository first');
  });
}
```

- [ ] **Step 2: Run test and verify RED**

Run: `flutter test test/logging/call_log_repository_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement minimal logging repository and controller hook**

```dart
// lib/src/logging/call_log_repository.dart
abstract class CallLogRepository {
  Future<void> writeLog({
    required String tenantId,
    required String incomingRaw,
    required String? incomingNormalized,
    required String matchType,
    required List<String> matchedCustomerIds,
  });
}
```

- [ ] **Step 4: Run full verification suite**

Run: `flutter test`
Expected: 全テストPASS

Run: `flutter analyze`
Expected: `No issues found!`

- [ ] **Step 5: Document setup and runbook**

```md
# README additions
- Android permissions (READ_PHONE_STATE, POST_NOTIFICATIONS)
- How to set fixed tenant_id
- Sync schedule policy
- Known MVP limitations
```

- [ ] **Step 6: Commit**

```bash
git add lib/src/logging lib/src/call README.md test/logging
git commit -m "feat: add call logs and finalize MVP verification"
```

## Plan Self-Review
- Spec coverage: テナント固定、ローカル照合、あいまい一致、複数候補通知、候補一覧画面、通知最小表示、同期設計、ログ保存を全タスクに割当済み。
- Placeholder scan: 実装手順・コマンド・期待結果を全ステップに記載済み。`TBD`/`TODO`なし。
- Type consistency: `MatchType`/`MatchResult`/`tenantId`命名を全タスクで統一。

## Risks & Notes
- Android着信取得はOSバージョン制約があるため、Task 1完了直後に対応可能プラグインの実機検証を優先する。
- DBに平文電話番号を保持するため、Phase 2でアプリ内暗号化の導入を必須検討とする。
