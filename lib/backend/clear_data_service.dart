import '../database/app_database.dart';
import 'reminders/notification_preferences.dart';
import 'reminders/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'contacts_providers.dart';
import 'reminders/reminder_providers.dart';

/// Wipes every piece of user data the app stores.
class ClearDataService {
  ClearDataService({
    required AppDatabase db,
    required NotificationService notifications,
    required NotificationPreferences preferences,
  })  : _db = db,
        _notifications = notifications,
        _preferences = preferences;

  final AppDatabase _db;
  final NotificationService _notifications;
  final NotificationPreferences _preferences;

  Future<void> clearAll() async {
    // 1. Cancel any scheduled system notifications first, so they don't fire
    //    against a contact that's about to disappear.
    await _notifications.cancelAllPending();

    // 2. Wipe the database rows in one transaction.
    await _db.clearAllData();

    // 3. Wipe saved preferences (slots, limits, plan, muted list, push flag).
    await _preferences.clearAll();
  }
}

// Provider for clearing all locally stored app data
final clearDataServiceProvider = Provider<ClearDataService>((ref) {
  return ClearDataService(
    db: ref.watch(appDatabaseProvider),
    notifications: ref.watch(notificationServiceProvider),
    preferences: ref.watch(notificationPreferencesProvider),
  );
});