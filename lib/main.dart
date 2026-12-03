import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'backend/call_log/call_log_background.dart';
import 'backend/call_log/call_log_providers.dart';
import 'backend/contacts_providers.dart';
import 'backend/contacts_repository.dart';
import 'backend/interactions_providers.dart';
import 'backend/reminders/notification_service.dart';
import 'backend/reminders/reminder_providers.dart';
import 'backend/reminders/reminder_sync.dart';
import 'frontend/contacts_page/contacts_details_page.dart';
import 'frontend/contacts_page/widgets/log_interaction_sheet.dart';
import 'models/interaction.dart';
import 'frontend/nav_bar/nav_bar.dart';
import 'frontend/theme/app_theme.dart';
import 'backend/onboarding/onboarding_storage.dart';
import 'frontend/onboarding_page/onboarding_flow.dart';

final _navigatorKey = GlobalKey<NavigatorState>();
late final ProviderContainer _container;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final notifications = NotificationService();
  _container = ProviderContainer(
    overrides: [notificationServiceProvider.overrideWithValue(notifications)],
  );
  await notifications.init(
    onContactTapped: _openContact,
    onCallNow: _callNow,
    onReachedOut: _reachedOut,
  );

  if (_container.read(callLogSourceProvider).isSupported) {
    await CallLogBackground.initialize();
    if (await _container.read(callLogSyncServiceProvider).isEnabled()) {
      await CallLogBackground.schedule();
    }
  }

  final showOnboarding = !await _container
      .read(onboardingStorageProvider)
      .isCompleted();

  debugPrint('showOnboarding: $showOnboarding');

  runApp(
    UncontrolledProviderScope(
      container: _container,
      child: MyApp(showOnboarding: showOnboarding),
    ),
  );

  // A tap or action button that started the app runs once the UI exists.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    notifications.handleLaunchNotification();
    unawaited(_onAppResumed());
  });
}

Future<void> _onAppResumed() async {
  final logged = await _container.read(callLogSyncServiceProvider).sync();
  if (logged > 0) {
    unawaited(_container.read(reminderSchedulerProvider).sync());
  }

  final pending = await _container.read(pendingCallTrackerProvider).take();
  if (pending != null) {
    unawaited(_confirmCall(pending));
  }
}

Future<void> _confirmCall(
  ({int contactId, DateTime launchedAt}) pending,
) async {
  final contact = await _loadContact(pending.contactId);
  final overlayContext = _navigatorKey.currentState?.overlay?.context;
  if (contact == null || overlayContext == null) {
    return;
  }

  final didReachOut = await showDialog(
    context: overlayContext,
    builder: (dialogContext) => AlertDialog(
      title: Text('Did you reach out? We can add it to their history.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('No'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Yes, log it'),
        ),
      ],
    ),
  );
  if (didReachOut != true) {
    return;
  }

  await _container
      .read(interactionsRepositoryProvider)
      .log(
        contactId: contact.id,
        type: InteractionType.phoneCall,
        occurredAt: pending.launchedAt,
        source: InteractionSource.callPrompt,
      );
  unawaited(_container.read(reminderSchedulerProvider).sync());
  _showMessage('Call logged.');
}

void _openContact(int contactId) {
  _navigatorKey.currentState?.push(
    MaterialPageRoute<void>(
      builder: (_) => ContactDetailPage(contactId: contactId),
    ),
  );
}

Future<ContactEntity?> _loadContact(int contactId) async {
  final contacts = await _container
      .read(contactsRepositoryProvider)
      .watchContacts()
      .first;
  for (final contact in contacts) {
    if (contact.id == contactId) {
      return contact;
    }
  }
  return null;
}

void _showMessage(String message) {
  final context = _navigatorKey.currentState?.overlay?.context;
  if (context == null) {
    return;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

// "Call now" notification action: opens the phone dialer with the contact's number filled in.
Future<void> _callNow(int contactId) async {
  final contact = await _loadContact(contactId);
  final number = contact?.phoneNumber?.trim();
  if (number == null || number.isEmpty) {
    _showMessage(
      'No phone number saved for ${contact?.name ?? 'this contact'}',
    );
    return;
  }
  final launched = await launchUrl(Uri(scheme: 'tel', path: number));
  if (!launched) {
    _showMessage('Could not open the phone app');
    return;
  }
  await _container.read(pendingCallTrackerProvider).remember(contactId);
}

// "I already reached out" notification action: opens the contact, then the log interaction sheet.
Future<void> _reachedOut(int contactId) async {
  final contact = await _loadContact(contactId);
  final navigator = _navigatorKey.currentState;
  final overlayContext = navigator?.overlay?.context;
  if (contact == null || navigator == null || overlayContext == null) {
    return;
  }
  navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => ContactDetailPage(contactId: contactId),
    ),
  );
  // The overlay context was read after the awaits above, so it is still valid.
  // ignore: use_build_context_synchronously
  await showLogInteractionSheet(overlayContext, contact);
}

// The main application widget that sets up the MaterialApp and provides the navigation bar as the home page.oject
class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.showOnboarding});

  final bool showOnboarding;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      builder: (context, child) => ReminderSync(
        onResumed: _onAppResumed,
        child: child ?? const SizedBox.shrink(),
      ),
      home: showOnboarding ? const OnboardingFlow() : const NavBar(),
    );
  }
}
