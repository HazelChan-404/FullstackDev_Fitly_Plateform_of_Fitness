import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/text_styles.dart';
import '../../../shared/theme/colors.dart';
import '../providers/mock_providers.dart';

class WaterIntakeTracker extends ConsumerWidget {
  const WaterIntakeTracker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waterIntake = ref.watch(waterIntakeProvider);

    final currentGlasses = waterIntake['currentGlasses'] as int;
    final goalGlasses = waterIntake['goalGlasses'] as int;
    final currentML = waterIntake['currentML'] as int;
    final goalML = waterIntake['goalML'] as int;
    final lastDrinkTime = waterIntake['lastDrinkTime'] as DateTime;

    final percentage = goalGlasses > 0 ? currentGlasses / goalGlasses : 0.0;
    final isGoalMet = currentGlasses >= goalGlasses;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Water Intake',
                      style: AppTextStyles.h3(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stay hydrated throughout the day',
                      style: AppTextStyles.bodyMedium(context).copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.cyan.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.water_drop,
                    color: Colors.cyan,
                    size: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Main Progress Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.cyan.withValues(alpha: 0.1),
                    Colors.blue.withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.cyan.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  // Progress Circle and Stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildProgressCircle(context, percentage, isGoalMet),
                      _buildStats(context, currentGlasses, goalGlasses, currentML, goalML),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Progress Bar
                  LinearProgressIndicator(
                    value: percentage.clamp(0.0, 1.0),
                    backgroundColor: Colors.cyan.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isGoalMet ? Colors.green : Colors.cyan,
                    ),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 12),

                  // Last Drink Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Last drink: ${_formatLastDrinkTime(lastDrinkTime)}',
                        style: AppTextStyles.bodySmall(context).copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Quick Add Buttons
            _buildQuickAddButtons(context, ref, currentGlasses, goalGlasses),

            const SizedBox(height: 20),

            // Hydration Tips
            _buildHydrationTips(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCircle(BuildContext context, double percentage, bool isGoalMet) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        children: [
          // Background circle
          SizedBox(
            width: 100,
            height: 100,
            child: CircularProgressIndicator(
              value: 1.0,
              backgroundColor: Colors.cyan.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.cyan.withValues(alpha: 0.2),
              ),
              strokeWidth: 8,
            ),
          ),
          // Progress circle
          SizedBox(
            width: 100,
            height: 100,
            child: CircularProgressIndicator(
              value: percentage.clamp(0.0, 1.0),
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(
                isGoalMet ? Colors.green : Colors.cyan,
              ),
              strokeWidth: 8,
            ),
          ),
          // Center text
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${(percentage * 100).toInt()}%',
                  style: AppTextStyles.metricValue(context).copyWith(
                    color: isGoalMet ? Colors.green : Colors.cyan,
                    fontSize: 24,
                  ),
                ),
                Text(
                  'of goal',
                  style: AppTextStyles.caption(context).copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(BuildContext context, int currentGlasses, int goalGlasses, int currentML, int goalML) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$currentGlasses',
              style: AppTextStyles.metricValue(context).copyWith(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.cyan,
              ),
            ),
            Text(
              ' / $goalGlasses glasses',
              style: AppTextStyles.bodyLarge(context).copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${currentML}ml / ${goalML}ml',
          style: AppTextStyles.bodyMedium(context).copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAddButtons(BuildContext context, WidgetRef ref, int currentGlasses, int goalGlasses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Add',
          style: AppTextStyles.bodyMedium(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _addWater(ref, 1),
                icon: const Icon(Icons.local_drink, size: 20),
                label: const Text('1 Glass\n250ml'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: BorderSide(color: Colors.cyan.withValues(alpha: 0.5)),
                  foregroundColor: Colors.cyan,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _addWater(ref, 2),
                icon: const Icon(Icons.local_drink, size: 20),
                label: const Text('2 Glasses\n500ml'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: BorderSide(color: Colors.cyan.withValues(alpha: 0.5)),
                  foregroundColor: Colors.cyan,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _addWater(ref, 4),
                icon: const Icon(Icons.local_cafe, size: 20),
                label: const Text('1 Bottle\n1L'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: BorderSide(color: Colors.blue.withValues(alpha: 0.5)),
                  foregroundColor: Colors.blue,
                ),
              ),
            ),
          ],
        ),
        if (currentGlasses > 0) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _removeWater(ref, 1),
              icon: const Icon(Icons.remove, size: 20),
              label: const Text('Remove 1 Glass'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 8),
                side: BorderSide(color: Colors.red.withValues(alpha: 0.5)),
                foregroundColor: Colors.red,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHydrationTips(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: Colors.blue,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Hydration Tips',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(3, (index) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: Text(
                    _getHydrationTip(index),
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  String _getHydrationTip(int index) {
    final tips = [
      'Drink a glass of water first thing in the morning to kickstart your metabolism',
      'Keep a water bottle visible throughout the day as a reminder to stay hydrated',
      'Set reminders on your phone to drink water every 2 hours during the day',
    ];
    return tips[index];
  }

  String _formatLastDrinkTime(DateTime lastDrinkTime) {
    final now = DateTime.now();
    final difference = now.difference(lastDrinkTime);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min${difference.inMinutes > 1 ? 's' : ''} ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    }
  }

  void _addWater(WidgetRef ref, int glasses) {
    // TODO: Implement water addition logic
    // This would typically update a state provider or call a service
  }

  void _removeWater(WidgetRef ref, int glasses) {
    // TODO: Implement water removal logic
    // This would typically update a state provider or call a service
  }
}

class WaterHistoryChart extends StatelessWidget {
  const WaterHistoryChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Intake',
            style: AppTextStyles.bodyMedium(context).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final day = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index];
                final height = [0.7, 0.85, 0.6, 0.9, 0.75, 1.0, 0.8][index];
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 30,
                      height: 120 * height,
                      decoration: BoxDecoration(
                        color: Colors.cyan.withValues(alpha: 0.6),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      day,
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}