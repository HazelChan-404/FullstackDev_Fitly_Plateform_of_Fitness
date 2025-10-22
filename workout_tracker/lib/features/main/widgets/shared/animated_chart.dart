import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Animated chart widget with interactive features
class AnimatedChart extends StatefulWidget {
  final List<double> data;
  final List<String> labels;
  final Color primaryColor;
  final Color secondaryColor;
  final double height;
  final bool showGrid;
  final bool showLabels;
  final Duration animationDuration;
  final Curve animationCurve;
  final VoidCallback? onTap;
  final Function(int index)? onBarTap;

  const AnimatedChart({
    super.key,
    required this.data,
    required this.labels,
    this.primaryColor = Colors.blue,
    this.secondaryColor = Colors.lightBlue,
    this.height = 200,
    this.showGrid = true,
    this.showLabels = true,
    this.animationDuration = const Duration(milliseconds: 800),
    this.animationCurve = Curves.easeOutCubic,
    this.onTap,
    this.onBarTap,
  });

  @override
  State<AnimatedChart> createState() => _AnimatedChartState();
}

class _AnimatedChartState extends State<AnimatedChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  int? _selectedBarIndex;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: widget.animationCurve,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleBarTap(int index) {
    HapticFeedback.lightImpact();
    setState(() {
      _selectedBarIndex = index;
    });
    widget.onBarTap?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return Container(
        height: widget.height,
        alignment: Alignment.center,
        child: Text(
          'No data available',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
      );
    }

    final maxValue = widget.data.reduce((a, b) => a > b ? a : b);
    final barWidth = (widget.height - 40) / widget.data.length;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return CustomPaint(
              painter: ChartPainter(
                data: widget.data,
                labels: widget.labels,
                maxValue: maxValue,
                primaryColor: widget.primaryColor,
                secondaryColor: widget.secondaryColor,
                animation: _animation.value,
                showGrid: widget.showGrid,
                showLabels: widget.showLabels,
                selectedBarIndex: _selectedBarIndex,
              ),
              child: Container(),
            );
          },
        ),
      ),
    );
  }
}

/// Custom painter for the animated chart
class ChartPainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;
  final double maxValue;
  final Color primaryColor;
  final Color secondaryColor;
  final double animation;
  final bool showGrid;
  final bool showLabels;
  final int? selectedBarIndex;

  ChartPainter({
    required this.data,
    required this.labels,
    required this.maxValue,
    required this.primaryColor,
    required this.secondaryColor,
    required this.animation,
    required this.showGrid,
    required this.showLabels,
    this.selectedBarIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 20.0;
    final chartWidth = size.width - (padding * 2);
    final chartHeight = size.height - (padding * 2);
    final barWidth = chartWidth / data.length * 0.6;
    final barSpacing = chartWidth / data.length * 0.4;

    // Draw grid
    if (showGrid) {
      _drawGrid(canvas, size, padding);
    }

    // Draw bars
    for (int i = 0; i < data.length; i++) {
      final barHeight = (data[i] / maxValue) * chartHeight * animation;
      final barX = padding + (i * (barWidth + barSpacing)) + (barSpacing / 2);
      final barY = size.height - padding - barHeight;

      // Create gradient for bar
      final gradient = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          primaryColor,
          secondaryColor,
        ],
      );

      final paint = Paint()
        ..shader = gradient.createShader(
          Rect.fromLTWH(barX, barY, barWidth, barHeight),
        );

      // Add rounded corners
      final radius = Radius.circular(4);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(barX, barY, barWidth, barHeight),
        radius,
      );

      // Highlight selected bar
      if (selectedBarIndex == i) {
        canvas.drawRRect(
          rect.inflate(4),
          Paint()
            ..color = primaryColor.withOpacity(0.2)
            ..style = PaintingStyle.fill,
        );
      }

      canvas.drawRRect(rect, paint);

      // Draw labels
      if (showLabels && i < labels.length) {
        _drawLabel(canvas, labels[i], barX + barWidth / 2, size.height - 5);
      }

      // Draw value on top of bar
      if (animation == 1.0) {
        _drawValue(canvas, data[i].toString(), barX + barWidth / 2, barY - 5);
      }
    }
  }

  void _drawGrid(Canvas canvas, Size size, double padding) {
    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 1;

    // Horizontal grid lines
    for (int i = 0; i <= 5; i++) {
      final y = padding + (i * (size.height - padding * 2) / 5);
      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        gridPaint,
      );
    }
  }

  void _drawLabel(Canvas canvas, String label, double x, double y) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 12,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(x - textPainter.width / 2, y),
    );
  }

  void _drawValue(Canvas canvas, String value, double x, double y) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: Colors.grey[700],
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(x - textPainter.width / 2, y),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is! ChartPainter ||
        oldDelegate.animation != animation ||
        oldDelegate.selectedBarIndex != selectedBarIndex;
  }
}

/// Animated progress ring chart
class ProgressRingChart extends StatefulWidget {
  final double progress;
  final Color primaryColor;
  final Color secondaryColor;
  final double size;
  final double strokeWidth;
  final String? label;
  final Duration animationDuration;

  const ProgressRingChart({
    super.key,
    required this.progress,
    this.primaryColor = Colors.blue,
    this.secondaryColor = Colors.grey,
    this.size = 120,
    this.strokeWidth = 8,
    this.label,
    this.animationDuration = const Duration(milliseconds: 1000),
  });

  @override
  State<ProgressRingChart> createState() => _ProgressRingChartState();
}

class _ProgressRingChartState extends State<ProgressRingChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: 0.0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return CustomPaint(
            painter: ProgressRingPainter(
              progress: _animation.value,
              primaryColor: widget.primaryColor,
              secondaryColor: widget.secondaryColor,
              strokeWidth: widget.strokeWidth,
            ),
            child: Center(
              child: widget.label != null
                  ? Text(
                      widget.label!,
                      style: TextStyle(
                        fontSize: widget.size * 0.2,
                        fontWeight: FontWeight.bold,
                        color: widget.primaryColor,
                      ),
                    )
                  : Text(
                      '${(_animation.value * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: widget.size * 0.2,
                        fontWeight: FontWeight.bold,
                        color: widget.primaryColor,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}

/// Custom painter for progress ring
class ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color secondaryColor;
  final double strokeWidth;

  ProgressRingPainter({
    required this.progress,
    required this.primaryColor,
    required this.secondaryColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background ring
    final backgroundPaint = Paint()
      ..color = secondaryColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress ring
    final progressPaint = Paint()
      ..color = primaryColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * 3.14159265359 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159265359 / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is! ProgressRingPainter ||
        oldDelegate.progress != progress;
  }
}
