import 'package:shared_preferences/shared_preferences.dart';

/// The user's notification choices, saved on the device.
class NotificationPreferences {
  static const _pushEnabledKey = 'notifications.push_enabled';

  Future<bool> loadPushEnabled() async {
    final store = await SharedPreferences.getInstance();
    return store.getBool(_pushEnabledKey) ?? true;
  }

  Future<void> savePushEnabled(bool enabled) async {
    final store = await SharedPreferences.getInstance();
    await store.setBool(_pushEnabledKey, enabled);
  }
}
