import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/call_log/call_log_background.dart';
import '../../backend/call_log/call_log_providers.dart';

class AutoLogPage extends ConsumerStatefulWidget {
  const AutoLogPage({super.key});

  @override
  ConsumerState<AutoLogPage> createState() => _AutoLogPageState();
}

class _AutoLogPageState extends ConsumerState<AutoLogPage> {
  bool _loading = true;
  bool _autoLog = false;
  bool _promptAfterCall = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final autoLog = await ref.read(callLogSyncServiceProvider).isEnabled();
    final prompt = await ref.read(pendingCallTrackerProvider).isPromptEnabled();
    if (!mounted) {
      return;
    }
    setState(() {
      _autoLog = autoLog;
      _promptAfterCall = prompt;
      _loading = false;
    });
  }

  Future<void> _setAutoLog(bool value) async {
    final messenger = ScaffoldMessenger.of(context);
    final sync = ref.read(callLogSyncServiceProvider);

    if (value) {
      if (!await sync.enable()) {
        messenger.showSnackBar(const SnackBar(content: Text('Call history permission was not granted.')));
        return;
      }
      await CallLogBackground.schedule();
    } else {
      await sync.disable();
      await CallLogBackground.cancel();
    }
    if (mounted) {
      setState(() => _autoLog = value);
    }
  }

  Future<void> _setPrompt(bool value) async {
    await ref.read(pendingCallTrackerProvider).setPromptEnabled(value);
    if (mounted) {
      setState(() => _promptAfterCall = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final supported = ref.watch(callLogSourceProvider).isSupported;

    return Scaffold(
      appBar: AppBar(title: const Text('Call logging')),
      body: _loading ? const Center(child: CircularProgressIndicator()) : ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.phone_callback_outlined),
            title: const Text('Log calls automatically'),
            subtitle: Text(supported ? 'Checks your call history for calls with your saved contacts. Only the contact and the time are saved, never the number or call details. Calls from before you turn this on are not imported.' : 'Not available on this device.iOS does not let apps read call history, and the Google play version of re-connect does not request that permission.'),
            value: _autoLog,
            onChanged: supported ? _setAutoLog : null,
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.help_outline),
            title: const Text('Ask after I call from re-connect'),
            subtitle: const Text(
              'When you start a call from re-connect, we will ask whether to log it when come back to the app'
            ),
            value: _promptAfterCall && !_autoLog,
            onChanged: _autoLog ? null : _setPrompt,
          )
        ]
      )
    );
  }
}