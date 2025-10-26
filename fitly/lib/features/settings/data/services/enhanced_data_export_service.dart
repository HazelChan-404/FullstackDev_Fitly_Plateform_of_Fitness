import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/data_export_model.dart';
import 'data_export_service.dart';

/// Enhanced service for exporting and importing user data with advanced features
class EnhancedDataExportService extends DataExportService {
  static const String _exportFolder = 'exports';
  static const String _importFolder = 'imports';
  static const String _historyKey = 'export_history';
  static const String _scheduleKey = 'export_schedule';
  static const String _batchKey = 'batch_exports';

  /// Batch export multiple data configurations
  Stream<BatchExportResult> batchExport(List<DataExportConfig> configs) async* {
    try {
      yield const BatchExportResult.inProgress(
        progress: 0.0,
        currentOperation: 'Initializing batch export...',
        completedCount: 0,
        totalCount: configs.length,
      );

      final results = <DataExportResult>[];
      int completedCount = 0;

      for (int i = 0; i < configs.length; i++) {
        final config = configs[i];
        
        yield BatchExportResult.inProgress(
          progress: i / configs.length,
          currentOperation: 'Exporting ${config.format.displayName.toUpperCase()} data (${i + 1}/${configs.length})...',
          completedCount: completedCount,
          totalCount: configs.length,
        );

        // Export individual configuration
        await for (final result in exportData(config)) {
          if (result.maybeMap(success: (s) => s, orElse: () => null) != null) {
            results.add(result);
            completedCount++;
            
            // Save to history
            await _saveExportToHistory(result.maybeMap(success: (s) => s, orElse: () => null)!, config);
            
            yield BatchExportResult.inProgress(
              progress: (i + 1) / configs.length,
              currentOperation: 'Completed ${config.format.displayName.toUpperCase()} export (${completedCount}/${configs.length})',
              completedCount: completedCount,
              totalCount: configs.length,
            );
          } else if (result.maybeMap(failure: (f) => f, orElse: () => null) != null) {
            results.add(result);
            yield BatchExportResult.failure(
              errorMessage: 'Batch export failed: ${result.maybeMap(failure: (f) => f, orElse: () => null)!.errorMessage}',
              completedResults: results,
              completedCount: completedCount,
              totalCount: configs.length,
            );
            return;
          }
        }
      }

      yield BatchExportResult.success(
        completedResults: results,
        completedCount: completedCount,
        totalCount: configs.length,
      );
    } catch (e) {
      yield BatchExportResult.failure(
        errorMessage: 'Batch export failed: ${e.toString()}',
        completedCount: 0,
        totalCount: configs.length,
      );
    }
  }

  /// Schedule automatic exports
  Future<bool> scheduleExport(ExportSchedule schedule) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save schedule configuration
      final schedules = await getScheduledExports();
      schedules.add(schedule);
      
      final schedulesJson = schedules.map((s) => s.toJson()).toList();
      await prefs.setString(_scheduleKey, jsonEncode(schedulesJson));
      
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get all scheduled exports
  Future<List<ExportSchedule>> getScheduledExports() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final schedulesJson = prefs.getString(_scheduleKey);
      
      if (schedulesJson == null) return [];
      
      final schedulesList = jsonDecode(schedulesJson) as List;
      return schedulesList
          .map((json) => ExportSchedule.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Remove scheduled export
  Future<bool> removeScheduledExport(String scheduleId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final schedules = await getScheduledExports();
      
      schedules.removeWhere((schedule) => schedule.id == scheduleId);
      
      final schedulesJson = schedules.map((s) => s.toJson()).toList();
      await prefs.setString(_scheduleKey, jsonEncode(schedulesJson));
      
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Preview import data before importing
  Future<ImportPreview> previewImportData(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Import file not found');
      }

      final fileContent = await file.readAsString();
      final extension = filePath.split('.').last.toLowerCase();

      final preview = await _generateImportPreview(fileContent, extension);
      return preview;
    } catch (e) {
      throw Exception('Failed to preview import data: $e');
    }
  }

