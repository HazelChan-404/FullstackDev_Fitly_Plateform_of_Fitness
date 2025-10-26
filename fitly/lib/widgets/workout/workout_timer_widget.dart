import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Workout timer widget for tracking workout duration and rest periods
class WorkoutTimerWidget extends ConsumerStatefulWidget {
  /// Timer duration
  final Duration duration;

  /// Whether the timer is currently active
  final bool isActive;

  /// Whether this is a rest timer (vs workout duration timer)
  final bool isRestTimer;

  /// Optional label to display above the timer
  final String? label;

  /// Callback when timer completes
  final VoidCallback? onComplete;

  /// Callback when timer is paused
  final VoidCallback? onPause;

  /// Callback when timer is resumed
  final VoidCallback? onResume;

  const WorkoutTimerWidget({
    super.key,
    required this.duration,
    this.isActive = false,
    this.isRestTimer = false,
    this.label,
    this.onComplete,
    this.onPause,
    this.onResume,
  });

  @override
  ConsumerState<WorkoutTimerWidget> createState() => _WorkoutTimerWidgetState();
}

class _WorkoutTimerWidgetState extends ConsumerState<WorkoutTimerWidget>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;
  Timer? _timer;
  Duration _remainingTime = Duration.zero;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _remainingTime = widget.duration;
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 1,
      end: 0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.linear,
      ),
    );

    if (widget.isActive && !_isPaused) {
      _startTimer();
    }
  }

  @override
  void didUpdateWidget(WorkoutTimerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.duration != oldWidget.duration) {
      _remainingTime = widget.duration;
      _controller.duration = widget.duration;
      _controller.reset();

      if (widget.isActive && !_isPaused) {
        _startTimer();
      }
    }

    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive && !_isPaused) {
        _startTimer();
      } else {
        _pauseTimer();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _controller.forward();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 0) {
        setState(() {
          _remainingTime = Duration(seconds: _remainingTime.inSeconds - 1);
        });
      } else {
        _timer?.cancel();
        widget.onComplete?.call();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    _controller.stop();
    setState(() {
      _isPaused = true;
    });
    widget.onPause?.call();
  }

  void _resumeTimer() {
    if (_isPaused && widget.isActive) {
      setState(() {
        _isPaused = false;
      });
      _startTimer();
      widget.onResume?.call();
    }
  }

  void _skipRest() {
    if (widget.isRestTimer) {
      _timer?.cancel();
      widget.onComplete?.call();
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isRestTimer
            ? Colors.orange.withValues(alpha: 0.1)
            : colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isRestTimer
              ? Colors.orange.withValues(alpha: 0.3)
              : colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: widget.isRestTimer
                    ? Colors.orange
                    : colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Timer Display
          Stack(
            alignment: Alignment.center,
            children: [
              // Progress Ring
              SizedBox(
                width: 120,
                height: 120,
                child: AnimatedBuilder(
                  animation: _progressAnimation,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _TimerRingPainter(
                        progress: widget.isRestTimer
                            ? 1 - (_remainingTime.inSeconds /
                                widget.duration.inSeconds.clamp(1, double.infinity))
                            : _controller.value,
                        color: widget.isRestTimer ? Colors.orange : colorScheme.primary,
                        backgroundColor:
                            (widget.isRestTimer ? Colors.orange : colorScheme.primary)
                                .withValues(alpha: 0.1),
                      ),
                    );
                  },
                ),
              ),

              // Time Text
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatDuration(_remainingTime),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: widget.isRestTimer
                          ? Colors.orange
                          : colorScheme.primary,
                    ),
                  ),
                  if (_isPaused) ...[
                    const SizedBox(height: 4),
                    Text(
                      'PAUSED',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Control Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!widget.isRestTimer) ...[
                // Pause/Resume Button for workout timer
                if (_isPaused)
                  IconButton.filled(
                    onPressed: _resumeTimer,
                    icon: const Icon(Icons.play_arrow),
                    tooltip: 'Resume',
                  )
                else
                  IconButton.filledTonal(
                    onPressed: _pauseTimer,
                    icon: const Icon(Icons.pause),
                    tooltip: 'Pause',
                  ),
              ] else ...[
                // Rest Timer Controls
                OutlinedButton(
                  onPressed: _skipRest,
                  child: const Text('Skip Rest'),
                ),
                const SizedBox(width: 8),
                if (_isPaused)
                  IconButton.filled(
                    onPressed: _resumeTimer,
                    icon: const Icon(Icons.play_arrow),
                    tooltip: 'Resume',
                  )
                else
                  IconButton.filledTonal(
                    onPressed: _pauseTimer,
                    icon: const Icon(Icons.pause),
                    tooltip: 'Pause',
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Custom painter for timer ring
class _TimerRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  const _TimerRingPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const strokeWidth = 8.0;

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
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159265359 / 2, // Start from top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}