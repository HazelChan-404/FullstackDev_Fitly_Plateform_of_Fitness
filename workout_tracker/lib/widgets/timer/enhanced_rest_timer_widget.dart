import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/core/timer/rest_timer_service.dart';

/// Enhanced rest timer widget with comprehensive controls
class EnhancedRestTimerWidget extends ConsumerStatefulWidget {
  /// Exercise ID for custom rest times
  final String? exerciseId;

  /// Exercise category
  final String? exerciseCategory;

  /// Exercise type
  final String? exerciseType;

  /// Custom duration override
  final Duration? customDuration;

  /// Whether to show advanced controls
  final bool showAdvancedControls;

  /// Callback when timer completes
  final VoidCallback? onComplete;

  /// Callback when timer is skipped
  final VoidCallback? onSkip;

  /// Callback when timer duration is changed
  final Function(Duration)? onDurationChanged;

  const EnhancedRestTimerWidget({
    super.key,
    this.exerciseId,
    this.exerciseCategory,
    this.exerciseType,
    this.customDuration,
    this.showAdvancedControls = false,
    this.onComplete,
    this.onSkip,
    this.onDurationChanged,
  });

  @override
  ConsumerState<EnhancedRestTimerWidget> createState() => _EnhancedRestTimerWidgetState();
}

