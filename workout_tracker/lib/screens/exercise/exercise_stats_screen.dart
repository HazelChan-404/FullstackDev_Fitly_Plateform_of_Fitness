import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:workout_tracker/providers/exercise_stats_providers_mock.dart';
import 'package:workout_tracker/widgets/app_bar.dart';
import 'package:workout_tracker/widgets/loading_widget.dart';
import 'package:workout_tracker/widgets/error_widget.dart';

/// Exercise statistics and trends screen
class ExerciseStatsScreen extends ConsumerWidget {
  final String exerciseId;
  final String exerciseName;

  const ExerciseStatsScreen({
    super.key,
    required this.exerciseId,
    required this.exerciseName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(exerciseStatsProvider(exerciseId));
    final trendsAsync = ref.watch(exerciseTrendsProvider(exerciseId));
    final comparisonAsync = ref.watch(exerciseComparisonProvider(exerciseId));

    return Scaffold(
      appBar: AppAppBar(
        title: exerciseName,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Key Stats Cards
            statsAsync.when(
              data: (stats) => _buildKeyStats(context, stats!),
              loading: () => const SizedBox(
                height: 120,
                child: LoadingWidget(message: ''),
              ),
              error: (error, stackTrace) => Container(
                height: 120,
                alignment: Alignment.center,
                child: Text('Error loading stats: $error'),
              ),
            ),

            const SizedBox(height: 24),

            // Progress Trends
            trendsAsync.when(
              data: (trends) => _buildProgressTrends(context, trends!),
              loading: () => const SizedBox(
                height: 200,
                child: LoadingWidget(message: ''),
              ),
              error: (error, stackTrace) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 24),

            // Performance Comparison
            comparisonAsync.when(
              data: (comparison) => _buildPerformanceComparison(context, comparison!),
              loading: () => const SizedBox(
                height: 120,
                child: LoadingWidget(message: ''),
              ),
              error: (error, stackTrace) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 24),

            // Recent Sessions
            Text(
              'Recent Sessions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            statsAsync.when(
              data: (stats) => _buildRecentSessions(context, stats!),
              loading: () => const SizedBox(
                height: 120,
                child: LoadingWidget(message: 'Loading sessions...'),
              ),
              error: (error, stackTrace) => AppErrorWidget(
                message: error.toString(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyStats(BuildContext context, ExerciseStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance Overview',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildStatCard(
              context,
              'Total Workouts',
              '${stats.totalWorkouts}',
              Icons.fitness_center,
              Colors.blue,
            ),
            _buildStatCard(
              context,
              'PR Weight',
              '${stats.personalRecordWeight.toStringAsFixed(1)}kg',
              Icons.emoji_events,
              Colors.amber,
            ),
            _buildStatCard(
              context,
              'PR Reps',
              '${stats.personalRecordReps}',
              Icons.trending_up,
              Colors.green,
            ),
            _buildStatCard(
              context,
              'Total Volume',
              '${(stats.totalVolume / 1000).toStringAsFixed(1)}t',
              Icons.fitness_center,
              Colors.purple,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressTrends(BuildContext context, ExerciseTrend trends) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${trends.period} Trends',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _buildTrendChart(context, 'Volume (kg)', trends.volumeTrend, Colors.blue, trends.volumeChange),
            const SizedBox(height: 16),
            if (trends.weightTrend.isNotEmpty) ...[
              _buildTrendChart(context, 'Weight (kg)', trends.weightTrend, Colors.green, trends.weightChange),
              const SizedBox(height: 16),
            ],
            _buildTrendChart(context, 'Reps', trends.repsTrend, Colors.orange, trends.repsChange),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendChart(BuildContext context, String title, List<TrendDataPoint> data, Color color, double change) {
    if (data.isEmpty) return const SizedBox.shrink();

    // Take only last 7 data points for cleaner display
    final recentData = data.length > 7 ? data.sublist(data.length - 7) : data;
    final maxValue = recentData.map((d) => d.value).reduce((a, b) => a > b ? a : b);
    final minValue = recentData.map((d) => d.value).reduce((a, b) => a < b ? a : b);
    final range = maxValue - minValue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              children: [
                Icon(
                  change >= 0 ? Icons.trending_up : Icons.trending_down,
                  size: 16,
                  color: change >= 0 ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 4),
                Text(
                  '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: change >= 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: recentData.asMap().entries.map((entry) {
              final index = entry.key;
              final point = entry.value;
              final height = range > 0 ? ((point.value - minValue) / range) * 60 : 30;

              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 12,
                    height: height.toDouble(),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    point.label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    point.value.toStringAsFixed(0),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceComparison(BuildContext context, Map<String, dynamic> comparison) {
    final current = comparison['currentPeriod'] as Map<String, dynamic>;
    final previous = comparison['previousPeriod'] as Map<String, dynamic>;
    final improvement = comparison['improvement'] as Map<String, dynamic>;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance Comparison',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _buildComparisonRow(
              context,
              'Average Weight',
              '${current['avgWeight']?.toStringAsFixed(1) ?? 0}kg',
              '${previous['avgWeight']?.toStringAsFixed(1) ?? 0}kg',
              improvement['weightImprovement'] as double,
            ),
            const SizedBox(height: 12),
            _buildComparisonRow(
              context,
              'Average Reps',
              '${current['avgReps']?.toStringAsFixed(1) ?? 0}',
              '${previous['avgReps']?.toStringAsFixed(1) ?? 0}',
              improvement['repsImprovement'] as double,
            ),
            const SizedBox(height: 12),
            _buildComparisonRow(
              context,
              'Total Volume',
              '${((current['totalVolume'] as num) / 1000).toStringAsFixed(1)}t',
              '${((previous['totalVolume'] as num) / 1000).toStringAsFixed(1)}t',
              improvement['volumeImprovement'] as double,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonRow(BuildContext context, String label, String current, String previous, double improvement) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                current,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('vs'),
              Text(previous),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    improvement >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 16,
                    color: improvement >= 0 ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '${improvement >= 0 ? '+' : ''}${improvement.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      color: improvement >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentSessions(BuildContext context, ExerciseStats stats) {
    if (stats.sessions.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.history,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 8),
                Text(
                  'No recent sessions',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      child: Column(
        children: stats.sessions.take(5).map((session) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: session.isPersonalRecord
                ? Colors.amber.withValues(alpha: 0.2)
                : Theme.of(context).primaryColor.withValues(alpha: 0.1),
              child: Icon(
                session.isPersonalRecord ? Icons.emoji_events : Icons.fitness_center,
                size: 20,
                color: session.isPersonalRecord
                  ? Colors.amber
                  : Theme.of(context).primaryColor,
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(session.workoutName),
                ),
                if (session.isPersonalRecord) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'PR',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Text(
              DateFormat('MMM d, yyyy • h:mm a').format(session.date),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (session.sessionWeight > 0)
                  Text(
                    '${session.sessionWeight.toStringAsFixed(1)}kg',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                Text(
                  '${session.sessionReps} reps',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (session.sessionVolume > 0)
                  Text(
                    '${session.sessionVolume.toStringAsFixed(0)}kg total',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
              ],
            ),
            onTap: () {
              // TODO: Navigate to workout details
            },
          );
        }).toList(),
      ),
    );
  }
}