import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'call_log_providers.dart';

// Opens the phone's dialer pre-filled with [number]. The user presses call themselves.
// Remembers the call so we can ask "Did you reach out?" when the app resumes.
Future<void> callContact(
  BuildContext context,
  WidgetRef ref, {
  required int contactId,
  required String number,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  // Keep a leading + and the digits; drop spaces, dashes and brackets.
  final cleaned = number.replaceAll(RegExp(r'[^\d+]'), '');

  var opened = false;
  try {
    opened = await launchUrl(
      Uri(scheme: 'tel', path: cleaned),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    opened = false;
  }

  if (!opened) {
    messenger.showSnackBar(
      const SnackBar(content: Text("Couldn't open the phone app.")),
    );
    return;
  }
  await ref.read(pendingCallTrackerProvider).remember(contactId);
}
