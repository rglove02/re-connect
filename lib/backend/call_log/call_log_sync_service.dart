import 'package:call_log/call_log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../../database/app_database.dart';
import '../contacts_repository.dart' show ContactEntity;
import '../interactions_repository.dart';
import 'call_log_source.dart';
import 'call_settings.dart';
import 'phone_number_matcher.dart';

class CallLogSyncService {
  CallLogSyncService({
    required AppDatabase db,
    required InteractionsRepository interactions,
    required CallLogSource source,
    required Future<List<ContactEntity>> Function() loadContacts,
    required Future<Map<String, List<String>>> Function() loadNativeNumbers,
    DateTime Function() clock = DateTime.now,
  }) : _db = db,
  _interactions = interactions,
  _source = source,
  _loadContacts = loadContacts,
  _loadNativeNumbers = loadNativeNumbers,
  _clock = clock;

  final AppDatabase _db;
  final InteractionsRepository _interactions;
  final CallLogSource _source;
  final Future<List<ContactEntity>> Function() _loadContacts;
  final Future<Map<String, List<String>>> Function() _loadNativeNumbers;
  final DateTime Function() _clock;

  Future<bool> isEnabled() async =>
    await _db.getSetting(CallSettingsKeys.autoLogEnabled) == "1";

  Future<bool> enable() async {
    if (!_source.isSupported) {
      return false;
    }
    if (!await _source.requestPermission()) {
      return false;
    }

    await _db.setSetting(
      CallSettingsKeys.syncCursorMs,
      _clock().millisecondsSinceEpoch.toString()
    );
    await _db.setSetting(CallSettingsKeys.autoLogEnabled, "1");
    return true;
  }

  Future<void> disable() async {
    await _db.setSetting(CallSettingsKeys.autoLogEnabled, '0');
    await _db.deleteSetting(CallSettingsKeys.syncCursorMs);
  }

  Future<int> _queue = Future<int>.value(0);

  Future<int> sync() {
    final run = _queue.then((_) => _run());
    _queue = run;
    return run;
  }

  Future<int> _run() async {
    try {
      if (!_source.isSupported || !await isEnabled()) {
        return 0;
      }
      if (!await _source.hasPermission()) {
        return 0;
      }

      final stored = await _db.getSetting(CallSettingsKeys.syncCursorMs);
      final since = DateTime.fromMillisecondsSinceEpoch(
        int.tryParse(stored ?? '') ?? _clock().millisecondsSinceEpoch,
      );

      final calls = await _source.callsSince(since);
      if (calls.isEmpty) {
        return 0;
      }

      final matcher = await _buildMatcher();
      var logged = 0;
      for (final call in calls) {
        final contactId = matcher.match(call.number);
        if (contactId == null) {
          continue;
        }
        if (await _interactions.logDetectedCall(
          contactId: contactId, occurredAt: call.at,
        )) {
          logged++;
        }
      }

      await _db.setSetting(
        CallSettingsKeys.syncCursorMs,
        calls.last.at.millisecondsSinceEpoch.toString()
      );

      if (logged > 0) {
        _db.markTablesUpdated([_db.interactions]);
      }
      return logged;
    } catch (ex, s) {
      debugPrint("Call log sync failed: $ex\n$s");
      return 0;
    }
  }

  Future<PhoneNumberMatcher> _buildMatcher() async {
    final contacts = await _loadContacts();
    final native = await _loadNativeNumbers();
    return PhoneNumberMatcher({
      for (final c in contacts)
        c.id: [
          if (c.phoneNumber != null) c.phoneNumber!,
          if (c.nativeContactId != null) ...?native[c.nativeContactId],
        ]
    });
  }
}