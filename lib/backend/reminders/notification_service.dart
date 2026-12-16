import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'reminder_planner.dart';
import '../../models/birthday.dart';

typedef ContactTapCallback = void Function(int contactId);

class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin]) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const _channelId = 'reach_out_reminders';
  static const _payloadPrefix = 'contact:';
  static const _birthdayPayloadPrefix = 'birthday:';
  static const actionCallNow = 'call_now';
  static const actionReachedOut = 'reached_out';
  static const _iosCategoryId = 'reach_out_reminder';
  static const _refreshNoticeId = 999997;
  static const _callNowLabel = 'Call now';
  static const _reachedOutLabel = 'I already reached out';

  void Function(NotificationResponse response)? _onResponse;

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  bool get isSupported => _isAndroid || _isIOS;

  int get maxPending => _isIOS ? 60 : 200;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  // TEMP: debug helpers, remove when done
  Future<void> debugShowNow(int contactId, String contactName) async {
    debugPrint('debugShowNow: initialized=$_initialized supported=$isSupported');
    try {
      final granted = await requestPermissions(needsExactTiming: true);
      debugPrint('debugShowNow: permission granted=$granted');
      await _plugin.show(
        id: 999999,
        title: 'Reminder to call $contactName',
        body: 'Testing: Choosing a random contact',
        notificationDetails: _details,
        payload: '$_payloadPrefix$contactId',
      );
      debugPrint('debugShowNow: show() completed');
    } catch (e, s) {
      debugPrint('debugShowNow FAILED: $e\n$s');
    }
  }

  Future<void> debugScheduleIn10s(int contactId, String contactName) async {
    try {
      final granted = await requestPermissions(needsExactTiming: true);
      debugPrint('debugScheduleIn10s: permission granted=$granted');
      final mode = await _scheduleMode();
      debugPrint('debugScheduleIn10s: mode=$mode');
      await _plugin.zonedSchedule(
        id: 999998,
        title: 'Reminder to call $contactName',
        body: 'Testing: Choosing a random contact',
        scheduledDate: tz.TZDateTime.from(
          DateTime.now().add(const Duration(seconds: 10)),
          tz.UTC,
        ),
        notificationDetails: _details,
        androidScheduleMode: mode,
        payload: '$_payloadPrefix$contactId',
      );
      debugPrint('debugScheduleIn10s: scheduled');
    } catch (e, s) {
      debugPrint('debugScheduleIn10s FAILED: $e\n$s');
    }
  }

  Future<void> init({
    ContactTapCallback? onContactTapped,
    ContactTapCallback? onCallNow,
    ContactTapCallback? onReachedOut,
  }) async {
    if (!isSupported || _initialized) {
      return;
    }

    void onResponse(NotificationResponse response) {
      final id = _contactIdFrom(response.payload);
      if (id == null) {
        return;
      }
      switch (response.actionId) {
        case actionCallNow:
          onCallNow?.call(id);
        case actionReachedOut:
          onReachedOut?.call(id);
        default:
          onContactTapped?.call(id);
      }
    }
    _onResponse = onResponse;

    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('@drawable/ic_stat_logo'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          // The iOS equivalent of the Android action buttons. "foreground"
          // opens the app, like showsUserInterface on Android.
          notificationCategories: [
            DarwinNotificationCategory(
              _iosCategoryId,
              actions: [
                DarwinNotificationAction.plain(
                  actionCallNow,
                  _callNowLabel,
                  options: {DarwinNotificationActionOption.foreground},
                ),
                DarwinNotificationAction.plain(
                  actionReachedOut,
                  _reachedOutLabel,
                  options: {DarwinNotificationActionOption.foreground},
                ),
              ],
            ),
          ],
        )
      ),
      onDidReceiveNotificationResponse: onResponse,
    );
    _initialized = true;
  }

  /// If a notification tap or action button started the app, runs the matching
  /// callback given to [init]. Call once the UI is ready.
  Future<void> handleLaunchNotification() async {
    if (!_initialized) {
      return;
    }

    final details = await _plugin.getNotificationAppLaunchDetails();
    final response = details?.notificationResponse;

    if (details == null || !details.didNotificationLaunchApp || response == null) {
      return;
    }

    _onResponse?.call(response);
  }

  Future<bool> areNotificationsAllowed() async {
    if (!_initialized) {
      return false;
    }
    try {
      if (_isAndroid) {
        return await _android?.areNotificationsEnabled() ?? false;
      }
      final options = await _ios?.checkPermissions();
      return options?.isEnabled ?? false;
    } on PlatformException catch (e) {
      debugPrint('Could not read permission: $e');
      return false;
    }
  }

  Future<bool> requestPermissions({bool needsExactTiming = false}) async {
    if (!_initialized) {
      return false;
    }
    try {
      if (_isAndroid) {
        final android = _android;
        final granted = await android?.requestNotificationsPermission() ?? await areNotificationsAllowed();
        if (granted && needsExactTiming && !(await android?.canScheduleExactNotifications() ?? false)) {
          await android?.requestExactAlarmsPermission();
        }
        return granted;
      }
      return await _ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    } on PlatformException catch (e) {
      debugPrint('Notification permission request failed:$e');
      return false;
    }
  }

  // Cancels all pending scheduled notifications
  Future<void> cancelAllPending() async {
    if (!_initialized) {
      return;
    }

    await _plugin.cancelAllPendingNotifications();
  }

  /// Replaces the pending notifications with [plan]. Pending ones matching
  /// [keep] are left in place. Day-based reminders are scheduled inexactly
  /// unless [exact] is set. [refreshAt] is when to ask the user to open the
  /// app, so that more reminders get scheduled.
  Future<void> replaceAll(
    List<PlannedReminder> plan, {
    List<ReminderRecord> keep = const [],
    bool exact = false,
    DateTime? refreshAt,
  }) async {
    if (!_initialized) {
      return;
    }

    final usedIds = <int>{_refreshNoticeId};
    final keptBirthdays = <String>{};

    final birthdayReminders = {
      for (final reminder in plan)
        if (reminder.isBirthday)
          _payloadFor(reminder): reminder,
    };

    if (keep.isEmpty && birthdayReminders.isEmpty) {
      await _plugin.cancelAllPendingNotifications();
    } else {
      final keepIds = {for (final r in keep) _baseId(r.contactId, r.fireAt)};
      for (final pending in await _plugin.pendingNotificationRequests()) {
        final birthday = birthdayReminders[pending.payload];

        // Keep birthday notifications that have not changed
        if (birthday != null &&
            pending.title == _titleFor(birthday) &&
            keptBirthdays.add(pending.payload!)) {
          usedIds.add(pending.id);
        } else if (keepIds.contains(pending.id) &&
            pending.payload?.startsWith(_payloadPrefix) == true) {
          usedIds.add(pending.id);
        } else {
          await _plugin.cancel(id: pending.id);
        }
      }
    }
    if (plan.isEmpty) {
      return;
    }

    final preciseMode = await _scheduleMode();

    if (refreshAt != null) {
      try {
        await _scheduleRefreshNotice(
          refreshAt,
          exact ? preciseMode : AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } on PlatformException catch (e) {
        debugPrint('Could not schedule the refresh notice: $e');
      }
    }

    for (final reminder in plan) {
      // Do not duplicate a birthday notification or reschedule a past one
      if (reminder.isBirthday &&
          (reminder.keepOnly ||
           keptBirthdays.contains(_payloadFor(reminder)) ||
           !reminder.fireAt.isAfter(DateTime.now()))) {
        continue;
      }

      final id = _uniqueId(reminder, usedIds);
      final mode = exact || reminder.isShort || reminder.isBirthday
          ? preciseMode
          : AndroidScheduleMode.inexactAllowWhileIdle;
      try {
        await _schedule(id, reminder, mode);
      } on PlatformException catch (e) {
        if (mode == AndroidScheduleMode.inexactAllowWhileIdle) {
          debugPrint('Could not schedule reminder $id: $e');
          continue;
        }
        try {
          await _schedule(id, reminder, AndroidScheduleMode.inexactAllowWhileIdle);
        } on PlatformException catch (e2) {
          debugPrint('Could not schedule reminder $id: $e2');
        }
      }
    }
  }

  // Returns the appropriate title for each reminder type
  String _titleFor(PlannedReminder reminder) {
    if (reminder.isBirthday) {
      return '${reminder.contactName}${Birthday.reminderSuffix(reminder.birthdayAge)}';
    }

    return 'Reminder to call ${reminder.contactName}';
  }

  // Identifies birthday notifications by contact and scheduled date
  String _payloadFor(PlannedReminder reminder) {
    if (reminder.isBirthday) {
      return '$_birthdayPayloadPrefix${reminder.contactId}:${reminder.fireAt.millisecondsSinceEpoch}';
    }

    return '$_payloadPrefix${reminder.contactId}';
  }

  Future<void> _schedule(
    int id,
    PlannedReminder reminder,
    AndroidScheduleMode mode
  ) {
    return _plugin.zonedSchedule(
      id: id,
      title: _titleFor(reminder),
      body: reminder.isBirthday
          ? 'Remember to wish them a happy birthday!'
          : "It's been a while, say hi!",
      scheduledDate: tz.TZDateTime.from(reminder.fireAt, tz.UTC),
      notificationDetails: reminder.isBirthday
          ? _birthdayDetails
          : _details,
      androidScheduleMode: mode,
      payload: _payloadFor(reminder),
    );
  }

  // Has no payload or action buttons, so tapping it just opens the app.
  Future<void> _scheduleRefreshNotice(DateTime at, AndroidScheduleMode mode) {
    return _plugin.zonedSchedule(
      id: _refreshNoticeId,
      title: 'Keep your reminders coming',
      body: 'Open RE:Connect to schedule your next reminders.',
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      notificationDetails: _refreshNoticeDetails,
      androidScheduleMode: mode,
    );
  }

  Future<AndroidScheduleMode> _scheduleMode() async {
    if (!_isAndroid) {
      return AndroidScheduleMode.exactAllowWhileIdle;
    }

    final canExact = await _android?.canScheduleExactNotifications() ?? false;
    return canExact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  static const _refreshNoticeDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      'Reach-out reminders',
      channelDescription: 'Reminders to get in touch with your contacts',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_stat_logo',
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
      threadIdentifier: 'reach-out-reminders',
    )
  );

  // Birthday notifications do not include reach-out action buttons
  static const _birthdayDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'birthday_reminders',
      'Birthday reminders',
      channelDescription: 'Reminders for contact birthdays',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_stat_logo',
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
      threadIdentifier: 'birthday-reminders',
    ),
  );

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      'Reach-out reminders',
      channelDescription: 'Reminders to get in touch with your contacts',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      icon: 'ic_stat_logo',
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          actionCallNow,
          _callNowLabel,
          showsUserInterface: true,
        ),
        AndroidNotificationAction(
          actionReachedOut,
          _reachedOutLabel,
          showsUserInterface: true,
        ),
      ],
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
      threadIdentifier: 'reach-out-reminders',
      categoryIdentifier: _iosCategoryId,
    )
  );

  int _baseId(int contactId, DateTime fireAt) {
    final minute = fireAt.millisecondsSinceEpoch ~/ 60000;
    return ((contactId * 7919) ^ minute) & 0x7FFFFFFF;
  }

  int _uniqueId(PlannedReminder r, Set<int> used) {
    var id = _baseId(r.contactId, r.fireAt);
    while (!used.add(id)) {
      id = (id + 1) & 0x7FFFFFFF;
    }
    return id;
  }

  int? _contactIdFrom(String? payload) {
    if (payload == null) {
      return null;
    }

    if (payload.startsWith(_birthdayPayloadPrefix)) {
      return int.tryParse(payload.split(':')[1]);
    }

    if (!payload.startsWith(_payloadPrefix)) {
      return null;
    }

    return int.tryParse(payload.substring(_payloadPrefix.length));
  }
}
