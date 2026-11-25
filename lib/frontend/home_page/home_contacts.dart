import '../../backend/contacts_repository.dart';
import '../../models/contact.dart';

// Converts database contact into simpler Contact the home map draws from.
Contact contactFromEntity(ContactEntity entity) {
  final label = entity.relationshipLabel.trim();
  return Contact(
    id: entity.id.toString(),
    name: entity.name,
    tag: label.isEmpty ? null : label,
  );
}