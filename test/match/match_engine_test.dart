import 'package:call_screening_service/src/match/match_engine.dart';

void main() {
  _expectMatch(
    matchIncoming(
      incomingNormalized: '09012345678',
      customers: const [
        CustomerPhone(id: '1', phoneNormalized: '09012345678'),
      ],
    ),
    MatchType.exact,
    ['1'],
    'returns exact when one exact match exists',
  );

  _expectMatch(
    matchIncoming(
      incomingNormalized: '09099995678',
      customers: const [
        CustomerPhone(id: '1', phoneNormalized: '08012345678'),
      ],
    ),
    MatchType.fuzzy,
    ['1'],
    'returns fuzzy when one suffix match exists',
  );

  _expectMatch(
    matchIncoming(
      incomingNormalized: '09077778888',
      customers: const [
        CustomerPhone(id: '1', phoneNormalized: '07000008888'),
        CustomerPhone(id: '2', phoneNormalized: '08011118888'),
      ],
    ),
    MatchType.multi,
    ['1', '2'],
    'returns multi when multiple suffix matches exist',
  );

  _expectMatch(
    matchIncoming(
      incomingNormalized: '09000001111',
      customers: const [
        CustomerPhone(id: '1', phoneNormalized: '07000008888'),
        CustomerPhone(id: '2', phoneNormalized: '08011118889'),
      ],
    ),
    MatchType.none,
    const <String>[],
    'returns none when no candidates exist',
  );
}

void _expectMatch(
  MatchResult actual,
  MatchType expectedType,
  List<String> expectedIds,
  String message,
) {
  if (actual.type != expectedType || !_listEquals(actual.customerIds, expectedIds)) {
    throw StateError(
      '$message: expected ${expectedType.name} $expectedIds, '
      'got ${actual.type.name} ${actual.customerIds}',
    );
  }
}

bool _listEquals(List<String> left, List<String> right) {
  if (left.length != right.length) {
    return false;
  }
  for (var i = 0; i < left.length; i++) {
    if (left[i] != right[i]) {
      return false;
    }
  }
  return true;
}
