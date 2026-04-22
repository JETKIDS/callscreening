import 'customers_local.dart';

class CallLogsTable extends LocalTableDefinition {
  const CallLogsTable() : super('call_logs');

  @override
  List<LocalColumnDefinition> get columns => const [
        LocalColumnDefinition(name: 'id', type: 'text'),
        LocalColumnDefinition(name: 'tenant_id', type: 'text'),
        LocalColumnDefinition(name: 'incoming_number_raw', type: 'text'),
        LocalColumnDefinition(name: 'incoming_number_normalized', type: 'text', nullable: true),
        LocalColumnDefinition(name: 'match_type', type: 'text'),
        LocalColumnDefinition(name: 'matched_customer_ids_json', type: 'text'),
        LocalColumnDefinition(name: 'created_at', type: 'datetime'),
      ];
}
