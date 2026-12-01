import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contacts_providers.dart';
import 'reminder_providers.dart';

class ReminderSync extends ConsumerStatefulWidget {
  const ReminderSync({super.key, required this.child, this.onResumed});

  final Widget child;
  final Future<void> Function()? onResumed;

  @override
  ConsumerState<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends ConsumerState<ReminderSync> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _handleResume();
    }
  }

  Future<void> _handleResume() async {
    try {
      await widget.onResumed?.call();
    } catch (ex, s) {
      debugPrint('onResumed failed: $ex\n$s');
    }
    if (!mounted) {
      return;
    }
    await ref.read(reminderSchedulerProvider).sync();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(contactsProvider, (_, next) {
      if (next.hasValue) {
        ref.read(reminderSchedulerProvider).sync();
      }
    });
    return widget.child;
  }
}

