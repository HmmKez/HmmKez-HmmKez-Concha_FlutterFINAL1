import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../services/workout_service.dart';

class TimerScreen extends StatefulWidget {
  final Workout workout;

  const TimerScreen({super.key, required this.workout});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  TimerState _currentState = TimerState.work;
  int _currentRound = 1;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  bool _isCompleted = false;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _getInitialSeconds();
    _initializeController();
  }

  void _initializeController() {
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: _remainingSeconds),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && _isRunning && !_isPaused) {
        // Timer finished, move to next phase
        _nextPhase();
      }
    });

    _controller.addListener(() {
      setState(() {
        _remainingSeconds =
            (_controller.duration!.inSeconds * (1 - _controller.value)).ceil();
      });
    });
  }

  int _getInitialSeconds() {
    // For reps workouts, we only use timer for rest periods
    if (widget.workout.type == WorkoutType.reps &&
        _currentState == TimerState.work) {
      return 0; // No timer for reps work period
    }
    return _currentState == TimerState.work
        ? _getWorkSeconds()
        : _getRestSeconds();
  }

  int _getWorkSeconds() {
    return widget.workout.type == WorkoutType.timed
        ? widget.workout.workValue
        : 0;
  }

  int _getRestSeconds() {
    return widget.workout.restSeconds;
  }

  void _startTimer() {
    if (!_isRunning && _shouldShowTimer()) {
      _controller.reverse(
        from: _controller.value == 0 ? 1.0 : _controller.value,
      );
      setState(() {
        _isRunning = true;
        _isPaused = false;
      });
    }
  }

  void _pauseTimer() {
    if (_isRunning && _shouldShowTimer()) {
      _controller.stop();
      setState(() {
        _isRunning = false;
        _isPaused = true;
      });
    }
  }

  void _resumeTimer() {
    if (_isPaused && _shouldShowTimer()) {
      _controller.reverse(from: _controller.value);
      setState(() {
        _isRunning = true;
        _isPaused = false;
      });
    }
  }

  void _resetTimer() {
    if (_shouldShowTimer()) {
      _controller.stop();
      _controller.reset();
    }
    setState(() {
      _currentState = TimerState.work;
      _currentRound = 1;
      _remainingSeconds = _getInitialSeconds();
      _isRunning = false;
      _isCompleted = false;
      _isPaused = false;
    });
    _initializeController();
  }

  void _nextPhase() {
    if (_currentState == TimerState.work) {
      // Move to rest period
      _currentState = TimerState.rest;
      _remainingSeconds = _getRestSeconds();
    } else {
      // Move to next round or complete
      _currentRound++;
      if (_currentRound > widget.workout.sets) {
        _completeWorkout();
        return;
      }
      _currentState = TimerState.work;
      _remainingSeconds = _getInitialSeconds();
    }

    // Only use timer for rest periods or timed workouts
    if (_currentState == TimerState.rest ||
        widget.workout.type == WorkoutType.timed) {
      _controller.duration = Duration(seconds: _remainingSeconds);
      _controller.reset();
    }

    // Auto-start the timer for rest periods and timed workouts
    if (_currentState == TimerState.rest) {
      // Auto-start rest timer for both timed and reps workouts
      setState(() {
        _isRunning = true;
        _isPaused = false;
      });
      if (_shouldShowTimer()) {
        _controller.reverse(from: 1.0);
      }
    } else if (widget.workout.type == WorkoutType.timed) {
      // Auto-start work timer only for timed workouts
      setState(() {
        _isRunning = true;
        _isPaused = false;
      });
      if (_shouldShowTimer()) {
        _controller.reverse(from: 1.0);
      }
    } else {
      // For reps workouts in work state, stop any running timer
      setState(() {
        _isRunning = false;
        _isPaused = false;
      });
      if (_shouldShowTimer()) {
        _controller.stop();
      }
    }
  }

  void _skipWork() {
    // Skip current work period and move to rest period
    if (_currentState == TimerState.work) {
      _currentState = TimerState.rest;
      _remainingSeconds = _getRestSeconds();

      // Set up timer for rest period
      _controller.duration = Duration(seconds: _remainingSeconds);
      _controller.reset();

      // Auto-start rest timer
      setState(() {
        _isRunning = true;
        _isPaused = false;
      });
      if (_shouldShowTimer()) {
        _controller.reverse(from: 1.0);
      }
    }
  }

  void _skipRest() {
    // Skip current rest period and move to next work period or complete
    if (_currentState == TimerState.rest) {
      _currentRound++;
      if (_currentRound > widget.workout.sets) {
        _completeWorkout();
        return;
      }
      _currentState = TimerState.work;
      _remainingSeconds = _getInitialSeconds();

      // Set up timer for next work period if it's a timed workout
      if (widget.workout.type == WorkoutType.timed) {
        _controller.duration = Duration(seconds: _remainingSeconds);
        _controller.reset();

        // Auto-start work timer for timed workouts
        setState(() {
          _isRunning = true;
          _isPaused = false;
        });
        if (_shouldShowTimer()) {
          _controller.reverse(from: 1.0);
        }
      } else {
        // For reps workouts, stop timer and wait for user to complete set
        setState(() {
          _isRunning = false;
          _isPaused = false;
        });
        if (_shouldShowTimer()) {
          _controller.stop();
        }
      }
    }
  }

  void _completeRepsSet() {
    if (_currentState == TimerState.work &&
        widget.workout.type == WorkoutType.reps &&
        !_isRunning) {
      _nextPhase();
    }
  }

  bool _shouldShowTimer() {
    // Show timer for: rest periods OR timed workouts in work period
    return _currentState == TimerState.rest ||
        (widget.workout.type == WorkoutType.timed &&
            _currentState == TimerState.work);
  }

  bool _shouldShowSkipButton() {
    // Show skip button when:
    // - Timer is running AND not completed AND
    // - (During ANY rest period OR during timed workout work period)
    return _isRunning &&
        !_isCompleted &&
        (_currentState == TimerState.rest ||
            (widget.workout.type == WorkoutType.timed &&
                _currentState == TimerState.work));
  }

  void _completeWorkout() {
    setState(() {
      _isCompleted = true;
      _isRunning = false;
      _isPaused = false;
    });
    if (_shouldShowTimer()) {
      _controller.stop();
    }

    // Mark workout as completed in the service
    WorkoutService().completeWorkout(widget.workout.id);

    // Show completion dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Workout Complete! 🎉'),
          content: Text(
            'Great job completing "${widget.workout.name}"!\n\nIt has been moved to your workout history.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to workout list
              },
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _getStateText() {
    if (_isCompleted) return 'COMPLETE!';
    if (_currentState == TimerState.work) {
      return widget.workout.type == WorkoutType.timed ? 'WORK' : 'DO REPS';
    }
    return 'REST';
  }

  String _getRoundText() {
    if (_isCompleted) return 'All sets completed!';
    return 'Set $_currentRound/${widget.workout.sets}';
  }

  Color _getTimerColor() {
    if (_isCompleted) return Colors.green;
    return _currentState == TimerState.work ? Colors.orange : Colors.blue;
  }

  String _getWorkoutDescription() {
    if (widget.workout.type == WorkoutType.timed) {
      return '${widget.workout.workValue}s work • ${widget.workout.restSeconds}s rest • ${widget.workout.sets} sets';
    } else {
      return '${widget.workout.workValue} reps • ${widget.workout.restSeconds}s rest • ${widget.workout.sets} sets';
    }
  }

  String _getDisplayValue() {
    if (_isCompleted) return 'DONE!';

    if (widget.workout.type == WorkoutType.reps &&
        _currentState == TimerState.work) {
      return '${widget.workout.workValue}'; // Show reps count during work period
    } else if (_shouldShowTimer()) {
      return _formatTime(
        _remainingSeconds,
      ); // Show timer for rest periods and timed workouts
    } else {
      return '${widget.workout.workValue}'; // Fallback to reps count
    }
  }

  String _getDisplayLabel() {
    if (_isCompleted) return '';

    if (widget.workout.type == WorkoutType.reps &&
        _currentState == TimerState.work) {
      return 'reps'; // Label for reps count
    } else if (_shouldShowTimer()) {
      return ''; // No label for timer
    } else {
      return 'reps'; // Fallback label
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.workout.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Workout info header with better spacing
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                Text(
                  widget.workout.name.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _getWorkoutDescription(),
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          Expanded(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Timer circle with better spacing
                  Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      color: _getTimerColor().withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: _getTimerColor(), width: 6),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 30),
                        Text(
                          _getStateText(),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: _getTimerColor(),
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 25),
                        Text(
                          _getDisplayValue(),
                          style: TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.bold,
                            color: _getTimerColor(),
                            height: 1.1,
                          ),
                        ),
                        if (_getDisplayLabel().isNotEmpty)
                          Text(
                            _getDisplayLabel(),
                            style: TextStyle(
                              fontSize: 18,
                              color: _getTimerColor().withOpacity(0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        const SizedBox(height: 25),
                        Text(
                          _getRoundText(),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Complete Set button for reps workouts with better spacing
                  if (widget.workout.type == WorkoutType.reps &&
                      _currentState == TimerState.work &&
                      !_isCompleted &&
                      !_isRunning)
                    Padding(
                      padding: const EdgeInsets.only(top: 30.0),
                      child: ElevatedButton(
                        onPressed: _completeRepsSet,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Complete Set',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  // Progress bar (only show when timer is active)
                  if (_shouldShowTimer())
                    LinearProgressIndicator(
                      value: _controller.value,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getTimerColor(),
                      ),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    )
                  else
                    const SizedBox(height: 8),
                  const SizedBox(height: 24),

                  // Control buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Reset Button
                      ElevatedButton.icon(
                        onPressed: _resetTimer,
                        icon: const Icon(Icons.refresh, size: 20),
                        label: const Text(
                          'Reset',
                          style: TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),

                      // Play/Pause/Resume Button (only show when timer is applicable)
                      if (_shouldShowTimer() && !_isCompleted)
                        _isPaused
                            ? ElevatedButton.icon(
                                onPressed: _resumeTimer,
                                icon: const Icon(Icons.play_arrow, size: 24),
                                label: const Text(
                                  'Resume',
                                  style: TextStyle(fontSize: 16),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              )
                            : ElevatedButton.icon(
                                onPressed: _isRunning
                                    ? _pauseTimer
                                    : _startTimer,
                                icon: Icon(
                                  _isRunning ? Icons.pause : Icons.play_arrow,
                                  size: 24,
                                ),
                                label: Text(
                                  _isRunning ? 'Pause' : 'Start',
                                  style: const TextStyle(fontSize: 16),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _getTimerColor(),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),

                      // Skip Button (show for rest periods AND timed workout work periods)
                      if (_shouldShowSkipButton())
                        ElevatedButton.icon(
                          onPressed: _currentState == TimerState.work
                              ? _skipWork
                              : _skipRest,
                          icon: const Icon(Icons.skip_next, size: 20),
                          label: const Text(
                            'Skip',
                            style: TextStyle(fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

enum TimerState { work, rest }
