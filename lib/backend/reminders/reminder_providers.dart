import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contacts_providers.dart';
import '../interactions_providers.dart';
import 'notification_preferences.dart';
import 'notification_service.dart';
import 'reminder_scheduler.dart';
import '../clear_data_service.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

final notificationPreferencesProvider = Provider<NotificationPreferences>(
  (ref) => NotificationPreferences(),
);

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return ReminderScheduler(
    notifications: ref.watch(notificationServiceProvider),
    preferences: ref.watch(notificationPreferencesProvider),
    interactions: ref.watch(interactionsRepositoryProvider), 
    loadContacts: () => ref.read(contactsRepositoryProvider).watchContacts().first);
});


final clearDataServiceProvider = Provider<ClearDataService>((ref) {
  return ClearDataService(
    db: ref.watch(appDatabaseProvider),
    notifications: ref.watch(notificationServiceProvider),
    preferences: ref.watch(notificationPreferencesProvider),
  );
});