class _EnhancedRestTimerWidgetState extends ConsumerState<EnhancedRestTimerWidget>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late Animation<double> _progressAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  Timer? _hideTimer;
  bool _controlsVisible = true;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAutoHideTimer();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _initializeAnimations() {
    _progressController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 1.0,
      end: 0.3,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  void _startAutoHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && ref.read(restTimerStateProvider) == RestTimerState.running) {
        setState(() {
          _controlsVisible = false;
        });
      }
    });
  }

  void _showControls() {
    setState(() {
      _controlsVisible = true;
    });
    _startAutoHideTimer();
  }

  void _startTimer(Duration duration) {
    final service = ref.read(restTimerServiceProvider);

    // Save as last used duration
    final currentConfig = service.config;
    final updatedConfig = currentConfig.copyWith(lastDuration: duration.inSeconds);
    service.updateConfig(updatedConfig);

    service.startRestTimer(
      duration: duration,
      exerciseId: widget.exerciseId,
      onComplete: () {
        widget.onComplete?.call();
        _pulseController.repeat(reverse: true);
        Timer(const Duration(seconds: 2), () {
          _pulseController.stop();
          _pulseController.reset();
        });
      },
    );

    _progressController.duration = duration;
    _progressController.forward(from: 0);
  }

  void _pauseTimer() {
    ref.read(restTimerServiceProvider).pauseTimer();
    _progressController.stop();
  }

  void _resumeTimer() {
    ref.read(restTimerServiceProvider).resumeTimer();
    _progressController.forward();
  }

  void _skipTimer() {
    ref.read(restTimerServiceProvider).skipTimer();
    widget.onSkip?.call();
    _progressController.stop();
  }

  void _adjustDuration(int seconds) {
    final service = ref.read(restTimerServiceProvider);
    final newDuration = Duration(seconds: (service.remaining.inSeconds + seconds).clamp(10, 600));

    _progressController.duration = newDuration;
    _progressController.value = 1.0 - (newDuration.inSeconds / service.total.inSeconds);

    widget.onDurationChanged?.call(newDuration);
  }

  Duration _getRecommendedDuration() {
    final service = ref.read(restTimerServiceProvider);
    if (widget.customDuration != null) {
      return widget.customDuration!;
    }

    return service.getRecommendedRestTime(
      exerciseId: widget.exerciseId ?? '',
      exerciseCategory: widget.exerciseCategory ?? 'strength',
      exerciseType: widget.exerciseType ?? 'strength',
    );
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(restTimerStateProvider);
    final timerProgress = ref.watch(restTimerProgressProvider);
    final service = ref.read(restTimerServiceProvider);
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: _showControls,
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.orange.withValues(alpha: 0.1),
              Colors.deepOrange.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.orange.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withValues(alpha: 0.2),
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
                  'Rest Period',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                if (widget.showAdvancedControls)
                  _buildQuickActions(),
              ],
            ),

            const SizedBox(height: 20),

            // Timer Display
            Stack(
              alignment: Alignment.center,
              children: [
                // Progress Ring
                SizedBox(
                  width: 150,
                  height: 150,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_progressAnimation, _pulseAnimation]),
                    builder: (context, child) {
                      final pulseScale = timerState == RestTimerState.completed
                          ? _pulseAnimation.value
                          : 1.0;

                      return Transform.scale(
                        scale: pulseScale,
                        child: CustomPaint(
                          painter: _EnhancedTimerRingPainter(
                            progress: timerState == RestTimerState.idle
                                ? 0
                                : timerProgress,
                            color: _getTimerColor(timerState),
                            backgroundColor: Colors.orange.withValues(alpha: 0.1),
                            strokeWidth: 12,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Timer Content
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Time Display
                    timerState == RestTimerState.idle
                        ? _buildDurationSelector()
                        : AnimatedBuilder(
                            animation: _fadeAnimation,
                            builder: (context, child) {
                              return Opacity(
                                opacity: timerState == RestTimerState.completed
                                    ? _fadeAnimation.value
                                    : 1.0,
                                child: Text(
                                  _formatDuration(service.remaining),
                                  style: theme.textTheme.headlineLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _getTimerColor(timerState),
                                    fontSize: 36,
                                  ),
                                ),
                              );
                            },
                          ),

                    const SizedBox(height: 8),

                    // Status Text
                    Text(
                      _getTimerStatusText(timerState),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Controls
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _controlsVisible
                  ? _buildControls(timerState, service)
                  : const SizedBox.shrink(),
            ),

            // Quick Duration Buttons (when idle)
            if (timerState == RestTimerState.idle) ...[
              const SizedBox(height: 16),
              _buildQuickDurationButtons(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDurationSelector() {
    final recommendedDuration = _getRecommendedDuration();
    final service = ref.read(restTimerServiceProvider);
    final lastDuration = Duration(seconds: service.config.lastDuration);

    return Column(
      children: [
        Text(
          'Select Duration',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildDurationChip(lastDuration, 'Last'),
            const SizedBox(width: 8),
            _buildDurationChip(recommendedDuration, 'Suggested'),
          ],
        ),
      ],
    );
  }

  Widget _buildDurationChip(Duration duration, String label) {
    final isSelected = false;

    return GestureDetector(
      onTap: () => _startTimer(duration),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange : Colors.grey.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.grey.withValues(alpha: 0.5),
          ),
        ),
        child: Column(
          children: [
            Text(
              _formatDuration(duration),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.orange,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.white70 : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(RestTimerState state, RestTimerService service) {
    switch (state) {
      case RestTimerState.idle:
        return const SizedBox.shrink();

      case RestTimerState.running:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              onPressed: _pauseTimer,
              icon: const Icon(Icons.pause),
              tooltip: 'Pause',
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: _skipTimer,
              icon: const Icon(Icons.skip_next),
              label: const Text('Skip'),
            ),
            const SizedBox(width: 12),
            if (widget.showAdvancedControls) ...[
              IconButton.filledTonal(
                onPressed: () => _adjustDuration(-10),
                icon: const Icon(Icons.remove),
                tooltip: 'Remove 10s',
              ),
              IconButton.filledTonal(
                onPressed: () => _adjustDuration(10),
                icon: const Icon(Icons.add),
                tooltip: 'Add 10s',
              ),
            ],
          ],
        );

      case RestTimerState.paused:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filled(
              onPressed: _resumeTimer,
              icon: const Icon(Icons.play_arrow),
              tooltip: 'Resume',
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: _skipTimer,
              icon: const Icon(Icons.skip_next),
              label: const Text('Skip'),
            ),
          ],
        );

      case RestTimerState.completed:
      case RestTimerState.skipped:
        return const SizedBox.shrink();
    }
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () {
            // Show timer settings
          },
          icon: const Icon(Icons.settings, size: 20),
          tooltip: 'Timer Settings',
        ),
        IconButton(
          onPressed: () {
            // Show timer history
          },
          icon: const Icon(Icons.history, size: 20),
          tooltip: 'Timer History',
        ),
      ],
    );
  }

  Widget _buildQuickDurationButtons() {
    final durations = [30, 45, 60, 90, 120, 180];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: durations.map((seconds) {
        final duration = Duration(seconds: seconds);
        return SizedBox(
          width: 70,
          child: OutlinedButton(
            onPressed: () => _startTimer(duration),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
            child: Text(
              '${seconds}s',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getTimerColor(RestTimerState state) {
    switch (state) {
      case RestTimerState.running:
        return Colors.orange;
      case RestTimerState.paused:
        return Colors.amber;
      case RestTimerState.completed:
        return Colors.green;
      case RestTimerState.skipped:
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  String _getTimerStatusText(RestTimerState state) {
    switch (state) {
      case RestTimerState.running:
        return 'Rest Time';
      case RestTimerState.paused:
        return 'Paused';
      case RestTimerState.completed:
        return 'Rest Complete!';
      case RestTimerState.skipped:
        return 'Rest Skipped';
      default:
        return 'Ready to rest';
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);

    if (minutes > 0) {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${seconds.toString().padLeft(2, '0')}s';
    }
  }
}

/// Enhanced custom painter for timer ring
class _EnhancedTimerRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;

  const _EnhancedTimerRingPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
    this.strokeWidth = 12,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - strokeWidth;

    // Background ring
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress ring
    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = progress * 2 * 3.14159265359;

    // Create gradient effect
    if (progress > 0) {
      final gradient = SweepGradient(
        startAngle: -3.14159265359 / 2,
        endAngle: -3.14159265359 / 2 + sweepAngle,
        colors: [
          color.withValues(alpha: 0.8),
          color,
        ],
      );

      progressPaint.shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      );
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159265359 / 2,
      sweepAngle,
      false,
      progressPaint,
    );

    // Draw progress indicator dot
    if (progress > 0 && progress < 1) {
      final dotAngle = -pi / 2 + sweepAngle;
      final dotX = center.dx + radius * cos(dotAngle);
      final dotY = center.dy + radius * sin(dotAngle);

      final dotPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = strokeWidth / 2
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(dotX, dotY), strokeWidth / 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_EnhancedTimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
           oldDelegate.color != color ||
           oldDelegate.backgroundColor != backgroundColor;
  }
}