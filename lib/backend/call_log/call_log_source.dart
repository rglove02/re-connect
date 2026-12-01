import 'package:call_log/call_log.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

typedef CallRecord = ({String number, DateTime at});

abstract class CallLogSource {
  bool get isSupported;
  Future<bool> hasPermission();
  Future<bool> requestPermission();
  Future<List<CallRecord>> callsSince(DateTime since);
}

class AndroidCallLogSource implements CallLogSource {
  const AndroidCallLogSource();

  static const _enabledInThisBuild = bool.fromEnvironment('CALL_LOG_AUTOLOG');

  @override
  bool get isSupported => _enabledInThisBuild && !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> hasPermission() => Permission.phone.isGranted;

  @override
  Future<bool> requestPermission() async =>
    (await Permission.phone.request()).isGranted;

  @override
  Future<List<CallRecord>> callsSince(DateTime since) async {
    final entries = await CallLog.query(dateFrom: since.millisecondsSinceEpoch);
    final calls = <CallRecord>[];

    for (final e in entries) {
      final number = e.number;
      final timestamp = e.timestamp;
      if (number == null || timestamp == null) {
        continue;
      }

      final isConversation = e.callType == CallType.incoming || e.callType == CallType.outgoing;
      if (!isConversation || (e.duration ?? 0) <= 0) {
        continue;
      }

      final at = DateTime.fromMillisecondsSinceEpoch(timestamp);
      if (at.isAfter(since)) {
        calls.add((number: number, at: at));
      }
    }
    calls.sort((a, b) => a.at.compareTo(b.at));
    return calls;
  }
}