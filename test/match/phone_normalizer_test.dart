import 'package:call_screening_service/src/match/phone_normalizer.dart';

void main() {
  _expectEqual(
    normalizePhone('+81-90-1234-5678'),
    '09012345678',
    'converts +81 mobile to domestic format',
  );

  _expectEqual(
    normalizePhone('81 80 2222 3333'),
    '08022223333',
    'converts 81-prefixed number to domestic format',
  );

  _expectNull(
    normalizePhone('123'),
    'returns null for invalid short number',
  );
}

void _expectEqual(Object? actual, Object? expected, String message) {
  if (actual != expected) {
    throw StateError('$message: expected $expected, got $actual');
  }
}

void _expectNull(Object? actual, String message) {
  if (actual != null) {
    throw StateError('$message: expected null, got $actual');
  }
}
