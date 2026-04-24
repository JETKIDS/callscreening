import '../config/tenant_config_repository.dart';
import '../match/match_engine.dart';
import '../match/phone_normalizer.dart';
import 'customer_directory.dart';
import 'incoming_call_controller.dart';

class IncomingCallUseCase {
  IncomingCallUseCase({
    required TenantConfigRepository tenantConfigRepository,
    required CustomerDirectory customerDirectory,
    required IncomingCallController incomingCallController,
  }) : _tenantConfigRepository = tenantConfigRepository,
       _customerDirectory = customerDirectory,
       _incomingCallController = incomingCallController;

  final TenantConfigRepository _tenantConfigRepository;
  final CustomerDirectory _customerDirectory;
  final IncomingCallController _incomingCallController;

  Future<void> processIncomingNumber(String rawNumber) async {
    final tenantId = await _tenantConfigRepository.getTenantId();
    if (tenantId == null || tenantId.isEmpty) {
      await _incomingCallController.handleMatch(
        const MatchResult(MatchType.none, []),
      );
      return;
    }

    final normalized = normalizePhone(rawNumber);
    if (normalized == null) {
      await _incomingCallController.handleMatch(
        const MatchResult(MatchType.none, []),
      );
      return;
    }

    final customers = await _customerDirectory.getCustomersByTenant(tenantId);
    final customerPhones =
        customers
            .map(
              (customer) => CustomerPhone(
                id: customer.id,
                phoneNormalized: customer.phoneNormalized,
              ),
            )
            .toList();

    final matchResult = matchIncoming(
      incomingNormalized: normalized,
      customers: customerPhones,
    );

    final nameById = {
      for (final customer in customers) customer.id: customer.name,
    };
    final customerName =
        matchResult.customerIds.isNotEmpty
            ? nameById[matchResult.customerIds.first]
            : null;
    final candidateNames =
        matchResult.customerIds
            .map((id) => nameById[id])
            .whereType<String>()
            .toList();

    await _incomingCallController.handleMatch(
      matchResult,
      customerName: customerName,
      candidateNames: candidateNames,
    );
  }
}
