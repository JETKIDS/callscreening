import 'package:call_screening_service/src/config/tenant_config_repository.dart';
import 'package:call_screening_service/src/data/local/app_database.dart';

Future<void> main() async {
  final database = AppDatabase();
  final repository = TenantConfigRepository(database: database);

  await repository.saveTenantId('tenant-123');

  final tenantId = await repository.getTenantId();
  if (tenantId != 'tenant-123') {
    throw StateError('Expected tenant-123, got $tenantId');
  }
}
