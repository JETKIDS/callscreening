enum MatchType { none, exact, fuzzy, multi }

class CustomerPhone {
  const CustomerPhone({
    required this.id,
    required this.phoneNormalized,
  });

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
  if (incomingNormalized == null) {
    return const MatchResult(MatchType.none, []);
  }

  final exactMatches = customers
      .where((customer) => customer.phoneNormalized == incomingNormalized)
      .map((customer) => customer.id)
      .toList();

  if (exactMatches.length == 1) {
    return MatchResult(MatchType.exact, exactMatches);
  }

  if (exactMatches.length > 1) {
    return MatchResult(MatchType.multi, exactMatches);
  }

  final suffix = incomingNormalized.length >= 4
      ? incomingNormalized.substring(incomingNormalized.length - 4)
      : incomingNormalized;

  final fuzzyMatches = customers
      .where((customer) => (customer.phoneNormalized ?? '').endsWith(suffix))
      .map((customer) => customer.id)
      .toList();

  if (fuzzyMatches.isEmpty) {
    return const MatchResult(MatchType.none, []);
  }

  if (fuzzyMatches.length == 1) {
    return MatchResult(MatchType.fuzzy, fuzzyMatches);
  }

  return MatchResult(MatchType.multi, fuzzyMatches);
}