  /// Get export history
  Future<List<ExportHistoryEntry>> getExportHistory({int limit = 50}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString(_historyKey);
      
      if (historyJson == null) return [];
      
      final historyList = jsonDecode(historyJson) as List;
      final entries = historyList
          .map((json) => ExportHistoryEntry.fromJson(json as Map<String, dynamic>))
          .toList();
      
      // Sort by date (newest first) and limit
      entries.sort((a, b) => b.exportTime.compareTo(a.exportTime));
      return entries.take(limit).toList();
    } catch (e) {
      return [];
    }
  }

  /// Clear export history
  Future<bool> clearExportHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_historyKey);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get export statistics
  Future<ExportStatistics> getExportStatistics() async {
    try {
      final history = await getExportHistory();
      
      int totalExports = history.length;
      int totalFiles = 0;
      int totalSize = 0;
      
      final formatCounts = <String, int>{};
      final categoryCounts = <String, int>{};
      
      for (final entry in history) {
        totalFiles += 1; // Each export entry represents one file
        totalSize += entry.fileSizeBytes;
        
        // Count formats
        final format = entry.format;
        formatCounts[format] = (formatCounts[format] ?? 0) + 1;
        
        // Count categories
        for (final category in entry.categories) {
          categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
        }
      }

      return ExportStatistics(
        totalExports: totalExports,
        totalFiles: totalFiles,
        totalSizeBytes: totalSize,
        averageFileSize: totalFiles > 0 ? totalSize / totalFiles : 0,
        formatBreakdown: formatCounts,
        categoryBreakdown: categoryCounts,
        lastExportTime: history.isNotEmpty ? history.first.exportTime : null,
        mostUsedFormat: formatCounts.isNotEmpty 
            ? formatCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key
            : null,
      );
    } catch (e) {
      throw Exception('Failed to get export statistics: $e');
    }
  }

  /// Export with custom naming
  Stream<DataExportResult> exportDataWithCustomName(
    DataExportConfig config,
    String customFileName,
  ) async* {
    try {
      // Create a modified config with custom filename
      yield const DataExportResult.inProgress(
        progress: 0.1,
        currentOperation: 'Preparing custom export...',
      );

      final appDir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${appDir.path}/$_exportFolder');
      
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }

      yield const DataExportResult.inProgress(
        progress: 0.2,
        currentOperation: 'Collecting data...',
      );

      final exportData = await _collectExportDataEnhanced(config);

      yield const DataExportResult.inProgress(
        progress: 0.5,
        currentOperation: 'Processing data...',
      );

      // Use custom filename
      final filename = '$customFileName${config.format.extension}';
      final filePath = '${exportDir.path}/$filename';

      yield const DataExportResult.inProgress(
        progress: 0.7,
        currentOperation: 'Writing file...',
      );

      final file = File(filePath);
      await file.writeAsString(exportData);

      yield const DataExportResult.inProgress(
        progress: 0.9,
        currentOperation: 'Finalizing...',
      );

      final fileSize = await file.length();
      final recordCount = _countRecordsEnhanced(exportData);

      final result = DataExportResult.success(
        filePath: filePath,
        fileSizeBytes: fileSize,
        exportTime: DateTime.now(),
        recordCount: recordCount,
      );

      // Save to history
      await _saveExportToHistory(result, config, customName: customFileName);

      yield result;
    } catch (e) {
      yield DataExportResult.failure(
        errorMessage: 'Custom export failed: ${e.toString()}',
        exportTime: DateTime.now(),
      );
    }
  }

  // Private helper methods

  Future<void> _saveExportToHistory(
    dynamic result,
    DataExportConfig config, {
    String? customName,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString(_historyKey);
      
      final history = historyJson != null
          ? (jsonDecode(historyJson) as List)
              .map((json) => ExportHistoryEntry.fromJson(json as Map<String, dynamic>))
              .toList()
          : <ExportHistoryEntry>[];

      // Determine categories
      final categories = <String>[];
      if (config.includeWorkouts) categories.add('Workouts');
      if (config.includeExercises) categories.add('Exercises');
      if (config.includeMeasurements) categories.add('Measurements');
      if (config.includeUserProfile) categories.add('User Profile');

      final entry = ExportHistoryEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        filePath: result.filePath,
        fileName: customName ?? result.filePath.split('/').last,
        fileSizeBytes: result.fileSizeBytes,
        recordCount: result.recordCount,
        exportTime: result.exportTime,
        format: config.format.displayName,
        categories: categories,
        includePrivateData: config.includeSensitiveData,
        compressionEnabled: config.compressFile,
      );

      history.add(entry);
      
      // Keep only last 100 entries
      if (history.length > 100) {
        history.removeRange(0, history.length - 100);
      }

      final historyJsonEncoded = jsonEncode(history.map((e) => e.toJson()).toList());
      await prefs.setString(_historyKey, historyJsonEncoded);
    } catch (e) {
      // Log error but don't fail the export
      print('Failed to save export to history: $e');
    }
  }

  Future<ImportPreview> _generateImportPreview(String content, String extension) async {
    final categories = <String, int>{};
    int totalRecords = 0;
    final sampleData = <Map<String, dynamic>>[];

    try {
      if (extension == 'json') {
        final jsonData = jsonDecode(content) as Map<String, dynamic>;
        
        for (final entry in jsonData.entries) {
          if (entry.value is List) {
            final records = entry.value as List;
            categories[entry.key] = records.length;
            totalRecords += records.length;
            
            // Add sample data (first 3 records)
            for (int i = 0; i < 3 && i < records.length; i++) {
              sampleData.add({
                'category': entry.key,
                'data': records[i],
                'index': i + 1,
              });
            }
          }
        }
      } else if (extension == 'csv') {
        final rows = const CsvToListConverter().convert(content);
        
        if (rows.isNotEmpty) {
          // Infer categories from headers or structure
          categories['CSV Data'] = rows.length - 1; // Subtract header row
          totalRecords = rows.length - 1;
          
          // Add sample data (first 3 rows)
          for (int i = 1; i < 4 && i < rows.length; i++) {
            final headers = rows[0] as List<String>;
            final values = rows[i] as List;
            
            final rowMap = <String, dynamic>{};
            for (int j = 0; j < headers.length && j < values.length; j++) {
              rowMap[headers[j]] = values[j];
            }
            
            sampleData.add({
              'category': 'CSV Data',
              'data': rowMap,
              'index': i,
            });
          }
        }
      }

      // Analyze potential conflicts
      final conflicts = await _analyzePotentialConflicts(content, extension);

      return ImportPreview(
        categories: categories,
        totalRecords: totalRecords,
        sampleData: sampleData,
        potentialConflicts: conflicts,
        estimatedImportTime: Duration(seconds: (totalRecords / 10).ceil()),
      );
    } catch (e) {
      throw Exception('Failed to generate import preview: $e');
    }
  }

  Future<List<PotentialConflict>> _analyzePotentialConflicts(
    String content,
    String extension,
  ) async {
    final conflicts = <PotentialConflict>[];

    try {
      // This would typically check against existing database records
      // For now, simulating some potential conflicts
      
      if (extension == 'json') {
        final jsonData = jsonDecode(content) as Map<String, dynamic>;
        
        if (jsonData['workouts'] != null) {
          final workouts = jsonData['workouts'] as List;
          
          // Simulate duplicate workout detection
          for (int i = 0; i < workouts.length && i < 3; i++) {
            final workout = workouts[i];
            if (workout['id'] != null) {
              conflicts.add(PotentialConflict(
                type: ConflictType.duplicate,
                category: 'Workouts',
                identifier: workout['id'].toString(),
                description: 'Workout "${workout['name'] ?? 'Unknown'}" may already exist',
                resolution: ConflictResolution.skip,
              ));
            }
          }
        }
        
        // Simulate data format conflicts
        if (jsonData['userProfile'] != null) {
          final profile = jsonData['userProfile'] as Map<String, dynamic>;
          
          if (profile['weight'] != null && 
              (profile['weight'] is! num || (profile['weight'] as num) <= 0)) {
            conflicts.add(PotentialConflict(
              type: ConflictType.dataFormat,
              category: 'User Profile',
              identifier: 'weight',
              description: 'Weight value appears to be invalid',
              resolution: ConflictResolution.manual,
            ));
          }
        }
      }

    } catch (e) {
      // Add a general conflict if analysis fails
      conflicts.add(PotentialConflict(
        type: ConflictType.unknown,
        category: 'General',
        identifier: 'analysis_error',
        description: 'Could not fully analyze potential conflicts',
        resolution: ConflictResolution.manual,
      ));
    }

    return conflicts;
  }

  /// Run scheduled exports (called by background service)
  Future<void> runScheduledExports() async {
    try {
      final schedules = await getScheduledExports();
      final now = DateTime.now();

      for (final schedule in schedules) {
        if (schedule.shouldRun(now)) {
          await for (final result in exportData(schedule.config)) {
            // Handle result as needed
            if (result.maybeMap(success: (s) => s, orElse: () => null) != null) {
              await _saveExportToHistory(result.maybeMap(success: (s) => s, orElse: () => null)!, schedule.config);
            }
          }
        }
      }
    } catch (e) {
      print('Failed to run scheduled exports: $e');
    }
  }

  // Enhanced helper methods

  Future<String> _collectExportDataEnhanced(DataExportConfig config) async {
    // This would typically collect data from the database
    // For now, returning mock data based on format
    final mockData = {
      'workouts': [
        {
          'id': 1,
          'name': 'Morning Workout',
          'date': '2024-01-15',
          'exercises': ['Push-ups', 'Squats'],
        },
        {
          'id': 2,
          'name': 'Evening Workout',
          'date': '2024-01-16',
          'exercises': ['Running', 'Plank'],
        },
      ],
      'exercises': [
        {'id': 1, 'name': 'Push-ups', 'category': 'Strength'},
        {'id': 2, 'name': 'Squats', 'category': 'Strength'},
        {'id': 3, 'name': 'Running', 'category': 'Cardio'},
      ],
      'userProfile': {
        'name': 'John Doe',
        'age': 30,
        'weight': 75.0,
        'height': 180.0,
      },
    };

    if (config.format == const ExportFormat.json()) {
      return jsonEncode(mockData);
    } else if (config.format == const ExportFormat.csv()) {
      // Convert to CSV format
      final csvData = <List<String>>[];
      
      if (config.includeWorkouts) {
        csvData.add(['Workout ID', 'Name', 'Date', 'Exercises']);
        for (final workout in mockData['workouts'] as List) {
          csvData.add([
            workout['id'].toString(),
            workout['name'],
            workout['date'],
            (workout['exercises'] as List).join(', '),
          ]);
        }
      }

      if (config.includeExercises) {
        csvData.add([]); // Empty row separator
        csvData.add(['Exercise ID', 'Name', 'Category']);
        for (final exercise in mockData['exercises'] as List) {
          csvData.add([
            exercise['id'].toString(),
            exercise['name'],
            exercise['category'],
          ]);
        }
      }

      return const ListToCsvConverter().convert(csvData);
    }

    throw ArgumentError('Unsupported export format');
  }

  int _countRecordsEnhanced(String data) {
    try {
      if (data.startsWith('{')) {
        // JSON format
        final jsonData = jsonDecode(data) as Map<String, dynamic>;
        int count = 0;
        
        if (jsonData['workouts'] != null) {
          count += (jsonData['workouts'] as List).length;
        }
        if (jsonData['exercises'] != null) {
          count += (jsonData['exercises'] as List).length;
        }
        
        return count;
      } else {
        // CSV format
        final lines = data.split('\n').where((line) => line.trim().isNotEmpty);
        return lines.length - 1; // Subtract header row
      }
    } catch (e) {
      return 0;
    }
  }
}

