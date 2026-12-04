import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

// Circle avatar that shows a contact's photo (file path or in-memory bytes),
// falling back to [fallback] (initials/icon) when there is no usable photo.
class ContactAvatar extends StatelessWidget {
  const ContactAvatar({
    super.key,
    required this.fallback,
    this.photoPath,
    this.photoBytes,
    this.radius,
  });

  final Widget fallback;
  final String? photoPath;
  final List<int>? photoBytes;
  final double? radius;

  ImageProvider? _image() {
    final bytes = photoBytes;
    if (bytes != null && bytes.isNotEmpty) {
      return MemoryImage(bytes is Uint8List ? bytes : Uint8List.fromList(bytes));
    }
    final path = photoPath;
    if (path != null && File(path).existsSync()) {
      return FileImage(File(path));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final image = _image();
    return CircleAvatar(
      radius: radius,
      backgroundImage: image,
      child: image == null ? fallback : null,
    );
  }
}
