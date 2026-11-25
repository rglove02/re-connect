import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contacts_providers.dart';
import '../interactions_providers.dart';
import 'notification_service.dart';
import 'reminder_scheduler.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return ReminderScheduler(
    notifications: ref.watch(notificationServiceProvider),
    interactions: ref.watch(interactionsRepositoryProvider), 
    loadContacts: () => ref.read(contactsRepositoryProvider).watchContacts().first);
});