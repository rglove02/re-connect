// lib/frontend/dashboard_page/dashboard_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart'; // Requires intl package for date formatting

import '../../backend/contacts_providers.dart';
import '../../backend/interactions_providers.dart';
import '../../models/reminder_interval.dart';
import 'dashboard_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalContacts = ref.watch(totalContactsProvider);
    final overdue = ref.watch(overdueContactsProvider);
    final interactionsPerDay = ref.watch(interactionsPerDayProvider).asData?.value ?? {};
    final interactionsByType = ref.watch(interactionTypeBreakdownProvider).asData?.value ?? {};
    final recentCounts = ref.watch(recentInteractionCountsProvider).asData?.value ?? {};
    
    // Calculate total interactions in the last 30 days
    final totalInteractions30d = recentCounts.values.fold(0, (sum, count) => sum + count);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Dashboard'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Force refresh all streams
          ref.invalidate(contactsProvider);
          ref.invalidate(interactionsPerDayProvider);
          ref.invalidate(interactionTypeBreakdownProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- 1. SUMMARY CARDS ---
            Row(
              children: [
                _StatCard(
                  title: 'Total Contacts',
                  value: totalContacts.toString(),
                  icon: Icons.people_outline,
                  color: Colors.blue,
                ),
                const SizedBox(width: 12),
                _StatCard(
                  title: 'Overdue',
                  value: overdue.length.toString(),
                  icon: Icons.warning_amber_rounded,
                  color: overdue.isEmpty ? Colors.green : Colors.red,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatCard(
                  title: 'Last 30 Days',
                  value: '$totalInteractions30d actions',
                  icon: Icons.bolt_outlined,
                  color: Colors.purple,
                ),
                const SizedBox(width: 12),
                _StatCard(
                  title: 'Needs Attention',
                  value: overdue.length > 5 ? 'High' : 'Low',
                  icon: Icons.notification_important_outlined,
                  color: overdue.length > 5 ? Colors.orange : Colors.teal,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // --- 2. ACTIVITY CHART (Simple Bar Representation) ---
            Text('Activity (Last 30 Days)', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 150,
                  child: _SimpleBarChart(data: interactionsPerDay),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // --- 3. INTERACTION TYPES ---
            Text('Interaction Types', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            if (interactionsByType.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No interactions logged yet.'),
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: interactionsByType.entries.map((e) {
                      final total = interactionsByType.values.fold(0, (a, b) => a + b);
                      final percentage = total == 0 ? 0.0 : e.value / total;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(e.key.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w600)),
                                Text('${e.value} (${(percentage * 100).toStringAsFixed(0)}%)'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: percentage,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                              backgroundColor: Colors.grey.withOpacity(0.2),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

            const SizedBox(height: 32),

            // --- 4. NEEDS ATTENTION LIST ---
            Text('Needs Attention', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (overdue.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 12),
                      Text("You're all caught up!"),
                    ],
                  ),
                ),
              )
            else
              ...overdue.take(5).map((contact) {
                final lastDate = ref.watch(lastInteractionDatesProvider).asData?.value[contact.id];
                final days = lastDate == null 
                    ? 'Never' 
                    : '${DateTime.now().difference(lastDate).inDays} days ago';
                
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(contact.name[0].toUpperCase()),
                    ),
                    title: Text(contact.name),
                    subtitle: Text('Last contact: $days • ${ReminderInterval.describe(contact.reminderIntervalMinutes)}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // TODO: Navigate to contact details
                      // Navigator.push(context, MaterialPageRoute(builder: (_) => ContactDetailPage(contactId: contact.id)));
                    },
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

// --- Custom Widgets ---

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 0,
        color: color.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withOpacity(0.3)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const Spacer(),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color.withOpacity(0.8),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// A simple bar chart built with Containers (No external dependencies)
class _SimpleBarChart extends StatelessWidget {
  final Map<DateTime, int> data;

  const _SimpleBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('No activity to show.'));
    }

    final maxVal = data.values.fold(1, (max, v) => v > max ? v : max);
    final sortedKeys = data.keys.toList()..sort();
    // Show max 15 bars to fit screen
    final keysToShow = sortedKeys.length > 15 
        ? sortedKeys.sublist(sortedKeys.length - 15) 
        : sortedKeys;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: keysToShow.map((day) {
        final count = data[day] ?? 0;
        final heightPercentage = count / maxVal;
        
        return Tooltip(
          message: '${DateFormat('MMM d').format(day)}: $count',
          child: Container(
            width: 16,
            height: 120 * heightPercentage,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }).toList(),
    );
  }
}
