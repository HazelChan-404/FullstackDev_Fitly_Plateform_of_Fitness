import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import '../models/data_export_model.dart';

/// Service for exporting and importing user data
class DataExportService {
  static const String _exportFolder = 'exports';
  static const String _importFolder = 'imports';

  /// Export user data based on configuration
  Stream<DataExportResult> exportData(DataExportConfig config) async* {
    try {
      yield const DataExportResult.inProgress(
        progress: 0.1,
        currentOperation: 'Preparing export...',
      );

      // Get application documents directory
      final appDir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${appDir.path}/$_exportFolder');
      
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }

      yield const DataExportResult.inProgress(
        progress: 0.2,
        currentOperation: 'Collecting data...',
      );

      // Collect data based on configuration
      final exportData = await _collectExportData(config);

      yield const DataExportResult.inProgress(
        progress: 0.5,
        currentOperation: 'Processing data...',
      );

      // Generate filename with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'fitness_data_$timestamp${config.format.extension}';
      final filePath = '${exportDir.path}/$filename';

      yield const DataExportResult.inProgress(
        progress: 0.7,
        currentOperation: 'Writing file...',
      );

      // Write data to file
      final file = File(filePath);
      await file.writeAsString(exportData);

      yield const DataExportResult.inProgress(
        progress: 0.9,
        currentOperation: 'Finalizing...',
      );

      final fileSize = await file.length();
      final recordCount = _countRecords(exportData);

      yield DataExportResult.success(
        filePath: filePath,
        fileSizeBytes: fileSize,
        exportTime: DateTime.now(),
        recordCount: recordCount,
      );
    } catch (e) {
      yield DataExportResult.failure(
        errorMessage: 'Export failed: ${e.toString()}',
        exportTime: DateTime.now(),
      );
    }
  }

  /// Import user data from file
  Stream<DataImportResult> importData(DataImportConfig config) async* {
    try {
      yield const DataImportResult.inProgress(
        progress: 0.1,
        currentOperation: 'Validating file...',
      );

      final file = File(config.filePath);
      if (!await file.exists()) {
        yield DataImportResult.failure(
          errorMessage: 'Import file not found',
          importTime: DateTime.now(),
        );
        return;
      }

      final fileContent = await file.readAsString();
      final extension = config.filePath.split('.').last.toLowerCase();

      yield const DataImportResult.inProgress(
        progress: 0.2,
        currentOperation: 'Parsing data...',
      );

      // Validate and parse data
      final validationResult = await _validateImportData(fileContent, extension);
      if (!validationResult.isValid) {
        yield DataImportResult.failure(
          errorMessage: 'Invalid data format',
          importTime: DateTime.now(),
          validationErrors: validationResult.errors,
        );
        return;
      }

      yield const DataImportResult.inProgress(
        progress: 0.5,
        currentOperation: 'Processing records...',
      );

      // Process records
      final processResult = await _processImportData(
        fileContent,
        extension,
        config,
      );

      yield const DataImportResult.inProgress(
        progress: 0.9,
        currentOperation: 'Finalizing import...',
      );

      yield DataImportResult.success(
        importedRecords: processResult.importedCount,
        skippedRecords: processResult.skippedCount,
        errorRecords: processResult.errorCount,
        warnings: processResult.warnings,
        importTime: DateTime.now(),
      );
    } catch (e) {
      yield DataImportResult.failure(
        errorMessage: 'Import failed: ${e.toString()}',
        importTime: DateTime.now(),
      );
    }
  }

  /// Get data usage analytics
  Future<DataUsageAnalytics> getDataUsageAnalytics() async {
    try {
      // This would typically query the database
      // For now, returning mock data
      return DataUsageAnalytics(
        totalWorkouts: 150,
        totalExercises: 1200,
        totalMeasurements: 450,
        totalDataSizeBytes: 2048576, // 2MB
        lastExport: DateTime.now().subtract(const Duration(days: 7)),
        lastImport: DateTime.now().subtract(const Duration(days: 30)),
        categoryBreakdown: [
          const DataCategoryUsage(
            category: 'Workouts',
            recordCount: 150,
            sizeBytes: 512000,
            percentageOfTotal: 25.0,
          ),
          const DataCategoryUsage(
            category: 'Exercises',
            recordCount: 1200,
            sizeBytes: 1024000,
            percentageOfTotal: 50.0,
          ),
          const DataCategoryUsage(
            category: 'Measurements',
            recordCount: 450,
            sizeBytes: 512000,
            percentageOfTotal: 25.0,
          ),
        ],
      );
    } catch (e) {
      throw Exception('Failed to get data usage analytics: $e');
    }
  }

  /// Get available export files
  Future<List<FileInfo>> getExportFiles() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${appDir.path}/$_exportFolder');
      
      if (!await exportDir.exists()) {
        return [];
      }

      final files = await exportDir.list().toList();
      return files
          .whereType<File>()
          .map((file) => FileInfo(
                path: file.path,
                name: file.path.split('/').last,
                size: file.lengthSync(),
                lastModified: file.statSync().modified,
              ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get export files: $e');
    }
  }

  /// Delete export file
  Future<void> deleteExportFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete export file: $e');
    }
  }

  // Private helper methods

  Future<String> _collectExportData(DataExportConfig config) async {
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

  int _countRecords(String data) {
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

  Future<ValidationResult> _validateImportData(String content, String extension) async {
    final errors = <String>[];
    
    try {
      if (extension == 'json') {
        final jsonData = jsonDecode(content) as Map<String, dynamic>;
        if (jsonData.isEmpty) {
          errors.add('JSON file is empty');
        }
      } else if (extension == 'csv') {
        final rows = const CsvToListConverter().convert(content);
        if (rows.isEmpty) {
          errors.add('CSV file is empty');
        }
      } else {
        errors.add('Unsupported file format: $extension');
      }
    } catch (e) {
      errors.add('File parsing error: $e');
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }

  Future<ProcessResult> _processImportData(
    String content,
    String extension,
    DataImportConfig config,
  ) async {
    // This would typically process the data and save to database
    // For now, returning mock results
    
    int importedCount = 0;
    int skippedCount = 0;
    int errorCount = 0;
    final warnings = <String>[];

    try {
      if (extension == 'json') {
        final jsonData = jsonDecode(content) as Map<String, dynamic>;
        
        // Process workouts
        if (jsonData['workouts'] != null) {
          final workouts = jsonData['workouts'] as List;
          for (final workout in workouts) {
            if (config.skipDuplicates && _isDuplicate(workout)) {
              skippedCount++;
              warnings.add('Skipped duplicate workout: ${workout['name']}');
            } else {
              importedCount++;
            }
          }
        }
        
        // Process exercises
        if (jsonData['exercises'] != null) {
          final exercises = jsonData['exercises'] as List;
          for (final exercise in exercises) {
            if (config.skipDuplicates && _isDuplicate(exercise)) {
              skippedCount++;
              warnings.add('Skipped duplicate exercise: ${exercise['name']}');
            } else {
              importedCount++;
            }
          }
        }
      } else if (extension == 'csv') {
        final rows = const CsvToListConverter().convert(content);
        // Process CSV rows (mock implementation)
        for (int i = 1; i < rows.length; i++) {
          if (config.skipDuplicates && i % 3 == 0) {
            skippedCount++;
          } else {
            importedCount++;
          }
        }
      }
    } catch (e) {
      errorCount++;
      warnings.add('Processing error: $e');
    }

    return ProcessResult(
      importedCount: importedCount,
      skippedCount: skippedCount,
      errorCount: errorCount,
      warnings: warnings,
    );
  }

  bool _isDuplicate(Map<String, dynamic> data) {
    // Mock duplicate check
    return data['id'] != null && (data['id'] as int) % 2 == 0;
  }
}

/// File information for export files
class FileInfo {
  final String path;
  final String name;
  final int size;
  final DateTime lastModified;

  const FileInfo({
    required this.path,
    required this.name,
    required this.size,
    required this.lastModified,
  });

  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Validation result for import data
class ValidationResult {
  final bool isValid;
  final List<String> errors;

  const ValidationResult({
    required this.isValid,
    required this.errors,
  });
}

/// Process result for import data
class ProcessResult {
  final int importedCount;
  final int skippedCount;
  final int errorCount;
  final List<String> warnings;

  const ProcessResult({
    required this.importedCount,
    required this.skippedCount,
    required this.errorCount,
    required this.warnings,
  });
}