/// Batch export result
class BatchExportResult {
  final double progress;
  final String currentOperation;
  final int completedCount;
  final int totalCount;
  final List<DataExportResult>? completedResults;
  final String? errorMessage;

  const BatchExportResult({
    required this.progress,
    required this.currentOperation,
    required this.completedCount,
    required this.totalCount,
    this.completedResults,
    this.errorMessage,
  });

  factory BatchExportResult.inProgress({
    required double progress,
    required String currentOperation,
    required int completedCount,
    required int totalCount,
  }) {
    return BatchExportResult(
      progress: progress,
      currentOperation: currentOperation,
      completedCount: completedCount,
      totalCount: totalCount,
    );
  }

  factory BatchExportResult.success({
    required List<DataExportResult> completedResults,
    required int completedCount,
    required int totalCount,
  }) {
    return BatchExportResult(
      progress: 1.0,
      currentOperation: 'Batch export completed',
      completedCount: completedCount,
      totalCount: totalCount,
      completedResults: completedResults,
    );
  }

  factory BatchExportResult.failure({
    required String errorMessage,
    required int completedCount,
    required int totalCount,
    List<DataExportResult>? completedResults,
  }) {
    return BatchExportResult(
      progress: 0.0,
      currentOperation: 'Batch export failed',
      completedCount: completedCount,
      totalCount: totalCount,
      completedResults: completedResults,
      errorMessage: errorMessage,
    );
  }

