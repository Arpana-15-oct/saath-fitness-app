import 'package:flutter/material.dart';
import 'package:gym_app/Dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';

const lime = Color(0xFFB7FF00);

class Progress {
  final int steps;
  final int? last;
  final String name;
  final Map<String, int> friends;
  const Progress({this.steps = 0, this.last, this.name = '', this.friends = const {}});

  static int get today {
    final n = DateTime.now();
    return DateTime.utc(n.year, n.month, n.day).millisecondsSinceEpoch ~/ 86400000;
  }

  bool get comeback => last != null && today - last! > 1;
}

final progress = ValueNotifier<Progress>(const Progress());

Future<void> loadProgress() async {
  final p = await SharedPreferences.getInstance();
  final friends = <String, int>{};
  for (final code in p.getStringList('friends') ?? <String>[]) {
    final parts = code.split('~');
    if (parts.length == 2) friends[parts[0]] = int.tryParse(parts[1]) ?? 0;
  }
  progress.value = Progress(steps: p.getInt('steps') ?? 0, last: p.getInt('last'), name: p.getString('name') ?? '', friends: friends);
}

Future<void> _save(Progress v) async {
  progress.value = v;
  final p = await SharedPreferences.getInstance();
  await p.setInt('steps', v.steps);
  if (v.last != null) await p.setInt('last', v.last!);
  await p.setString('name', v.name);
  await p.setStringList('friends', [for (final f in v.friends.entries) '${f.key}~${f.value}']);
}

/// One step per active day, plus 2 for coming back after a break.
Future<void> completeWorkout() async {
  await recordDay();
  final v = progress.value;
  if (v.last == Progress.today) return;
  await _save(Progress(steps: v.steps + (v.comeback ? 3 : 1), last: Progress.today, name: v.name, friends: v.friends));
}

class TodayCard extends StatelessWidget {
  final VoidCallback onStart;
  const TodayCard({Key? key, required this.onStart}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Progress>(
      valueListenable: progress,
      builder: (_, v, __) {
        final done = v.last == Progress.today;
        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(done ? 'You showed up today.' : v.comeback ? 'Welcome back. Nothing is lost.' : 'One small step today',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(v.comeback && !done ? 'Finish one move for a +2 comeback bonus.' : 'Every rep moves you forward.'),
              if (!done) ...[
                const SizedBox(height: 14),
                FilledButton(onPressed: onStart, child: const Text('Just 2 minutes')),
              ],
            ]),
          ),
        );
      },
    );
  }
}

