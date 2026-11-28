// Contact used by the home map (built from ContactEntity)

class Contact {
  final String id;
  final String name;
  final String? tag;

  const Contact({
    required this.id,
    required this.name,
    this.tag,
  });

  // "Ethan Honner => "EH"
  String get initials {
    final parts = name.trim().split(' ').where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }
}