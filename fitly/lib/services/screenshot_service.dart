import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';

/// Screenshot capture service for feedback functionality
class ScreenshotCaptureService {
  static final ScreenshotCaptureService _instance = ScreenshotCaptureService._internal();
  factory ScreenshotCaptureService() => _instance;
  ScreenshotCaptureService._internal();

  /// Capture screenshot from widget
  Future<File?> captureFromWidget(
    GlobalKey widgetKey, {
    String? fileName,
    double? pixelRatio,
    BuildContext? context,
  }) async {
    try {
      // Check if widget is attached and available
      final context = widgetKey.currentContext;
      if (context == null || !context.mounted) {
        debugPrint('Widget is not attached or mounted');
        return null;
      }

      // Find the RenderRepaintBoundary
      final RenderRepaintBoundary? boundary =
          context.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        debugPrint('Could not find repaint boundary');
        return null;
      }

      // Capture the widget as an image
      final image = await boundary.toImage(pixelRatio: pixelRatio ?? 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        debugPrint('Failed to convert image to byte data');
        return null;
      }

      // Get temporary directory
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final name = fileName ?? 'screenshot_$timestamp.png';
      final file = File('${directory.path}/$name');

      // Write the image to file
      await file.writeAsBytes(byteData.buffer.asUint8List());

      debugPrint('Screenshot saved to: ${file.path}');
      return file;
    } catch (e) {
      debugPrint('Error capturing screenshot: $e');
      return null;
    }
  }

  /// Capture screenshot from entire screen
  Future<File?> captureScreen({
    String? fileName,
    double? pixelRatio,
  }) async {
    try {
      // Screen capture requires platform-specific implementation
      // For now, this is a placeholder that returns null
      // In a real implementation, this would use platform channels
      // to capture the entire device screen
      debugPrint('Screen capture requires platform-specific implementation');
      return null;
    } catch (e) {
      debugPrint('Error capturing screen: $e');
      return null;
    }
  }

  /// Compress image to reduce file size
  Future<File?> compressImage(
    File imageFile, {
    int maxWidth = 1024,
    int maxHeight = 1024,
    int quality = 85,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();

      // Decode image to get dimensions
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final originalImage = frame.image;

      int newWidth = originalImage.width;
      int newHeight = originalImage.height;

      // Calculate new dimensions if larger than max
      if (originalImage.width > maxWidth || originalImage.height > maxHeight) {
        final aspectRatio = originalImage.width / originalImage.height;

        if (originalImage.width > originalImage.height) {
          newWidth = maxWidth;
          newHeight = (maxWidth / aspectRatio).round();
        } else {
          newHeight = maxHeight;
          newWidth = (maxHeight * aspectRatio).round();
        }
      }

      // Create resized image
      final resizedImage = await _resizeImage(originalImage, newWidth, newHeight);
      final resizedBytes =
          await resizedImage.toByteData(format: ui.ImageByteFormat.png);

      if (resizedBytes == null) {
        return imageFile;
      }

      // Save compressed image
      final compressedFile = File('${imageFile.path}_compressed.png');
      await compressedFile.writeAsBytes(resizedBytes.buffer.asUint8List());

      return compressedFile;
    } catch (e) {
      debugPrint('Error compressing image: $e');
      return imageFile;
    }
  }

  /// Resize image utility
  Future<ui.Image> _resizeImage(ui.Image originalImage, int width, int height) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Draw resized image
    canvas.drawImageRect(
      originalImage,
      Rect.fromLTWH(0, 0, originalImage.width.toDouble(), originalImage.height.toDouble()),
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint(),
    );

    final picture = recorder.endRecording();
    return await picture.toImage(width, height);
  }

  /// Clean up temporary screenshot files
  Future<void> cleanupTempFiles() async {
    try {
      final directory = await getTemporaryDirectory();
      final tempDir = Directory(directory.path);

      await for (final entity in tempDir.list()) {
        if (entity is File && entity.path.contains('screenshot_')) {
          final stat = await entity.stat();
          final age = DateTime.now().difference(stat.modified);

          // Delete files older than 24 hours
          if (age.inHours > 24) {
            await entity.delete();
            debugPrint('Deleted old screenshot: ${entity.path}');
          }
        }
      }
    } catch (e) {
      debugPrint('Error cleaning up temp files: $e');
    }
  }

  /// Get screenshot file info
  Future<ScreenshotInfo?> getScreenshotInfo(File screenshotFile) async {
    try {
      final stat = await screenshotFile.stat();
      final bytes = await screenshotFile.readAsBytes();

      return ScreenshotInfo(
        path: screenshotFile.path,
        size: bytes.length,
        modified: stat.modified,
        format: screenshotFile.path.split('.').last.toLowerCase(),
      );
    } catch (e) {
      debugPrint('Error getting screenshot info: $e');
      return null;
    }
  }
}

/// Screenshot information
class ScreenshotInfo {
  final String path;
  final int size;
  final DateTime modified;
  final String format;

  ScreenshotInfo({
    required this.path,
    required this.size,
    required this.modified,
    required this.format,
  });

  String get formattedSize {
    if (size < 1024) return '${size}B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)}KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  String get formattedAge {
    final age = DateTime.now().difference(modified);
    if (age.inMinutes < 1) return 'Just now';
    if (age.inHours < 1) return '${age.inMinutes}m ago';
    if (age.inDays < 1) return '${age.inHours}h ago';
    return '${age.inDays}d ago';
  }
}

/// Widget wrapper for screenshot capture
class ScreenshotWidget extends StatefulWidget {
  final Widget child;
  final GlobalKey? captureKey;
  final void Function(File? screenshot)? onCapture;
  final bool enableCapture;

  const ScreenshotWidget({
    super.key,
    required this.child,
    this.captureKey,
    this.onCapture,
    this.enableCapture = true,
  });

  @override
  State<ScreenshotWidget> createState() => _ScreenshotWidgetState();
}

class _ScreenshotWidgetState extends State<ScreenshotWidget> {
  late GlobalKey _internalKey;
  GlobalKey get captureKey => widget.captureKey ?? _internalKey;

  @override
  void initState() {
    super.initState();
    _internalKey = GlobalKey();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: captureKey,
      child: widget.child,
    );
  }

  /// Capture screenshot of this widget
  Future<File?> captureScreenshot({
    String? fileName,
    double? pixelRatio,
  }) async {
    if (!widget.enableCapture) return null;

    final screenshot = await ScreenshotCaptureService().captureFromWidget(
      captureKey,
      fileName: fileName,
      pixelRatio: pixelRatio,
      context: context,
    );

    widget.onCapture?.call(screenshot);
    return screenshot;
  }
}
