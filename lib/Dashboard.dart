import 'package:flutter/material.dart';
import 'package:gym_app/Crew.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Active days and the days the daily challenge was completed.
class History {
  final Set<int> days, challenges;
  const History(this.days, this.challenges);

  /// Active days in the current run. A single missed day does not break it.
  int get streak {
    final sorted = days.toList()..sort((a, b) => b - a);
    var count = 0, previous = Progress.today;
    for (final d in sorted) {
      if (previous - d > 2) break;
      count++;
      previous = d;
    }
    return count;
  }
}

final history = ValueNotifier<History>(const History({}, {}));

Future<void> loadHistory() async {
  final p = await SharedPreferences.getInstance();
  Set<int> read(String key) => (p.getStringList(key) ?? <String>[]).map(int.parse).toSet();
  history.value = History(read('days'), read('challenges'));
}

Future<void> recordDay({bool challenge = false}) async {
  final today = Progress.today;
  final h = history.value;
  history.value = History({...h.days, today}, {...h.challenges, if (challenge) today});
  final p = await SharedPreferences.getInstance();
  await p.setStringList('days', [for (final d in history.value.days) '$d']);
  await p.setStringList('challenges', [for (final d in history.value.challenges) '$d']);
}

const _challenges = [
  '10 chair sit-to-stands',
  '15 wall push-ups',
  'Walk for 5 minutes',
  'Hold a 20 second plank (knees down is fine)',
  '20 calf raises',
  'Stretch for 3 minutes',
  '10 glute bridges',
];

class DashboardTab extends StatelessWidget {
  const DashboardTab({Key? key}) : super(key: key);

  Widget _stat(String value, String label) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Text(value, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: lime)),
              Text(label, textAlign: TextAlign.center),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<History>(
      valueListenable: history,
      builder: (_, h, __) {
        final today = Progress.today;
        final done = h.challenges.contains(today);
        final badges = {'First step': 1, '7 active days': 7, '30 active days': 30};
        return ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            _stat('${h.streak}', 'day streak'),
            _stat('${h.days.length}', 'active days'),
            _stat('${h.challenges.length}', 'challenges'),
          ]),
          const Text('One missed day keeps your streak safe.'),
          Card(
            margin: const EdgeInsets.symmetric(vertical: 16),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Text('Daily challenge'),
                const SizedBox(height: 6),
                Text(_challenges[today % _challenges.length], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: done
                      ? null
                      : () async {
                          await recordDay(challenge: true);
                          await completeWorkout();
                        },
                  child: Text(done ? 'Done for today' : 'I did it'),
                ),
              ]),
            ),
          ),
          const Text('Last 35 days', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var d = today - 34; d <= today; d++)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: h.days.contains(d) ? lime : const Color(0xFF151F16),
                    borderRadius: BorderRadius.circular(8),
                    border: d == today ? Border.all(color: Colors.white54) : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final b in badges.entries)
              Chip(
                avatar: Icon(h.days.length >= b.value ? Icons.emoji_events : Icons.lock_outline, size: 18),
                label: Text(b.key),
              ),
          ]),
        ]);
      },
    );
  }
}

/// Flame with the streak count, shown at the top right. Lit once today counts.
class StreakButton extends StatelessWidget {
  const StreakButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<History>(
      valueListenable: history,
      builder: (_, h, __) {
        final color = h.days.contains(Progress.today) ? Colors.orange : Colors.grey;
        return TextButton.icon(
          icon: Icon(Icons.local_fire_department, color: color),
          label: Text('${h.streak}', style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w800)),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(appBar: AppBar(title: const Text('Your streak')), body: const DashboardTab()),
            ),
          ),
        );
      },
    );
  }
}
