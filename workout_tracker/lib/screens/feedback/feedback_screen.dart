import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/feedback_providers.dart';
import 'package:workout_tracker/services/screenshot_service.dart';
import 'package:workout_tracker/widgets/common/error_widget.dart';
import 'package:workout_tracker/widgets/common/primary_button.dart';
import 'package:workout_tracker/widgets/navigation/app_bar.dart';

/// Feedback submission screen
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _screenshotKey = GlobalKey();
  final _titleController = TextEditingController();
  final _feedbackController = TextEditingController();
  final _emailController = TextEditingController();

  String _selectedType = 'general';
  int _rating = 0;
  bool _includeDeviceInfo = true;
  bool _includeLogs = false;
  File? _screenshotFile;
  bool _isCapturingScreenshot = false;

  @override
  void dispose() {
    _titleController.dispose();
    _feedbackController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final submissionState = ref.watch(feedbackSubmissionNotifierProvider);

    return ScreenshotWidget(
      captureKey: _screenshotKey,
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Send Feedback',
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Introduction
              _buildIntroduction(context),

              const SizedBox(height: 24),

              // Feedback Type
              _buildFeedbackType(context),

              const SizedBox(height: 24),

              // Title
              _buildTitleField(context),

              const SizedBox(height: 24),

              // Rating
              _buildRatingSection(context),

              const SizedBox(height: 24),

              // Feedback Content
              _buildFeedbackField(context),

              const SizedBox(height: 24),

              // Screenshot Section
              _buildScreenshotSection(context),

              const SizedBox(height: 24),

              // Email (optional)
              _buildEmailField(context),

              const SizedBox(height: 24),

              // Additional Options
              _buildAdditionalOptions(context),

              const SizedBox(height: 32),

              // Submit Button
              _buildSubmitButton(context, submissionState),
            ],
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroduction(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.feedback,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'We Value Your Feedback',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Help us improve Workout Tracker by sharing your thoughts, reporting issues, or suggesting new features.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackType(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Feedback Type',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedType,
              onChanged: (value) {
                setState(() {
                  _selectedType = value!;
                });
              },
              items: const [
                DropdownMenuItem(value: 'general', child: Text('General Feedback')),
                DropdownMenuItem(value: 'bug', child: Text('Bug Report')),
                DropdownMenuItem(value: 'feature', child: Text('Feature Request')),
                DropdownMenuItem(value: 'improvement', child: Text('Improvement')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitleField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Title',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _titleController,
          decoration: const InputDecoration(
            hintText: 'Brief summary of your feedback',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a title';
            }
            if (value.length < 3) {
              return 'Title must be at least 3 characters';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildRatingSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overall Rating',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'How would you rate your experience with the app?',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            return IconButton(
              onPressed: () {
                setState(() {
                  _rating = index + 1;
                });
              },
              icon: Icon(
                index < _rating ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 32,
              ),
            );
          }),
        ),
        if (_rating > 0) ...[
          const SizedBox(height: 8),
          Center(
            child: Text(
              _getRatingText(_rating),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.amber.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFeedbackField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Feedback Details',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _feedbackController,
          decoration: const InputDecoration(
            hintText: 'Please provide detailed feedback...',
            border: OutlineInputBorder(),
          ),
          maxLines: 6,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your feedback';
            }
            if (value.length < 10) {
              return 'Feedback must be at least 10 characters';
            }
            return null;
          },
        ),
        const SizedBox(height: 4),
        Text(
          '${_feedbackController.text.length}/500 characters',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email (Optional)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Provide your email if you\'d like us to follow up with you',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            hintText: 'your.email@example.com',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value != null && value.isNotEmpty) {
              // Simple email validation
              if (!value.contains('@') || !value.contains('.')) {
                return 'Please enter a valid email address';
              }
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildScreenshotSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Screenshot (Optional)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Include a screenshot to help us understand the issue better',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 12),
        if (_screenshotFile != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.green),
              borderRadius: BorderRadius.circular(8),
              color: Colors.green.withValues(alpha: 0.1),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.screenshot,
                  color: Colors.green,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Screenshot attached',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _screenshotFile = null;
                    });
                  },
                  icon: const Icon(Icons.close, color: Colors.red),
                  tooltip: 'Remove screenshot',
                ),
              ],
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
              ),
              borderRadius: BorderRadius.circular(8),
              color: Theme.of(context).colorScheme.surface,
            ),
            child: Column(
              children: [
                Icon(
                  Icons.screenshot_outlined,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 8),
                Text(
                  'No screenshot attached',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _isCapturingScreenshot ? null : _captureScreenshot,
                  icon: _isCapturingScreenshot
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.camera_alt),
                  label: Text(_isCapturingScreenshot
                      ? 'Capturing...'
                      : 'Capture Screenshot'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _captureScreenshot() async {
    setState(() {
      _isCapturingScreenshot = true;
    });

    try {
      // Find the ScreenshotWidget and capture it
      final screenshotService = ScreenshotCaptureService();
      final screenshotFile = await screenshotService.captureFromWidget(_screenshotKey);

      if (screenshotFile != null) {
        setState(() {
          _screenshotFile = screenshotFile;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Screenshot captured successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to capture screenshot'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isCapturingScreenshot = false;
      });
    }
  }

  Widget _buildAdditionalOptions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional Information',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('Include Device Information'),
          subtitle: const Text('Helps us identify platform-specific issues'),
          value: _includeDeviceInfo,
          onChanged: (value) {
            setState(() {
              _includeDeviceInfo = value;
            });
          },
        ),
        SwitchListTile(
          title: const Text('Include App Logs'),
          subtitle: const Text('Helps us debug technical issues'),
          value: _includeLogs,
          onChanged: (value) {
            setState(() {
              _includeLogs = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context, FeedbackSubmissionState submissionState) {
    return submissionState.maybeWhen(
      orElse: () => PrimaryButton(
        text: 'Submit Feedback',
        icon: const Icon(Icons.send),
        onPressed: _submitFeedback,
        isFullWidth: true,
      ),
      loading: () => const PrimaryButton(
        text: 'Submitting...',
        icon: CircularProgressIndicator(),
        onPressed: null,
        isFullWidth: true,
      ),
      success: (String feedbackId, String message) => PrimaryButton(
        text: 'Feedback Submitted',
        icon: const Icon(Icons.check),
        onPressed: null,
        isFullWidth: true,
      ),
      error: (String message, String? error) => Column(
        children: [
          ErrorDisplayWidget(
            message: 'Failed to submit feedback',
            details: error ?? 'Unknown error',
            onRetry: () => ref.refresh(feedbackSubmissionNotifierProvider),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            text: 'Submit Feedback',
            icon: const Icon(Icons.send),
            onPressed: _submitFeedback,
            isFullWidth: true,
          ),
        ],
      ),
    )!;
  }

  void _submitFeedback() {
    if (_formKey.currentState!.validate()) {
      if (_rating == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please provide a rating'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      ref.read(feedbackSubmissionNotifierProvider.notifier).submitFeedback(
        type: _selectedType,
        title: _titleController.text,
        content: _feedbackController.text,
        rating: _rating,
        email: _emailController.text.isNotEmpty ? _emailController.text : null,
        screenshot: _screenshotFile,
        includeDeviceInfo: _includeDeviceInfo,
        includeLogs: _includeLogs,
      );

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you for your feedback!'),
          duration: Duration(seconds: 3),
        ),
      );

      // Navigate back
      Navigator.pop(context);
    }
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent';
      default:
        return '';
    }
  }
}
