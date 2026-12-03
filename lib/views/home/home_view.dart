import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/recovery_ring.dart';
import '../../theme/app_colors.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();

    if (viewModel.isLoading && viewModel.metrics == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Text(viewModel.errorMessage!),
      );
    }

    final metrics = viewModel.metrics;

    if (metrics == null) {
      return const Center(
        child: Text('No fitness data available'),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Performance',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Your daily overview',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
              child: Row(
                children: [
                  RecoveryRing(
                    score: metrics.recoveryScore,
                  ),
                  const SizedBox(width: 20),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recovery',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            ),
                          ),
                        SizedBox(height: 8),
                        Text(
                          'Daily overview',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Your daily recovery score',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  onRefresh: viewModel.loadFitnessMetrics,
                  child: GridView.count(
                    physics: const AlwaysScrollableScrollPhysics(),
                    crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1,
                  children: [
                    MetricCard(
                      title: 'Steps',
                      value: metrics.steps.toString(),
                      unit: 'steps',
                      icon: Icons.directions_walk,
                    ),
                    MetricCard(
                      title: 'Calories Burned',
                      value: metrics.caloriesBurned.toString(),
                      unit: 'kcal',
                      icon: Icons.local_fire_department,
                    ),
                    MetricCard(
                      title: 'Sleep',
                      value: metrics.sleepHours.toString(),
                      unit: 'hours',
                      icon: Icons.bedtime,
                    ),
                    MetricCard(
                      title: 'Resting Heart Rate',
                      value: metrics.restingHeartRate.toString(),
                      unit: 'bpm',
                      icon: Icons.favorite,
                    ),
                    MetricCard(
                      title: 'HRV',
                      value: metrics.hrv.toString(),
                      unit: 'ms',
                      icon: Icons.monitor_heart,
                    ),
                  ],
                ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}