  bool get isSuccess => errorMessage == null;
  bool get isFailure => errorMessage != null;
}

/// Export schedule configuration
class ExportSchedule {
  final String id;
  final String name;
  final DataExportConfig config;
  final ExportFrequency frequency;
  final DateTime? lastRun;
  final DateTime? nextRun;
  final bool isEnabled;

  const ExportSchedule({
    required this.id,
    required this.name,
    required this.config,
    required this.frequency,
    this.lastRun,
    this.nextRun,
    required this.isEnabled,
  });

  factory ExportSchedule.fromJson(Map<String, dynamic> json) {
    return ExportSchedule(
      id: json['id'] as String,
      name: json['name'] as String,
      config: DataExportConfig.fromJson(json['config'] as Map<String, dynamic>),
      frequency: ExportFrequency.fromJson(json['frequency'] as Map<String, dynamic>),
      lastRun: json['lastRun'] != null 
          ? DateTime.parse(json['lastRun'] as String)
          : null,
      nextRun: json['nextRun'] != null 
          ? DateTime.parse(json['nextRun'] as String)
          : null,
      isEnabled: json['isEnabled'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'config': config.toJson(),
      'frequency': frequency.toJson(),
      'lastRun': lastRun?.toIso8601String(),
      'nextRun': nextRun?.toIso8601String(),
      'isEnabled': isEnabled,
    };
  }

  bool shouldRun(DateTime now) {
    if (!isEnabled || nextRun == null) return false;
    return now.isAfter(nextRun!);
  }
}

/// Export frequency
class ExportFrequency {
  final ExportFrequencyType type;
  final int interval; // Days for daily/weekly/monthly
  final TimeOfDay? timeOfDay;

