import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers/navigation_provider.dart';

class QuickEntryButton extends ConsumerWidget {
  const QuickEntryButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigationNotifier = ref.watch(navigationProvider.notifier);
    final isQuickEntryVisible = ref.watch(isQuickEntryVisibleProvider);

    return FloatingActionButton.extended(
      onPressed: () {
        if (isQuickEntryVisible) {
          navigationNotifier.hideQuickEntry();
        } else {
          navigationNotifier.showQuickEntry();
        }
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: isQuickEntryVisible
            ? const Icon(
                Icons.close,
                key: ValueKey('close'),
              )
            : const Icon(
                Icons.add,
                key: ValueKey('add'),
              ),
      ),
      label: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: isQuickEntryVisible
            ? const Text(
                'Close',
                key: ValueKey('close_text'),
              )
            : const Text(
                'Quick Entry',
                key: ValueKey('add_text'),
              ),
      ),
      backgroundColor: isQuickEntryVisible
          ? Theme.of(context).colorScheme.error
          : Theme.of(context).colorScheme.primary,
    );
  }
}