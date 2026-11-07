// mocked

class Contact {
  final String id;
  final String name;

  const Contact({
    required this.id,
    required this.name,
  });

  // "Ethan Honner => "EH"
  String get initials {
    final parts = name.trim().split(' ').where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }
}