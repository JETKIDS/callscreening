abstract class LocalTableDefinition {
  const LocalTableDefinition(this.name);

  final String name;
}

class CustomersLocalTable extends LocalTableDefinition {
  const CustomersLocalTable() : super('customers_local');
}
