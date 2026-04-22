import '../data/local/app_database.dart';

class TenantConfigRepository {
  TenantConfigRepository({required AppDatabase database}) : _database = database;

  final AppDatabase _database;

  static const String _tenantIdKey = 'tenant_id';

  Future<void> saveTenantId(String tenantId) async {
    _database.writeConfigValue(_tenantIdKey, tenantId);
  }

  Future<String?> getTenantId() async {
    final value = _database.readConfigValue(_tenantIdKey);
    return value is String ? value : null;
  }
}
