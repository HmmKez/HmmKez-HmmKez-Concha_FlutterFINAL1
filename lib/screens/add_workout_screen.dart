import 'package:flutter/material.dart';
import '../models/workout.dart';

class AddWorkoutScreen extends StatefulWidget {
  final Function(Workout) onWorkoutCreated;

  const AddWorkoutScreen({super.key, required this.onWorkoutCreated});

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  WorkoutType _selectedType = WorkoutType.timed;
  double _workValue = 30.0;
  double _restSeconds = 15.0;
  double _sets = 3.0;

  void _saveWorkout() {
    if (_formKey.currentState!.validate()) {
      final newWorkout = Workout(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        type: _selectedType,
        workValue: _workValue.round(),
        restSeconds: _restSeconds.round(),
        sets: _sets.round(),
      );

      widget.onWorkoutCreated(newWorkout);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Workout'),
        actions: [
          Container(
            margin: const EdgeInsets.all(8),
            child: ElevatedButton.icon(
              onPressed: _saveWorkout,
              icon: const Icon(Icons.save, size: 20),
              label: const Text(
                'SAVE',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        // Wrap with SingleChildScrollView to prevent overflow
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Workout Name',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., Morning HIIT, Push Up Challenge',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a workout name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Workout Type Selection
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Workout Type',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Card(
                              elevation: 2,
                              color: _selectedType == WorkoutType.timed
                                  ? Colors.orange.withOpacity(0.1)
                                  : Colors.white,
                              child: ListTile(
                                title: const Text(
                                  'Timed',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                subtitle: const Text('e.g., plank, running'),
                                leading: Radio<WorkoutType>(
                                  value: WorkoutType.timed,
                                  groupValue: _selectedType,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedType = value!;
                                      _workValue =
                                          _selectedType == WorkoutType.timed
                                          ? 30.0
                                          : 10.0;
                                    });
                                  },
                                ),
                                onTap: () {
                                  setState(() {
                                    _selectedType = WorkoutType.timed;
                                    _workValue = 30.0;
                                  });
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Card(
                              elevation: 2,
                              color: _selectedType == WorkoutType.reps
                                  ? Colors.blue.withOpacity(0.1)
                                  : Colors.white,
                              child: ListTile(
                                title: const Text(
                                  'Reps',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                subtitle: const Text('e.g., push ups, squats'),
                                leading: Radio<WorkoutType>(
                                  value: WorkoutType.reps,
                                  groupValue: _selectedType,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedType = value!;
                                      _workValue = 10.0;
                                    });
                                  },
                                ),
                                onTap: () {
                                  setState(() {
                                    _selectedType = WorkoutType.reps;
                                    _workValue = 10.0;
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Work Value Slider (Seconds or Reps)
              _buildSlider(
                _selectedType == WorkoutType.timed
                    ? 'Work Time (seconds)'
                    : 'Reps per set',
                _workValue,
                _selectedType == WorkoutType.timed ? 10 : 1,
                _selectedType == WorkoutType.timed ? 120 : 50,
                (value) {
                  setState(() {
                    _workValue = value;
                  });
                },
                unit: _selectedType == WorkoutType.timed ? 's' : 'reps',
                color: _selectedType == WorkoutType.timed
                    ? Colors.orange
                    : Colors.blue,
              ),
              const SizedBox(height: 20),

              // Rest Time Slider
              _buildSlider(
                'Rest Time (seconds)',
                _restSeconds,
                5,
                60,
                (value) {
                  setState(() {
                    _restSeconds = value;
                  });
                },
                unit: 's',
                color: Colors.green,
              ),
              const SizedBox(height: 20),

              // Sets Slider
              _buildSlider(
                'Sets',
                _sets,
                1,
                10,
                (value) {
                  setState(() {
                    _sets = value;
                  });
                },
                unit: 'sets',
                color: Colors.purple,
              ),
              const SizedBox(height: 30),

              // Workout Summary
              Card(
                elevation: 3,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Workout Summary',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _selectedType == WorkoutType.timed
                            ? '${_sets.round()} sets of ${_workValue.round()}s work, ${_restSeconds.round()}s rest'
                            : '${_sets.round()} sets of ${_workValue.round()} reps, ${_restSeconds.round()}s rest',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.orange.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          _selectedType == WorkoutType.timed
                              ? 'Total Time: ${((_workValue + _restSeconds) * _sets) ~/ 60}m ${((_workValue + _restSeconds) * _sets) % 60}s'
                              : 'Total Reps: ${(_workValue * _sets).round()}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.orange,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Add some spacing at the bottom
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    Function(double) onChanged, {
    String unit = '',
    Color color = Colors.orange,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Text(
                    '${value.round()}$unit',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: (max - min).round(),
              onChanged: onChanged,
              activeColor: color,
              inactiveColor: color.withOpacity(0.3),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${min.round()}$unit',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  '${max.round()}$unit',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
