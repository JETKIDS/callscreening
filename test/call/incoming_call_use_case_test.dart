import 'package:call_screening_service/src/call/customer_directory.dart';
import 'package:call_screening_service/src/call/incoming_call_controller.dart';
import 'package:call_screening_service/src/call/incoming_call_use_case.dart';
import 'package:call_screening_service/src/config/tenant_config_repository.dart';
import 'package:call_screening_service/src/data/local/app_database.dart';
import 'package:call_screening_service/src/notification/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('processes exact match and shows exact notification', () async {
    final tenantRepository = TenantConfigRepository(database: AppDatabase());
    await tenantRepository.saveTenantId('tenant-1');

    final notification = _RecordingNotificationService();
    final controller = IncomingCallController(notificationService: notification);
    final useCase = IncomingCallUseCase(
      tenantConfigRepository: tenantRepository,
      customerDirectory: _FakeCustomerDirectory(
        customers: const [
          CustomerRecord(
            id: 'c1',
            name: 'Acme Inc',
            phoneNormalized: '09012345678',
          ),
        ],
      ),
      incomingCallController: controller,
    );

    await useCase.processIncomingNumber('+81-90-1234-5678');

    expect(notification.events, ['exact:Acme Inc']);
  });

  test('processes multi match and shows candidate notification', () async {
    final tenantRepository = TenantConfigRepository(database: AppDatabase());
    await tenantRepository.saveTenantId('tenant-1');

    final notification = _RecordingNotificationService();
    final controller = IncomingCallController(notificationService: notification);
    final useCase = IncomingCallUseCase(
      tenantConfigRepository: tenantRepository,
      customerDirectory: _FakeCustomerDirectory(
        customers: const [
          CustomerRecord(
            id: 'c1',
            name: 'Alpha',
            phoneNormalized: '07000008888',
          ),
          CustomerRecord(
            id: 'c2',
            name: 'Beta',
            phoneNormalized: '08000008888',
          ),
        ],
      ),
      incomingCallController: controller,
    );

    await useCase.processIncomingNumber('09099998888');

    expect(notification.events, ['candidates:Alpha,Beta']);
  });
}

class _FakeCustomerDirectory implements CustomerDirectory {
  _FakeCustomerDirectory({required this.customers});

  final List<CustomerRecord> customers;

  @override
  Future<List<CustomerRecord>> getCustomersByTenant(String tenantId) async {
    return customers;
  }
}

class _RecordingNotificationService implements NotificationService {
  final List<String> events = [];

  @override
  Future<void> showCandidateNotification(List<String> candidateNames) async {
    events.add('candidates:${candidateNames.join(',')}');
  }

  @override
  Future<void> showExactCustomer(String customerName) async {
    events.add('exact:$customerName');
  }

  @override
  Future<void> showFuzzyCustomer(String customerName) async {
    events.add('fuzzy:$customerName');
  }

  @override
  Future<void> showUnregistered() async {
    events.add('unregistered');
  }
}
