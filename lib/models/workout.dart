class Workout {
  final String id;
  final String name;
  final WorkoutType type;
  final int workValue;
  final int restSeconds;
  final int sets;
  final DateTime? completedAt;

  Workout({
    required this.id,
    required this.name,
    required this.type,
    required this.workValue,
    required this.restSeconds,
    required this.sets,
    this.completedAt,
  });

  String get displayType => type == WorkoutType.timed ? 'Timed' : 'Reps';

  String get workUnit => type == WorkoutType.timed ? 's' : 'reps';

  String get displayTime {
    if (type == WorkoutType.timed) {
      final totalMinutes = (workValue + restSeconds) * sets ~/ 60;
      final totalSeconds = (workValue + restSeconds) * sets % 60;
      return '${totalMinutes}m ${totalSeconds}s';
    } else {
      return '${workValue * sets} total reps';
    }
  }

  String get completedDate {
    if (completedAt != null) {
      return 'Completed on ${completedAt!.day}/${completedAt!.month}/${completedAt!.year}';
    }
    return '';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.index,
      'workValue': workValue,
      'restSeconds': restSeconds,
      'sets': sets,
      'completedAt': completedAt?.millisecondsSinceEpoch,
    };
  }

  factory Workout.fromMap(Map<String, dynamic> map) {
    return Workout(
      id: map['id'],
      name: map['name'],
      type: WorkoutType.values[map['type']],
      workValue: map['workValue'],
      restSeconds: map['restSeconds'],
      sets: map['sets'],
      completedAt: map['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completedAt'])
          : null,
    );
  }
}

enum WorkoutType { timed, reps }
