// Contact used by the home map (built from ContactEntity)

class Contact {
  final String id;
  final String name;
  final String? tag;

  // Interactions in the recent window (last 90 days)
  final int recentCount;

  final DateTime? lastContactedAt;
  final bool isOverdue;

  // Path to the imported profile photo file, if any
  final String? photoPath;

  const Contact({
    required this.id,
    required this.name,
    this.tag,
    this.recentCount = 0,
    this.lastContactedAt,
    this.isOverdue = false,
    this.photoPath,
  });

  // "Ethan Honner => "EH"
  String get initials {
    final parts = name.trim().split(' ').where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => String.fromCharCode(part.runes.first).toUpperCase()).join();
  }
}