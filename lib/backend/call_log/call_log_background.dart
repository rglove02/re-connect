import 'package:re_connect/backend/reminders/reminder_scheduler.dart';
import 'package:workmanager/workmanager.dart';

import '../../database/app_database.dart';
import '../contacts_repository.dart';
import '../interactions_repository.dart';
import '../phone_contacts_service.dart';
import '../reminders/notification_service.dart';
import '../reminders/notification_preferences.dart';
import 'call_log_source.dart';
import 'call_log_sync_service.dart';

const _taskName = 'call_log_sync';

@pragma('vm:entry-point')
void callLogCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    final db = AppDatabase();
    try {
      const phone = PhoneContactsService();
      final interactions = InteractionsRepository(db);
      final contacts = ContactsRepository(db, phone);
      Future<List<ContactEntity>> loadContacts() => contacts.watchContacts().first;

      final logged = await CallLogSyncService(
        db: db,
        interactions: interactions,
        source: const AndroidCallLogSource(),
        loadContacts: loadContacts,
        loadNativeNumbers: phone.readPhoneNumbersByNativeId,
      ).sync();

      if (logged > 0) {
        final notifications = NotificationService();
        await notifications.init();
        await ReminderScheduler(
          notifications: notifications,
          preferences: NotificationPreferences(),
          interactions: interactions,
          loadContacts: loadContacts,
        ).sync();
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      await db.close();
    }
  });
}

abstract final class CallLogBackground {
  static Future<void> initialize() =>
    Workmanager().initialize(callLogCallbackDispatcher);

  static Future<void> schedule() => Workmanager().registerPeriodicTask(_taskName, _taskName, frequency: const Duration(minutes: 15));

  static Future<void> cancel() => Workmanager().cancelByUniqueName(_taskName);
}