  const ExportFrequency({
    required this.type,
    required this.interval,
    this.timeOfDay,
  });

  factory ExportFrequency.fromJson(Map<String, dynamic> json) {
    return ExportFrequency(
      type: ExportFrequencyType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ExportFrequencyType.daily,
      ),
      interval: json['interval'] as int,
      timeOfDay: json['timeOfDay'] != null
          ? TimeOfDay(
              hour: json['timeOfDay']['hour'] as int,
              minute: json['timeOfDay']['minute'] as int,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'interval': interval,
      'timeOfDay': timeOfDay != null
          ? {'hour': timeOfDay!.hour, 'minute': timeOfDay!.minute}
          : null,
    };
  }
}

/// Export frequency types
enum ExportFrequencyType {
  daily,
  weekly,
  monthly,
}

/// Import preview
class ImportPreview {
  final Map<String, int> categories;
  final int totalRecords;
  final List<Map<String, dynamic>> sampleData;
  final List<PotentialConflict> potentialConflicts;
  final Duration estimatedImportTime;

  const ImportPreview({
    required this.categories,
    required this.totalRecords,
    required this.sampleData,
    required this.potentialConflicts,
    required this.estimatedImportTime,
  });
}

/// Potential conflict
class PotentialConflict {
  final ConflictType type;
  final String category;
  final String identifier;
  final String description;
  final ConflictResolution resolution;

