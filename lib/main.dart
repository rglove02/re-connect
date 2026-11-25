
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'backend/reminders/notification_service.dart';
import 'backend/reminders/reminder_providers.dart';
import 'backend/reminders/reminder_sync.dart';
import 'frontend/contacts_page/contacts_details_page.dart';
import 'frontend/nav_bar/nav_bar.dart';
import 'frontend/theme/app_theme.dart';


final _navigatorKey = GlobalKey<NavigatorState>();
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final notifications = NotificationService();
  await notifications.init(onContactTapped: _openContact);
  final launchContactId = await notifications.launchContactId();

  runApp(
    ProviderScope(
      overrides: [notificationServiceProvider.overrideWithValue(notifications)],
      child: const MyApp(),
    )
  );

  if (launchContactId != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _openContact(launchContactId));
  }
}

void _openContact(int contactId) {
  _navigatorKey.currentState?.push(
    MaterialPageRoute<void>(
      builder: (_) => ContactDetailPage(contactId: contactId)
    )
  );
}

// The main application widget that sets up the MaterialApp and provides the navigation bar as the home page.oject
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
      ),
      builder: (context, child) => ReminderSync(child: child ?? const SizedBox.shrink()),
      home: const NavBar(),
    );
  }
}
