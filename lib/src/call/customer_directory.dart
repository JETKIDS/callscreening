class CustomerRecord {
  const CustomerRecord({
    required this.id,
    required this.name,
    required this.phoneNormalized,
  });

  final String id;
  final String name;
  final String? phoneNormalized;
}

abstract class CustomerDirectory {
  Future<List<CustomerRecord>> getCustomersByTenant(String tenantId);
}

class EmptyCustomerDirectory implements CustomerDirectory {
  @override
  Future<List<CustomerRecord>> getCustomersByTenant(String tenantId) async {
    return const [];
  }
}
