import '../models/workout.dart';

class WorkoutService {
  static final WorkoutService _instance = WorkoutService._internal();
  factory WorkoutService() => _instance;
  WorkoutService._internal() {
    _initializeData();
  }

  late List<Workout> _workouts;
  late List<Workout> _completedWorkouts;

  void _initializeData() {
    _workouts = [
      Workout(
        id: '1',
        name: 'Workout 1 Sample',
        type: WorkoutType.timed,
        workValue: 30,
        restSeconds: 15,
        sets: 8,
      ),
      Workout(
        id: '2',
        name: 'Workout 2 Sample',
        type: WorkoutType.timed,
        workValue: 20,
        restSeconds: 10,
        sets: 8,
      ),
      Workout(
        id: '3',
        name: 'Push Ups',
        type: WorkoutType.reps,
        workValue: 15,
        restSeconds: 30,
        sets: 3,
      ),
    ];

    _completedWorkouts = [];
  }

  List<Workout> get workouts => List.from(_workouts);
  List<Workout> get completedWorkouts => List.from(_completedWorkouts);

  void addWorkout(Workout workout) {
    _workouts.add(workout);
  }

  void completeWorkout(String workoutId) {
    final workoutIndex = _workouts.indexWhere((w) => w.id == workoutId);
    if (workoutIndex != -1) {
      final completedWorkout = _workouts[workoutIndex];
      _workouts.removeAt(workoutIndex);
      _completedWorkouts.insert(0, completedWorkout); // Add to top of history
    }
  }

  void deleteWorkout(String workoutId) {
    _workouts.removeWhere((w) => w.id == workoutId);
  }

  void deleteCompletedWorkout(String workoutId) {
    _completedWorkouts.removeWhere((w) => w.id == workoutId);
  }
}
