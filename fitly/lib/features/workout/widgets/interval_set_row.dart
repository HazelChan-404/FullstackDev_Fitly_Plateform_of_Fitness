import 'dart:async';
import 'package:flutter/material.dart';
import '../screens/workout_session_screen.dart';

/// UI component for HIIT/Circuit sets (intervals with work/rest periods)
class IntervalSetRow extends StatefulWidget {
  final int setNumber;
  final ExerciseSet set;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final Function(int?) onUpdateRounds;
  final Function(double?) onUpdateWorkDuration;
  final Function(double?) onUpdateRestDuration;

  const IntervalSetRow({
    Key? key,
    required this.setNumber,
    required this.set,
    required this.onToggle,
    required this.onRemove,
    required this.onUpdateRounds,
    required this.onUpdateWorkDuration,
    required this.onUpdateRestDuration,
  }) : super(key: key);

  @override
  State<IntervalSetRow> createState() => _IntervalSetRowState();
}

class _IntervalSetRowState extends State<IntervalSetRow> {
  Timer? _timer;
  Duration _currentDuration = Duration.zero;
  bool _isTimerRunning = false;
  bool _isWorkPhase = true; // true = work, false = rest
  int _currentRound = 1;
  late TextEditingController _roundsController;
  late TextEditingController _workDurationController;
  late TextEditingController _restDurationController;

  @override
  void initState() {
    super.initState();
    _roundsController = TextEditingController(text: (widget.set.rounds ?? 1).toString());
    _workDurationController = TextEditingController(text: (widget.set.workDuration ?? 30).toInt().toString());
    _restDurationController = TextEditingController(text: (widget.set.restDuration ?? 15).toInt().toString());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _roundsController.dispose();
    _workDurationController.dispose();
    _restDurationController.dispose();
    super.dispose();
  }

  void _toggleTimer() {
    setState(() {
      _isTimerRunning = !_isTimerRunning;
    });

    if (_isTimerRunning) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _currentDuration = Duration(seconds: _currentDuration.inSeconds + 1);

          // Check if we need to switch phases
          final workSeconds = ((widget.set.workDuration ?? 30) * 60).toInt();
          final restSeconds = ((widget.set.restDuration ?? 15) * 60).toInt();

          if (_isWorkPhase && _currentDuration.inSeconds >= workSeconds) {
            // Switch to rest phase
            _isWorkPhase = false;
            _currentDuration = Duration.zero;
          } else if (!_isWorkPhase && _currentDuration.inSeconds >= restSeconds) {
            // Switch to work phase for next round
            _currentRound++;
            _isWorkPhase = true;
            _currentDuration = Duration.zero;

            // Auto-complete if all rounds are done
            if (_currentRound > (widget.set.rounds ?? 1)) {
              _timer?.cancel();
              _isTimerRunning = false;
            }
          }
        });
      });
    } else {
      _timer?.cancel();
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isTimerRunning = false;
      _currentDuration = Duration.zero;
      _isWorkPhase = true;
      _currentRound = 1;
    });
  }

  String _formatTimer(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          // Timer display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _isWorkPhase ? Colors.orange.shade50 : Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isWorkPhase ? Colors.orange.shade200 : Colors.blue.shade200,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                // Round indicator
                Text(
                  'Round $_currentRound of ${widget.set.rounds ?? 1}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _isWorkPhase ? Colors.orange.shade700 : Colors.blue.shade700,
                      ),
                ),
                const SizedBox(height: 8),
                // Timer
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isWorkPhase ? Icons.fitness_center : Icons.bedtime,
                      color: _isWorkPhase ? Colors.orange.shade600 : Colors.blue.shade600,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatTimer(_currentDuration),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _isWorkPhase ? Colors.orange.shade700 : Colors.blue.shade700,
                            fontFeatures: [const FontFeature.tabularFigures()],
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _isWorkPhase ? 'WORK' : 'REST',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _isWorkPhase ? Colors.orange.shade700 : Colors.blue.shade700,
                      ),
                ),
                const SizedBox(height: 12),
                // Timer controls
                Center(
                  child: Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _toggleTimer,
                        icon: Icon(_isTimerRunning ? Icons.pause : Icons.play_arrow),
                        label: Text(_isTimerRunning ? 'Pause' : 'Start'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isTimerRunning ? Colors.orange : Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _resetTimer,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade600,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Configuration row
          Row(
            children: [
              // Checkbox (compact, no fixed width to avoid overflow)
              Checkbox(
                value: widget.set.isCompleted,
                onChanged: (_) => widget.onToggle(),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 4),
              // Rounds input with keyboard
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: widget.set.isCompleted
                        ? Colors.green.shade50
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: TextField(
                    controller: _roundsController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          decoration: widget.set.isCompleted ? TextDecoration.lineThrough : null,
                          color: Colors.black87,
                        ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      hintText: 'Rnds',
                      hintStyle: TextStyle(color: Colors.grey),
                      suffixText: 'rnds',
                      suffixStyle: TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                    onChanged: (value) {
                      final newValue = int.tryParse(value) ?? 1;
                      if (newValue > 0) {
                        widget.onUpdateRounds(newValue);
                      }
                    },
                    enabled: !widget.set.isCompleted,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Work duration input with keyboard
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: widget.set.isCompleted
                        ? Colors.green.shade50
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: TextField(
                    controller: _workDurationController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          decoration: widget.set.isCompleted ? TextDecoration.lineThrough : null,
                          color: Colors.black87,
                        ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      hintText: 'Work',
                      hintStyle: TextStyle(color: Colors.grey),
                      suffixText: 's',
                      suffixStyle: TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                    onChanged: (value) {
                      final newValue = double.tryParse(value) ?? 30.0;
                      if (newValue > 0) {
                        widget.onUpdateWorkDuration(newValue);
                      }
                    },
                    enabled: !widget.set.isCompleted,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Rest duration input with keyboard
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: widget.set.isCompleted
                        ? Colors.green.shade50
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: TextField(
                    controller: _restDurationController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          decoration: widget.set.isCompleted ? TextDecoration.lineThrough : null,
                          color: Colors.black87,
                        ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      hintText: 'Rest',
                      hintStyle: TextStyle(color: Colors.grey),
                      suffixText: 's',
                      suffixStyle: TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                    onChanged: (value) {
                      final newValue = double.tryParse(value) ?? 15.0;
                      if (newValue > 0) {
                        widget.onUpdateRestDuration(newValue);
                      }
                    },
                    enabled: !widget.set.isCompleted,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Remove set button
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                onPressed: widget.onRemove,
                color: Colors.grey.shade600,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
