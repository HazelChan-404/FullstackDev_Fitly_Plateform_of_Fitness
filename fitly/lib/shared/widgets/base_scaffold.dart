import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/quick_entry/ui/quick_entry_button.dart';
import '../../app/providers/navigation_provider.dart';

class BaseScaffold extends ConsumerWidget {
  const BaseScaffold({
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    super.key,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isQuickEntryVisible = ref.watch(isQuickEntryVisibleProvider);
    final navigationNotifier = ref.watch(navigationProvider.notifier);

    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: appBar,
      body: Stack(
        children: [
          // Main content
          body,

          // Quick entry overlay (when visible)
          if (isQuickEntryVisible)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => navigationNotifier.hideQuickEntry(),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.5),
                  child: const QuickEntryOverlay(),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

// Quick entry overlay widget
class QuickEntryOverlay extends ConsumerWidget {
  const QuickEntryOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = ref.watch(selectedQuickEntryTypeProvider);
    final quickEntryConfig = ref.watch(quickEntryConfigProvider);
    final navigationNotifier = ref.watch(navigationProvider.notifier);

    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedType != null
                      ? quickEntryConfig[selectedType]!.title
                      : 'Quick Entry',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: () => navigationNotifier.hideQuickEntry(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Quick entry options
            if (selectedType == null) ...[
              // Show all options when no type is selected
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: quickEntryConfig.entries.map((entry) {
                  final type = entry.key;
                  final config = entry.value;
                  return _QuickEntryOption(
                    icon: config.icon,
                    label: config.title,
                    color: config.color,
                    onTap: () => navigationNotifier.selectQuickEntryType(type),
                  );
                }).toList(),
              ),
            ] else ...[
              // Show content for selected type
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: quickEntryConfig[selectedType]!.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      quickEntryConfig[selectedType]!.icon,
                      size: 48,
                      color: quickEntryConfig[selectedType]!.color,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Add ${quickEntryConfig[selectedType]!.title}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 20),
                    // Placeholder for actual input form
                    ElevatedButton(
                      onPressed: () {
                        // TODO: Implement actual quick entry logic
                        navigationNotifier.hideQuickEntry();
                      },
                      child: const Text('Add Entry'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Quick entry option widget
class _QuickEntryOption extends StatelessWidget {
  const _QuickEntryOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: color,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}