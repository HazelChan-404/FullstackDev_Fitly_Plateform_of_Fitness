import 'dart:io';
import 'dart:async';

class VideoRecordingHelpers {
  static const String _defaultVideoDir = 'test_results/videos';
  static const String _defaultScreenshotsDir = 'test_screenshots';

  static Future<void> ensureVideoDirectoryExists(String directory) async {
    final dir = Directory(directory);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
  }

  static Future<void> ensureScreenshotDirectoryExists(String directory) async {
    final dir = Directory(directory);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
  }

  static String generateVideoFileName(String testName, {String? extension}) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = extension ?? 'mp4';
    return '${testName}_${timestamp}.$ext';
  }

  static String generateScreenshotFileName(String testName, {String? extension}) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = extension ?? 'png';
    return 'ios_${testName}_${timestamp}.$ext';
  }

  static Future<String> getVideoOutputPath(String testName, String outputDir) async {
    await ensureVideoDirectoryExists(outputDir);
    final fileName = generateVideoFileName(testName);
    return '$outputDir/$fileName';
  }

  static Future<String> getScreenshotOutputPath(String testName, String outputDir) async {
    await ensureScreenshotDirectoryExists(outputDir);
    final fileName = await generateScreenshotFileName(testName);
    return '$outputDir/$fileName';
  }

  static Future<void> cleanupOldVideos(String directory, {int keepCount = 10}) async {
    try {
      final dir = Directory(directory);
      if (!await dir.exists()) return;

      final files = await dir.list().toList();
      final videoFiles = files.where((f) => 
        f is File && (f.path.endsWith('.mp4') || f.path.endsWith('.mov'))
      ).cast<File>();

      if (videoFiles.length <= keepCount) return;

      // Sort by modification time (oldest first)
      videoFiles.sort((a, b) => 
        a.statSync().modified.compareTo(b.statSync().modified)
      );

      // Delete oldest files beyond keepCount
      final filesToDelete = videoFiles.take(videoFiles.length - keepCount);
      for (final file in filesToDelete) {
        await file.delete();
        print('Deleted old video: ${file.path}');
      }
    } catch (e) {
      print('Error cleaning up old videos: $e');
    }
  }

  static Future<void> cleanupOldScreenshots(String directory, {int keepCount = 20}) async {
    try {
      final dir = Directory(directory);
      if (!await dir.exists()) return;

      final files = await dir.list().toList();
      final screenshotFiles = files.where((f) => 
        f is File && f.path.endsWith('.png')
      ).cast<File>();

      if (screenshotFiles.length <= keepCount) return;

      // Sort by modification time (oldest first)
      screenshotFiles.sort((a, b) => 
        a.statSync().modified.compareTo(b.statSync().modified)
      );

      // Delete oldest files beyond keepCount
      final filesToDelete = screenshotFiles.take(screenshotFiles.length - keepCount);
      for (final file in filesToDelete) {
        await file.delete();
        print('Deleted old screenshot: ${file.path}');
      }
    } catch (e) {
      print('Error cleaning up old screenshots: $e');
    }
  }

  static Future<Map<String, dynamic>> getVideoFileInfo(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return {'exists': false};
      }

      final stat = await file.stat();
      final fileSize = stat.size;
      final modified = stat.modified;

      // Get video duration using ffmpeg if available
      String? duration;
      try {
        final result = await Process.run('ffprobe', [
          '-v', 'error',
          '-show_entries', 'format=duration',
          '-of', 'default=noprint_wrappers=1:nokey=1',
          filePath
        ]);
        
        if (result.exitCode == 0) {
          duration = (result.stdout as String).trim();
        }
      } catch (e) {
        // ffmpeg not available or other error
        print('Could not get video duration: $e');
      }

      return {
        'exists': true,
        'path': filePath,
        'sizeBytes': fileSize,
        'sizeMB': (fileSize / (1024 * 1024)).toStringAsFixed(2),
        'modified': modified.toIso8601String(),
        'durationSeconds': duration,
      };
    } catch (e) {
      return {'exists': false, 'error': e.toString()};
    }
  }

  static Future<List<Map<String, dynamic>>> listVideosInDirectory(String directory) async {
    try {
      final dir = Directory(directory);
      if (!await dir.exists()) return [];

      final files = await dir.list().toList();
      final videoFiles = files.where((f) => 
        f is File && (f.path.endsWith('.mp4') || f.path.endsWith('.mov'))
      ).cast<File>();

      final List<Map<String, dynamic>> videoInfo = [];
      for (final file in videoFiles) {
        final info = await getVideoFileInfo(file.path);
        videoInfo.add(info);
      }

      // Sort by modification time (newest first)
      videoInfo.sort((a, b) => 
        b['modified'].compareTo(a['modified'])
      );

      return videoInfo;
    } catch (e) {
      print('Error listing videos: $e');
      return [];
    }
  }

  static Future<void> openVideoDirectory(String directory) async {
    try {
      if (Platform.isMacOS) {
        await Process.run('open', [directory]);
      } else if (Platform.isWindows) {
        await Process.run('explorer', [directory]);
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [directory]);
      }
    } catch (e) {
      print('Could not open video directory: $e');
    }
  }

  static Future<bool> compressVideo(String inputPath, String outputPath, {int quality = 5}) async {
    try {
      // Use ffmpeg to compress video if available
      final result = await Process.run('ffmpeg', [
        '-i', inputPath,
        '-crf', quality.toString(),
        '-preset', 'medium',
        '-y', // Overwrite output file
        outputPath
      ]);

      return result.exitCode == 0;
    } catch (e) {
      print('Error compressing video: $e');
      return false;
    }
  }

  static Future<void> generateVideoReport(String directory, String outputPath) async {
    try {
      final videos = await listVideosInDirectory(directory);
      
      final buffer = StringBuffer();
      buffer.writeln('# iOS Integration Test Videos Report');
      buffer.writeln();
      buffer.writeln('Generated: ${DateTime.now().toIso8601String()}');
      buffer.writeln('Total videos: ${videos.length}');
      buffer.writeln();

      if (videos.isNotEmpty) {
        buffer.writeln('## Video Files');
        buffer.writeln();
        
        for (final video in videos) {
          buffer.writeln('### ${video['path'].split('/').last}');
          buffer.writeln('- **Size**: ${video['sizeMB']} MB');
          buffer.writeln('- **Modified**: ${video['modified']}');
          if (video['durationSeconds'] != null) {
            buffer.writeln('- **Duration**: ${video['durationSeconds']} seconds');
          }
          buffer.writeln();
        }
      } else {
        buffer.writeln('No videos found in directory.');
      }

      final reportFile = File(outputPath);
      await reportFile.writeAsString(buffer.toString());
      
      print('Video report generated: $outputPath');
    } catch (e) {
      print('Error generating video report: $e');
    }
  }
}
