import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/shared/settings_card.dart';

/// Measurement preferences screen
class MeasurementPreferencesScreen extends ConsumerWidget {
  const MeasurementPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Measurement Preferences'),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            SettingsCard(
              child: Text('Measurement preferences coming soon...'),
            ),
          ],
        ),
      ),
    );
  }
}
