String? normalizePhone(String? input) {
  if (input == null) {
    return null;
  }

  var normalized = input.trim();
  if (normalized.isEmpty) {
    return null;
  }

  normalized = normalized.replaceAll(RegExp(r'[^0-9+]'), '');

  if (normalized.startsWith('+81')) {
    normalized = '0${normalized.substring(3)}';
  } else if (normalized.startsWith('81')) {
    normalized = '0${normalized.substring(2)}';
  }

  normalized = normalized.replaceAll('+', '');

  if (normalized.length < 10 || normalized.length > 11) {
    return null;
  }

  return normalized;
}
