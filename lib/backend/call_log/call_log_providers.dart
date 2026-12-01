import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contacts_providers.dart';
import '../interactions_providers.dart';
import 'call_log_source.dart';
import 'call_log_sync_service.dart';
import 'pending_call_tracker.dart';

final callLogSourceProvider = Provider<CallLogSource>((ref) => const AndroidCallLogSource());

final callLogSyncServiceProvider = Provider<CallLogSyncService>((ref) {
  final phone = ref.watch(phoneContactsServiceProvider);
  return CallLogSyncService(
    db: ref.watch(appDatabaseProvider), 
    interactions: ref.watch(interactionsRepositoryProvider), 
    source: ref.watch(callLogSourceProvider), 
    loadContacts: () => ref.read(contactsRepositoryProvider).watchContacts().first, 
    loadNativeNumbers: phone.readPhoneNumbersByNativeId
  );
});

final pendingCallTrackerProvider = Provider<PendingCallTracker>(
  (ref) => PendingCallTracker(ref.watch(appDatabaseProvider))
);