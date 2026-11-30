String? normalizePhoneNumber(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 7) {
    return null;
  }
  return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
}

class PhoneNumberMatcher {
  PhoneNumberMatcher(Map<int, Iterable<String>> numbersByContactId) {
    numbersByContactId.forEach((contactId, numbers) {
      for (final number in numbers) {
        final key = normalizePhoneNumber(number);
        if (key != null) {
          _owners.putIfAbsent(key, () => <int>{}).add(contactId);
        }
      }
    });
  }

  final Map<String, Set<int>> _owners = {};

  int? match(String rawNumber) {
    final key = normalizePhoneNumber(rawNumber);
    if (key == null) {
      return null;
    }
    final owners = _owners[key];
    return (owners != null && owners.length == 1) ? owners.first : null;
  }
}