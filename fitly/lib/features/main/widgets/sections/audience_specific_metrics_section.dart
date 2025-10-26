import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_type_provider.dart';
import '../../services/user_type_detection_service.dart';
import '../../providers/performance_trends_provider.dart';
import '../../models/performance_trends_data.dart';
import '../../models/metric_time_range.dart';
import '../shared/metric_tile.dart';

/// Section that displays metrics tailored to the user's detected fitness type
class AudienceSpecificMetricsSection extends ConsumerWidget {
  const AudienceSpecificMetricsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userTypeMetrics = ref.watch(userTypeMetricsProvider);
    final performanceTrends = ref.watch(performanceTrendsProvider);

    return userTypeMetrics.isLoading
        ? _buildLoadingState(context)
        : userTypeMetrics.error != null
            ? _buildErrorState(context, userTypeMetrics.error!)
            : _buildContent(context, ref, userTypeMetrics, performanceTrends);
  }

  Widget _buildLoadingState(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personalized Metrics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red[400], size: 20),
              const SizedBox(width: 8),
              const Text(
                'Personalized Metrics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Unable to load personalized metrics',
            style: TextStyle(color: Colors.red[700]),
          ),
          const SizedBox(height: 4),
          Text(
            error,
            style: TextStyle(
              color: Colors.red[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    UserTypeMetrics userTypeMetrics,
    AsyncValue<PerformanceTrendsData> performanceTrends,
  ) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, userTypeMetrics),
          const SizedBox(height: 20),
          _buildUserTypeSpecificMetrics(
            context,
            ref,
            userTypeMetrics,
            performanceTrends,
          ),
          const SizedBox(height: 16),
          _buildRecommendations(context, userTypeMetrics),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserTypeMetrics userTypeMetrics) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _colorFromHex(userTypeMetrics.primaryTypeColor).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            userTypeMetrics.primaryTypeIcon,
            style: const TextStyle(fontSize: 24),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userTypeMetrics.primaryTypeName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    'Confidence: ${userTypeMetrics.confidencePercentage}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  if (userTypeMetrics.secondaryTypeName != null) ...[
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        userTypeMetrics.secondaryTypeName!,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            // TODO: Show user type details modal
          },
          icon: const Icon(Icons.info_outline),
          color: Colors.grey[600],
        ),
      ],
    );
  }

  Widget _buildUserTypeSpecificMetrics(
    BuildContext context,
    WidgetRef ref,
    UserTypeMetrics userTypeMetrics,
    AsyncValue<PerformanceTrendsData> performanceTrends,
  ) {
    switch (userTypeMetrics.primaryType) {
      case UserType.strength:
        return _buildStrengthMetrics(context, ref, performanceTrends);
      case UserType.cardio:
        return _buildCardioMetrics(context, ref, performanceTrends);
      case UserType.mixed:
        return _buildMixedMetrics(context, ref, performanceTrends);
      case UserType.beginner:
        return _buildBeginnerMetrics(context, ref, performanceTrends);
      case UserType.unknown:
        return _buildUnknownMetrics(context);
    }
  }

  Widget _buildStrengthMetrics(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<PerformanceTrendsData> performanceTrends,
  ) {
    return performanceTrends.when(
      data: (trends) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.fitness_center,
                    label: 'Workout Frequency',
                    value: '${trends.activityFrequency}',
                    color: const Color(0xFF2196F3),
                    onTap: () {
                      // TODO: Navigate to workout details
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.trending_up,
                    label: 'Progress Trend',
                    value: _getProgressTrendText(trends.overallProgressTrend),
                    color: _getProgressTrendColor(trends.overallProgressTrend),
                    onTap: () {
                      // TODO: Navigate to progress details
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.speed,
                    label: 'Consistency Score',
                    value: '${trends.consistencyScore.toInt()}%',
                    color: _getConsistencyColor(trends.consistencyScore),
                    onTap: () {
                      // TODO: Navigate to consistency details
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.calendar_today,
                    label: 'Time Range',
                    value: trends.timeRange.displayName,
                    color: const Color(0xFF2196F3),
                    onTap: () {
                      // TODO: Navigate to time range selector
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => _buildMetricsLoading(),
      error: (_, __) => _buildMetricsError(),
    );
  }

  Widget _buildCardioMetrics(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<PerformanceTrendsData> performanceTrends,
  ) {
    return performanceTrends.when(
      data: (trends) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.directions_run,
                    label: 'Workout Frequency',
                    value: '${trends.activityFrequency}',
                    color: const Color(0xFFF44336),
                    onTap: () {
                      // TODO: Navigate to cardio details
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.favorite,
                    label: 'Progress Trend',
                    value: _getProgressTrendText(trends.overallProgressTrend),
                    color: _getProgressTrendColor(trends.overallProgressTrend),
                    onTap: () {
                      // TODO: Navigate to cardio workouts
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.show_chart,
                    label: 'Consistency Score',
                    value: '${trends.consistencyScore.toInt()}%',
                    color: _getConsistencyColor(trends.consistencyScore),
                    onTap: () {
                      // TODO: Navigate to consistency details
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.timer,
                    label: 'Time Range',
                    value: trends.timeRange.displayName,
                    color: const Color(0xFFF44336),
                    onTap: () {
                      // TODO: Navigate to session details
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => _buildMetricsLoading(),
      error: (_, __) => _buildMetricsError(),
    );
  }

  Widget _buildMixedMetrics(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<PerformanceTrendsData> performanceTrends,
  ) {
    return performanceTrends.when(
      data: (trends) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.balance,
                    label: 'Training Balance',
                    value: 'Balanced',
                    color: const Color(0xFF9C27B0),
                    onTap: () {
                      // TODO: Navigate to balance details
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.repeat,
                    label: 'Total Workouts',
                    value: '${trends.activityFrequency}',
                    color: const Color(0xFF9C27B0),
                    onTap: () {
                      // TODO: Navigate to workout history
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.fitness_center,
                    label: 'Progress Trend',
                    value: _getProgressTrendText(trends.overallProgressTrend),
                    color: _getProgressTrendColor(trends.overallProgressTrend),
                    onTap: () {
                      // TODO: Navigate to strength details
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.directions_run,
                    label: 'Consistency Score',
                    value: '${trends.consistencyScore.toInt()}%',
                    color: _getConsistencyColor(trends.consistencyScore),
                    onTap: () {
                      // TODO: Navigate to cardio details
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => _buildMetricsLoading(),
      error: (_, __) => _buildMetricsError(),
    );
  }

  Widget _buildBeginnerMetrics(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<PerformanceTrendsData> performanceTrends,
  ) {
    return performanceTrends.when(
      data: (trends) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.eco,
                    label: 'Workouts Completed',
                    value: '${trends.activityFrequency}',
                    color: const Color(0xFF4CAF50),
                    onTap: () {
                      // TODO: Navigate to workout history
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.calendar_today,
                    label: 'This Week',
                    value: trends.timeRange.displayName,
                    color: const Color(0xFF4CAF50),
                    onTap: () {
                      // TODO: Navigate to this week's workouts
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.speed,
                    label: 'Consistency Score',
                    value: '${trends.consistencyScore.toInt()}%',
                    color: _getConsistencyColor(trends.consistencyScore),
                    onTap: () {
                      // TODO: Navigate to time details
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.trending_up,
                    label: 'Progress Trend',
                    value: _getProgressTrendText(trends.overallProgressTrend),
                    color: _getProgressTrendColor(trends.overallProgressTrend),
                    onTap: () {
                      // TODO: Navigate to consistency details
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => _buildMetricsLoading(),
      error: (_, __) => _buildMetricsError(),
    );
  }

  Widget _buildUnknownMetrics(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Icon(Icons.info_outline, color: Colors.grey[400], size: 48),
          const SizedBox(height: 12),
          Text(
            'Keep Working Out!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete a few more workouts to see personalized metrics tailored to your fitness type.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsLoading() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricsError() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red[400], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Unable to load metrics',
              style: TextStyle(
                color: Colors.red[700],
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendations(BuildContext context, UserTypeMetrics userTypeMetrics) {
    final recommendations = userTypeMetrics.recommendations.take(2).toList();
    
    if (recommendations.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _colorFromHex(userTypeMetrics.primaryTypeColor).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _colorFromHex(userTypeMetrics.primaryTypeColor).withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: _colorFromHex(userTypeMetrics.primaryTypeColor),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Recommendations',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _colorFromHex(userTypeMetrics.primaryTypeColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...recommendations.map(
            (recommendation) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _colorFromHex(userTypeMetrics.primaryTypeColor),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      recommendation,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getProgressTrendText(ProgressTrend trend) {
    switch (trend) {
      case ProgressTrend.up:
        return 'Improving';
      case ProgressTrend.down:
        return 'Declining';
      case ProgressTrend.stable:
        return 'Stable';
    }
  }

  Color _getProgressTrendColor(ProgressTrend trend) {
    switch (trend) {
      case ProgressTrend.up:
        return Colors.green;
      case ProgressTrend.down:
        return Colors.red;
      case ProgressTrend.stable:
        return Colors.orange;
    }
  }

  Color _getConsistencyColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _timeRangeLabel(MetricTimeRange timeRange) {
    switch (timeRange) {
      case MetricTimeRange.lastWeek:
        return 'week';
      case MetricTimeRange.lastMonth:
        return 'month';
      default:
        return 'period';
    }
  }

  Color _colorFromHex(String hexColor) {
    final hexCode = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }
}
