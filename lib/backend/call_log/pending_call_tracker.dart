import '../../database/app_database.dart';
import 'call_settings.dart';

class PendingCallTracker {
  PendingCallTracker(this._db, {DateTime Function() clock = DateTime.now}) : _clock = clock;

  final AppDatabase _db;
  final DateTime Function() _clock;

  static const minAge = Duration(seconds: 15);
  static const maxAge = Duration(hours: 3);

  Future<bool> isPromptEnabled() async =>
    await _db.getSetting(CallSettingsKeys.promptAfterCall) != '0';

  Future<void> setPromptEnabled(bool enabled)
    => _db.setSetting(
      CallSettingsKeys.promptAfterCall,
      enabled ? '1': '0',
    );

  Future<void> remember(int contactId) async {
    if (!await isPromptEnabled()) {
      return;
    }
    if (await _db.getSetting(CallSettingsKeys.autoLogEnabled) == "1") {
      return;
    }
    await _db.setSetting(
      CallSettingsKeys.pendingCall,
      '$contactId|${_clock().millisecondsSinceEpoch}',
    );
  }

  Future<({int contactId, DateTime launchedAt})?> take() async {
    final raw = await _db.getSetting(CallSettingsKeys.pendingCall);
    if (raw == null) {
      return null;
    }
    await _db.deleteSetting(CallSettingsKeys.pendingCall);

    final parts = raw.split('|');
    final contactId = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final ms = parts.length == 2 ? int.tryParse(parts[1]) : null;
    if (contactId == null || ms == null) {
      await _db.deleteSetting(CallSettingsKeys.pendingCall);
      return null;
    }

    final launchedAt = DateTime.fromMillisecondsSinceEpoch(ms);
    final age = _clock().difference(launchedAt);
    if (age < minAge) {
      return null;
    }

    await _db.deleteSetting(CallSettingsKeys.pendingCall);
    if (age > maxAge) {
      return null;
    }
    return (contactId: contactId, launchedAt: launchedAt);
  }
}