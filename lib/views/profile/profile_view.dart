import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_profile.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../widgets/fitness_goal_card.dart';
import '../../theme/app_colors.dart';
import 'profile_form.dart';
import '../../viewmodels/garmin_viewmodel.dart';
import 'garmin_connection_form.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProfileViewModel>();
    final profile = viewModel.profile;
    final garminViewModel = context.watch<GarminViewModel>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Profile',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          const Text(
            'Personalize your performance',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),

          const SizedBox(height: 24),

          // Profile card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Performance AI',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                  ),
                  tooltip: 'Edit Profile',
                  onPressed: () async {
                    final updatedProfile =
                        await showModalBottomSheet<UserProfile>(
                          context: context,
                          isScrollControlled: true,
                          showDragHandle: true,
                          builder: (context) {
                            return ProfileForm(profile: viewModel.profile);
                          },
                        );
                    if (updatedProfile != null) {
                      viewModel.updateProfile(updatedProfile);
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Fitness Goal',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          FitnessGoalCard(
            title: 'Cutting',
            description: 'Focus on fat loss',
            icon: Icons.trending_down,
            isSelected: profile.goal == FitnessGoal.cutting,
            onTap: () {
              viewModel.updateGoal(FitnessGoal.cutting);
            },
          ),

          FitnessGoalCard(
            title: 'Maintenance',
            description: 'Maintain current weight',
            icon: Icons.horizontal_rule,
            isSelected: profile.goal == FitnessGoal.maintenance,
            onTap: () {
              viewModel.updateGoal(FitnessGoal.maintenance);
            },
          ),

          FitnessGoalCard(
            title: 'Gaining',
            description: 'Focus on muscle growth',
            icon: Icons.trending_up,
            isSelected: profile.goal == FitnessGoal.gaining,
            onTap: () {
              viewModel.updateGoal(FitnessGoal.gaining);
            },
          ),

          const SizedBox(height: 12),

          const Text(
            'Nutrition Targets',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _targetRow(
                  'Daily Calories',
                  '${profile.calorieTarget} kcal',
                  Icons.local_fire_department_outlined,
                  AppColors.textPrimary,
                ),
                const Divider(),
                _targetRow(
                  'Protein',
                  '${profile.proteinTarget} g',
                  Icons.fitness_center,
                  AppColors.protein,
                ),
                const Divider(),
                _targetRow(
                  'Carbohydrates',
                  '${profile.carbTarget} g',
                  Icons.grain,
                  AppColors.carbs,
                ),
                const Divider(),
                _targetRow(
                  'Fat',
                  '${profile.fatTarget} g',
                  Icons.water_drop_outlined,
                  AppColors.fat,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Integrations',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.watch, color: AppColors.primary, size: 32),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Garmin Connect',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            garminViewModel.isConnected
                                ? 'Connected'
                                : 'Not connected',
                            style: TextStyle(
                              color: garminViewModel.isConnected
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (garminViewModel.isConnecting)
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      TextButton(
                        onPressed: () async {
                          if (garminViewModel.isConnected) {
                            garminViewModel.disconnect();
                            return;
                          }

                          final apiKey = await showModalBottomSheet<String>(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            builder: (context) {
                              return const GarminConnectionForm();
                            },
                          );

                          if (apiKey != null && context.mounted) {
                            await garminViewModel.connect(apiKey);
                          }
                        },
                        child: Text(
                          garminViewModel.isConnected
                              ? 'Disconnect'
                              : 'Connect',
                        ),
                      ),
                  ],
                ),

                if (garminViewModel.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    garminViewModel.errorMessage!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _targetRow(String title, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(title)),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
