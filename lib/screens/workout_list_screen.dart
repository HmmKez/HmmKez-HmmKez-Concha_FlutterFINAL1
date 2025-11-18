import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../services/workout_service.dart';
import 'timer_screen.dart';

class WorkoutListScreen extends StatefulWidget {
  const WorkoutListScreen({super.key});

  @override
  WorkoutListScreenState createState() => WorkoutListScreenState();
}

class WorkoutListScreenState extends State<WorkoutListScreen> {
  final WorkoutService _workoutService = WorkoutService();
  late List<Workout> _workouts;

  @override
  void initState() {
    super.initState();
    _workouts = _workoutService.workouts;
  }

  // Add this method to refresh the workouts
  void refreshWorkouts() {
    setState(() {
      _workouts = _workoutService.workouts;
    });
  }

  void _addWorkout(Workout newWorkout) {
    setState(() {
      _workoutService.addWorkout(newWorkout);
      _workouts = _workoutService.workouts;
    });
  }

  void _deleteWorkout(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Workout'),
          content: Text('Are you sure you want to delete "${_workouts[index].name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _workoutService.deleteWorkout(_workouts[index].id);
                  _workouts = _workoutService.workouts;
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Workout deleted successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _startWorkout(Workout workout) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TimerScreen(workout: workout)),
    ).then((_) {
      // Refresh the list when returning from timer screen
      setState(() {
        _workouts = _workoutService.workouts;
      });
    });
  }

  String _getWorkoutSubtitle(Workout workout) {
    if (workout.type == WorkoutType.timed) {
      return '${workout.sets} Sets • ${workout.workValue}s work, ${workout.restSeconds}s rest';
    } else {
      return '${workout.sets} Sets • ${workout.workValue} reps, ${workout.restSeconds}s rest';
    }
  }

  Widget _getWorkoutIcon(Workout workout) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: workout.type == WorkoutType.timed 
            ? Colors.orange.withOpacity(0.1)
            : Colors.blue.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        workout.type == WorkoutType.timed ? Icons.timer : Icons.repeat,
        color: workout.type == WorkoutType.timed ? Colors.orange : Colors.blue,
        size: 20,
      ),
    );
  }

  Color _getWorkoutColor(Workout workout) {
    return workout.type == WorkoutType.timed ? Colors.orange : Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Workouts',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _workouts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.fitness_center,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'No Workouts Yet',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Tap the Create button to create\n your first workout!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Your Workouts (${_workouts.length})',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_workouts.length} workouts',
                          style: const TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: _workouts.length,
                    itemBuilder: (context, index) {
                      final workout = _workouts[index];
                      final workoutColor = _getWorkoutColor(workout);
                      
                      return Dismissible(
                        key: Key(workout.id),
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 20),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        secondaryBackground: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        confirmDismiss: (direction) async {
                          return await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Delete Workout'),
                                content: Text('Delete "${workout.name}"?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        onDismissed: (direction) {
                          setState(() {
                            _workoutService.deleteWorkout(workout.id);
                            _workouts = _workoutService.workouts;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('"${workout.name}" deleted'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: Card(
                          elevation: 3,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: _getWorkoutIcon(workout),
                            title: Text(
                              workout.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  _getWorkoutSubtitle(workout),
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: workoutColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    workout.displayTime,
                                    style: TextStyle(
                                      color: workoutColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: Colors.grey[400],
                                  ),
                                  onPressed: () => _deleteWorkout(index),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: workoutColor.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.play_arrow,
                                    color: workoutColor,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                            onTap: () => _startWorkout(workout),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}