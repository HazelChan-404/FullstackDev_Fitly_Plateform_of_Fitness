import 'dart:io';

class IOSSimulatorHelpers {
  static Future<String> getSimulatorId() async {
    final result = await Process.run('xcrun', ['simctl', 'list', 'devices', 'available']);
    final output = result.stdout as String;
    
    // Parse simulator ID from output
    final lines = output.split('\n');
    for (final line in lines) {
      if (line.contains('iOS') && line.contains('Simulator')) {
        final parts = line.split('(');
        if (parts.length > 1) {
          return parts[1].replaceAll(')', '').trim();
        }
      }
    }
    
    throw Exception('No iOS simulator found');
  }

  static Future<void> bootSimulator(String deviceId) async {
    await Process.run('xcrun', ['simctl', 'boot', deviceId]);
  }

  static Future<void> openSimulatorApp() async {
    await Process.run('open', ['-a', 'Simulator']);
  }

  static Future<List<String>> getAvailableSimulators() async {
    final result = await Process.run('xcrun', ['simctl', 'list', 'devices', 'available']);
    final output = result.stdout as String;
    
    final List<String> simulators = [];
    final lines = output.split('\n');
    
    for (final line in lines) {
      if (line.contains('iOS') && line.contains('Simulator') && line.contains('(')) {
        // Extract simulator name and ID
        final nameMatch = RegExp(r'([A-Za-z0-9\s]+(?:Pro|SE|Plus|Max|Mini)?)(?:\s*\()').firstMatch(line);
        final idMatch = RegExp(r'\(([^)]+)\)').firstMatch(line);
        
        if (nameMatch != null && idMatch != null) {
          final name = nameMatch.group(1)?.trim();
          final id = idMatch.group(1)?.trim();
          if (name != null && id != null) {
            simulators.add('$name ($id)');
          }
        }
      }
    }
    
    return simulators;
  }

  static Future<String> getPreferredSimulatorId() async {
    final simulators = await getAvailableSimulators();
    
    // Preferred simulators in order
    final preferredOrder = [
      'iPhone 15 Pro',
      'iPhone 15',
      'iPhone 14 Pro',
      'iPhone 14',
      'iPhone 13 Pro',
      'iPhone 13',
    ];
    
    for (final preferred in preferredOrder) {
      for (final simulator in simulators) {
        if (simulator.startsWith(preferred)) {
          // Extract ID from "Name (ID)" format
          final idMatch = RegExp(r'\(([^)]+)\)').firstMatch(simulator);
          if (idMatch != null) {
            return idMatch.group(1)!;
          }
        }
      }
    }
    
    // If preferred not found, return the first available
    if (simulators.isNotEmpty) {
      final idMatch = RegExp(r'\(([^)]+)\)').firstMatch(simulators.first);
      if (idMatch != null) {
        return idMatch.group(1)!;
      }
    }
    
    throw Exception('No suitable iOS simulator found');
  }

  static Future<bool> isSimulatorRunning(String deviceId) async {
    final result = await Process.run('xcrun', ['simctl', 'list', 'devices']);
    final output = result.stdout as String;
    
    // Look for the device ID in the output and check if it's marked as booted
    final devicePattern = RegExp('$deviceId.*Booted', caseSensitive: false);
    return devicePattern.hasMatch(output);
  }

  static Future<void> ensureSimulatorReady(String deviceId) async {
    // Check if simulator is already running
    final isRunning = await isSimulatorRunning(deviceId);
    
    if (!isRunning) {
      print('Booting iOS simulator: $deviceId');
      await bootSimulator(deviceId);
      
      // Wait a bit for simulator to fully boot
      await Future.delayed(const Duration(seconds: 3));
    }
    
    // Ensure Simulator app is open
    await openSimulatorApp();
    
    // Additional wait for UI to be ready
    await Future.delayed(const Duration(seconds: 2));
  }

  static Future<void> shutdownSimulator(String deviceId) async {
    await Process.run('xcrun', ['simctl', 'shutdown', deviceId]);
  }

  static Future<void> deleteSimulator(String deviceId) async {
    await Process.run('xcrun', ['simctl', 'delete', deviceId]);
  }

  static Future<void> resetSimulatorContentAndSettings(String deviceId) async {
    await Process.run('xcrun', ['simctl', 'erase', deviceId]);
  }

  static Future<Map<String, String>> getSimulatorInfo(String deviceId) async {
    final result = await Process.run('xcrun', ['simctl', 'list', 'devices', '--json']);
    final output = result.stdout as String;
    
    try {
      // Parse JSON output (simplified parsing)
      final devicePattern = RegExp('"$deviceId":\\s*{[^}]*"name":\\s*"([^"]+)"[^}]*"state":\\s*"([^"]+)"[^}]*}');
      final match = devicePattern.firstMatch(output);
      
      if (match != null) {
        return {
          'name': match.group(1) ?? 'Unknown',
          'state': match.group(2) ?? 'Unknown',
          'id': deviceId,
        };
      }
    } catch (e) {
      // Fallback to basic info
    }
    
    return {
      'name': deviceId,
      'state': 'Unknown',
      'id': deviceId,
    };
  }
}
