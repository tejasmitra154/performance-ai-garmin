import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/fitness_context.dart';
import '../viewmodels/coach_viewmodel.dart';
import '../viewmodels/navigation_viewmodel.dart';
import '../theme/app_colors.dart';

class DailyCheckInCard extends StatelessWidget {
  const DailyCheckInCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CoachViewModel?>();
    if (vm == null) return const SizedBox.shrink();
    final saved = vm.latestCheckIn;
    final generated = DateTime.tryParse(saved?['generatedAt']?.toString() ?? '')
        ?.toLocal();
    final today =
        generated != null && DateUtils.isSameDay(generated, DateTime.now());
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome, color: AppColors.primary),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Daily Coach Check-In',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (generated != null)
              Text(
                '${today ? 'Today' : 'Previous check-in'} · ${generated.toString().substring(0, 16)}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            const SizedBox(height: 8),
            if (saved != null)
              SelectableText(saved['text']?.toString() ?? '')
            else
              const Text(
                'Get a personalized recap of your recovery, training and nutrition.',
              ),
            if (vm.checkInBusy)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              ),
            if (vm.checkInError != null)
              Text(
                vm.checkInError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 12),
            const Text(
              'Generating sends current fitness data, recent logs and recent chat history to OpenAI. API charges may apply.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            if (vm.configured)
              FilledButton.icon(
                onPressed: !vm.ready || vm.busy || vm.checkInBusy
                    ? null
                    : () async {
                        final approved = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Generate fitness check-in?'),
                            content: const Text(
                              'Share current fitness metrics, targets, recent logs and up to 12 recent chat messages with OpenAI for this check-in?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Generate'),
                              ),
                            ],
                          ),
                        );
                        if (approved == true && context.mounted)
                          await vm.generateCheckIn(
                            buildFitnessContext(context),
                          );
                      },
                icon: const Icon(Icons.refresh),
                label: Text(
                  vm.checkInBusy
                      ? 'Analyzing…'
                      : today
                      ? 'Refresh check-in'
                      : 'Generate today’s check-in',
                ),
              ),
            TextButton(
              onPressed: () => context.read<NavigationViewModel>().changeTab(3),
              child: Text(
                vm.configured ? 'Open AI Coach' : 'Configure AI Coach',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
