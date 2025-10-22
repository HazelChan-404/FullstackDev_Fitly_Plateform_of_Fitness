import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/smart_recommendation_data.dart';
import '../../providers/smart_recommendations_provider.dart';

/// Smart Recommendations Section
/// Shows personalized workout suggestions based on training patterns
class SmartRecommendationsSection extends ConsumerWidget {
  const SmartRecommendationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendationsAsync = ref.watch(smartRecommendationsProvider);

    return recommendationsAsync.when(
      loading: () => _buildLoadingState(context),
      error: (_, __) => _buildErrorState(context),
      data: (recommendationsData) => _buildContent(context, recommendationsData),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(40.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.0),
      ),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'Error loading recommendations',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, SmartRecommendationData recommendationsData) {
    // Sort recommendations by priority (1 = highest)
    final sortedRecommendations = List<Recommendation>.from(
      recommendationsData.recommendations,
    )..sort((a, b) => a.priority.compareTo(b.priority));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Colors.amber, size: 24.0),
              const SizedBox(width: 8.0),
              Text(
                'Smart Recommendations',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),

          // Recommendations List
          ...sortedRecommendations.map(
            (recommendation) => _RecommendationCard(
              recommendation: recommendation,
            ),
          ),
        ],
      ),
    );
  }
}

/// Individual recommendation card
class _RecommendationCard extends StatelessWidget {
  final Recommendation recommendation;

  const _RecommendationCard({required this.recommendation});

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(recommendation.type.colorHex);

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon and title
          Row(
            children: [
              Text(
                recommendation.icon,
                style: const TextStyle(fontSize: 28.0),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Text(
                  recommendation.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),

          // Message
          Text(
            recommendation.message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9),
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 16.0),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Handle primary action
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${recommendation.primaryAction} - Coming soon!'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: Text(recommendation.primaryAction),
                ),
              ),
              if (recommendation.secondaryAction != null) ...[
                const SizedBox(width: 8.0),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // TODO: Handle secondary action
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${recommendation.secondaryAction} - Coming soon!'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: color,
                      side: BorderSide(color: color),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: Text(recommendation.secondaryAction!),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    return Color(int.parse(hex.substring(1), radix: 16) + 0xFF000000);
  }
}
