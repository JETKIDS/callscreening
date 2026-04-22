abstract class LocalTableDefinition {
  const LocalTableDefinition(this.name);

  final String name;

  List<LocalColumnDefinition> get columns;
}

class LocalColumnDefinition {
  const LocalColumnDefinition({
    required this.name,
    required this.type,
    this.nullable = false,
  });

  final String name;
  final String type;
  final bool nullable;
}

class CustomersLocalTable extends LocalTableDefinition {
  const CustomersLocalTable() : super('customers_local');

  @override
  List<LocalColumnDefinition> get columns => const [
        LocalColumnDefinition(name: 'id', type: 'text'),
        LocalColumnDefinition(name: 'tenant_id', type: 'text'),
        LocalColumnDefinition(name: 'customer_name', type: 'text'),
        LocalColumnDefinition(name: 'phone_raw', type: 'text', nullable: true),
        LocalColumnDefinition(name: 'phone_normalized', type: 'text', nullable: true),
        LocalColumnDefinition(name: 'updated_at', type: 'datetime'),
      ];
}
