import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/widgets/common/loading_widget.dart';
import 'package:workout_tracker/widgets/common/error_widget.dart';
import 'package:workout_tracker/widgets/navigation/app_bar.dart';
import 'package:workout_tracker/widgets/stats/stats_summary_card.dart';
import 'package:workout_tracker/widgets/stats/workout_chart.dart';
import 'package:workout_tracker/widgets/stats/personal_records_widget.dart';

/// Statistics and analytics screen
class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onDateRangeChanged(DateTimeRange range) {
    setState(() {
      _selectedDateRange = range;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Statistics',
        actions: [
          IconButton(
            onPressed: () => _showDateRangePicker(context),
            icon: const Icon(Icons.date_range),
            tooltip: 'Select Date Range',
          ),
        ],
      ),
      body: Column(
        children: [
          // Date Range Selector
          _buildDateRangeSelector(context),

          // Tabs
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Overview'),
              Tab(text: 'Progress'),
              Tab(text: 'Records'),
            ],
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(context),
                _buildProgressTab(context),
                _buildRecordsTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRangeSelector(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _showDateRangePicker(context),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.date_range),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _selectedDateRange != null
                            ? '${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}'
                            : 'Select Date Range',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(BuildContext context) {
    if (_selectedDateRange == null) {
      return const Center(
        child: Text('Please select a date range'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Summary Cards
          _buildSummaryCards(context),

          const SizedBox(height: 24),

          // Workout Trends Chart
          WorkoutChartWidget(
            title: 'Workout Trends',
            dateRange: _selectedDateRange!,
            chartType: ChartType.workoutFrequency,
          ),

          const SizedBox(height: 24),

          // Volume Trends Chart
          WorkoutChartWidget(
            title: 'Training Volume',
            dateRange: _selectedDateRange!,
            chartType: ChartType.volume,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressTab(BuildContext context) {
    if (_selectedDateRange == null) {
      return const Center(
        child: Text('Please select a date range'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Exercise Progress Charts
          WorkoutChartWidget(
            title: 'Strength Progress',
            dateRange: _selectedDateRange!,
            chartType: ChartType.strengthProgress,
          ),

          const SizedBox(height: 24),

          WorkoutChartWidget(
            title: 'Cardio Progress',
            dateRange: _selectedDateRange!,
            chartType: ChartType.cardioProgress,
          ),

          const SizedBox(height: 24),

          WorkoutChartWidget(
            title: 'Body Weight Trends',
            dateRange: _selectedDateRange!,
            chartType: ChartType.bodyWeight,
          ),
        ],
      ),
    );
  }

  Widget _buildRecordsTab(BuildContext context) {
    return const PersonalRecordsWidget();
  }

  Widget _buildSummaryCards(BuildContext context) {
    if (_selectedDateRange == null) {
      return const SizedBox.shrink();
    }

    final statsState = ref.watch(
      workoutStatsProvider(_selectedDateRange!.start, _selectedDateRange!.end),
    );

    return statsState.when(
      data: (stats) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: StatsSummaryCard(
                    title: 'Total Workouts',
                    value: stats.totalWorkouts.toString(),
                    icon: Icons.fitness_center,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatsSummaryCard(
                    title: 'Total Volume',
                    value: '${stats.totalVolume.toStringAsFixed(0)} kg',
                    icon: Icons.trending_up,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatsSummaryCard(
                    title: 'Duration',
                    value: _formatDuration(stats.totalDuration),
                    icon: Icons.access_time,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatsSummaryCard(
                    title: 'Calories',
                    value: '${stats.totalCalories}',
                    icon: Icons.local_fire_department,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => ErrorDisplayWidget(
        message: 'Failed to load statistics',
        details: error.toString(),
        onRetry: () => ref.refresh(
          workoutStatsProvider(_selectedDateRange!.start, _selectedDateRange!.end),
        ),
      ),
    );
  }

  void _showDateRangePicker(BuildContext context) {
    showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme,
          ),
          child: child!,
        );
      },
    ).then((range) {
      if (range != null) {
        _onDateRangeChanged(range);
      }
    });
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
}