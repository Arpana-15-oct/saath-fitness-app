import 'package:flutter/material.dart';
import 'package:gym_app/AppState.dart';
import 'package:gym_app/Crew.dart';
import 'package:gym_app/Setup.dart';
import 'package:gym_app/WorkoutCard.dart';

class Workout {
  final String title, image;
  const Workout(this.title, this.image);
  String get programText => '${_exercises[title]?.length ?? 0} exercises';
}

void openWorkout(BuildContext context, Workout w) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => WorkoutPage(workout: w)));
}

/// Three easy moves, one round each, for the "Just 2 minutes" button.
const quickStart = '2-minute start';

const _exercises = <String, List<String>>{
  'Weight Lifting': ['Squat: 3 x 8', 'Bench press: 3 x 8', 'Deadlift: 3 x 5', 'Overhead press: 3 x 8'],
  'Cardio': ['Brisk walk: 5 min', 'Jog: 10 min', 'Jumping jacks: 3 x 30', 'Cool down: 5 min'],
  'Bicep': ['Dumbbell curl: 3 x 10', 'Hammer curl: 3 x 10', 'Concentration curl: 3 x 12'],
  'Gymnastic': ['Arm circles: 2 x 20', 'Hollow hold: 3 x 20 sec', 'Plank: 3 x 30 sec', 'Bridge: 3 x 15 sec'],
  'Pilates': ['The hundred: 1 set', 'Roll up: 2 x 8', 'Leg circles: 2 x 8', 'Glute bridge: 2 x 12'],
  'Yoga': ['Cat-cow: 1 min', 'Downward dog: 1 min', 'Warrior II: 30 sec each side', 'Child pose: 1 min'],
};

class WorkoutPage extends StatefulWidget {
  final Workout workout;
  const WorkoutPage({Key? key, required this.workout}) : super(key: key);

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  final Set<int> _done = {};

  @override
  Widget build(BuildContext context) {
    final w = widget.workout;
    final p = plan.value;
    final list = w.title == quickStart
        ? Plan('New', p?.place ?? 'Home', 2).moves
        : _exercises[w.title] ?? p?.moves ?? const <String>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(w.title),
        actions: [
          if (_exercises.containsKey(w.title))
          ValueListenableBuilder<Set<String>>(
            valueListenable: savedWorkouts,
            builder: (_, saved, __) => IconButton(
              tooltip: saved.contains(w.title) ? 'Remove from saved' : 'Save workout',
              icon: Icon(saved.contains(w.title) ? Icons.favorite : Icons.favorite_border),
              onPressed: () => toggleSaved(w.title),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Image.asset(w.image, height: 220),
          const SizedBox(height: 16),
          Text('Sample routine: ${_done.length} of ${list.length} done'),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: list.isEmpty ? 0 : _done.length / list.length),
          for (var i = 0; i < list.length; i++)
            CheckboxListTile(
              title: Text(list[i]),
              value: _done.contains(i),
              onChanged: (v) {
                setState(() => v == true ? _done.add(i) : _done.remove(i));
                // One exercise is enough to count the day.
                if (v == true) completeWorkout();
              },
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _done.isEmpty
                ? null
                : () async {
                    await completeWorkout();
                    if (context.mounted) Navigator.pop(context);
                  },
            child: const Text('Finish workout'),
          ),
        ],
      ),
    );
  }
}

class AllWorkoutsPage extends StatelessWidget {
  final String title;
  final List<Workout> workouts;
  const AllWorkoutsPage({Key? key, required this.title, required this.workouts}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Wrap(
            spacing: 12,
            runSpacing: 16,
            children: [
              for (final w in workouts)
                WorkoutCard(title: w.title, image: w.image, program: w.programText, onTap: () => openWorkout(context, w)),
            ],
          ),
        ),
      ),
    );
  }
}
