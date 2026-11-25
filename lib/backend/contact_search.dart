import 'contacts_repository.dart';

/// Returns the contacts that match [query] by name or phone number.
List<ContactEntity> searchContacts(List<ContactEntity> contacts, String query) {
  final trimmed = query.trim();
  if (trimmed.isEmpty) return contacts;

  final nameQuery = trimmed.toLowerCase();

  // "(555) 123-4567" and "555.123.4567" should both match "5551234".
  final digitQuery = _digitsOnly(trimmed);

  return contacts.where((c) {
    if (c.name.toLowerCase().contains(nameQuery)) return true;

    final phone = c.phoneNumber;
    if (phone == null || digitQuery.isEmpty) return false;
    return _digitsOnly(phone).contains(digitQuery);
  }).toList();
}

String _digitsOnly(String s) => s.replaceAll(RegExp(r'\D'), '');