  const PotentialConflict({
    required this.type,
    required this.category,
    required this.identifier,
    required this.description,
    required this.resolution,
  });
}

/// Conflict types
enum ConflictType {
  duplicate,
  dataFormat,
  missingData,
  unknown,
}

/// Conflict resolution options
enum ConflictResolution {
  skip,
  overwrite,
  merge,
  manual,
}

/// Export history entry
class ExportHistoryEntry {
  final String id;
  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final int recordCount;
  final DateTime exportTime;
  final String format;
  final List<String> categories;
  final bool includePrivateData;
  final bool compressionEnabled;

  const ExportHistoryEntry({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.recordCount,
    required this.exportTime,
    required this.format,
    required this.categories,
    required this.includePrivateData,
    required this.compressionEnabled,
  });

  factory ExportHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ExportHistoryEntry(
      id: json['id'] as String,
      filePath: json['filePath'] as String,
      fileName: json['fileName'] as String,
      fileSizeBytes: json['fileSizeBytes'] as int,
      recordCount: json['recordCount'] as int,
      exportTime: DateTime.parse(json['exportTime'] as String),
      format: json['format'] as String,
      categories: (json['categories'] as List).cast<String>(),
      includePrivateData: json['includePrivateData'] as bool,
      compressionEnabled: json['compressionEnabled'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'filePath': filePath,
      'fileName': fileName,
      'fileSizeBytes': fileSizeBytes,
      'recordCount': recordCount,
      'exportTime': exportTime.toIso8601String(),
      'format': format,
      'categories': categories,
      'includePrivateData': includePrivateData,
      'compressionEnabled': compressionEnabled,
    };
  }

  String get formattedFileSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Export statistics
class ExportStatistics {
  final int totalExports;
  final int totalFiles;
  final int totalSizeBytes;
  final double averageFileSize;
  final Map<String, int> formatBreakdown;
  final Map<String, int> categoryBreakdown;
  final DateTime? lastExportTime;
  final String? mostUsedFormat;

  const ExportStatistics({
    required this.totalExports,
    required this.totalFiles,
    required this.totalSizeBytes,
    required this.averageFileSize,
    required this.formatBreakdown,
    required this.categoryBreakdown,
    this.lastExportTime,
    this.mostUsedFormat,
  });

  String get formattedTotalSize {
    if (totalSizeBytes < 1024 * 1024) return '${(totalSizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(totalSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String get formattedAverageSize {
    if (averageFileSize < 1024) return '${averageFileSize.toStringAsFixed(0)} B';
    if (averageFileSize < 1024 * 1024) return '${(averageFileSize / 1024).toStringAsFixed(1)} KB';
    return '${(averageFileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Time of day
class TimeOfDay {
  final int hour;
  final int minute;

  const TimeOfDay({
    required this.hour,
    required this.minute,
  });
}
