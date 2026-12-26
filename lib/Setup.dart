import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Plan {
  final String level, place;
  final int minutes;
  const Plan(this.level, this.place, this.minutes);

  List<String> get moves {
    const all = {
      'Home': ['March in place', 'Wall push-ups', 'Chair sit-to-stand', 'Glute bridge', 'Calf raises', 'Easy stretch'],
      'Gym': ['Easy treadmill walk', 'Leg press (light)', 'Chest press machine', 'Seated row', 'Stationary bike', 'Easy stretch'],
      'Outside': ['Brisk walk', 'Incline push-ups on a bench', 'Bodyweight squats', 'Step-ups', 'Easy jog or walk', 'Easy stretch'],
    };
    final count = minutes <= 5 ? 3 : minutes <= 10 ? 4 : 6;
    // Longer sessions get extra rounds.
    final sets = (level == 'Regular' ? 3 : level == 'Sometimes' ? 2 : 1) + minutes ~/ 30;
    return [for (final m in all[place]!.take(count)) '$m: $sets ${sets == 1 ? 'round' : 'rounds'}'];
  }
}

final plan = ValueNotifier<Plan?>(null);

Future<void> loadPlan() async {
  final p = await SharedPreferences.getInstance();
  final level = p.getString('level'), place = p.getString('place'), mins = p.getInt('mins');
  if (level != null && place != null && mins != null) plan.value = Plan(level, place, mins);
}

Future<void> savePlan(Plan v) async {
  plan.value = v;
  final p = await SharedPreferences.getInstance();
  await p.setString('level', v.level);
  await p.setString('place', v.place);
  await p.setInt('mins', v.minutes);
}

class SetupPage extends StatefulWidget {
  const SetupPage({Key? key}) : super(key: key);
  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  String _level = 'New', _place = 'Home';
  int _hours = 0, _minutes = 10;
  int get _mins => _hours * 60 + _minutes;

  final _hourText = TextEditingController(text: '0');
  final _minText = TextEditingController(text: '10');
  final _hourDial = FixedExtentScrollController();
  final _minDial = FixedExtentScrollController(initialItem: 10);

  @override
  void dispose() {
    _hourText.dispose();
    _minText.dispose();
    _hourDial.dispose();
    _minDial.dispose();
    super.dispose();
  }

  void _set(TextEditingController text, int value) => setState(() {
        if (text == _hourText) {
          _hours = value;
        } else {
          _minutes = value;
        }
      });

  /// A text box with a dial under it; changing one updates the other.
  Widget _time(String label, TextEditingController text, FixedExtentScrollController dial, int max) {
    return Expanded(
      child: Column(children: [
        TextField(
          controller: text,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
          decoration: InputDecoration(labelText: label),
          onChanged: (t) {
            final value = (int.tryParse(t) ?? 0).clamp(0, max).toInt();
            _set(text, value);
            dial.jumpToItem(value);
          },
        ),
        SizedBox(
          height: 130,
          child: CupertinoPicker(
            itemExtent: 40,
            scrollController: dial,
            onSelectedItemChanged: (i) {
              _set(text, i);
              // Do not overwrite what the person is in the middle of typing.
              if ((int.tryParse(text.text) ?? 0).clamp(0, max) != i) text.text = '$i';
            },
            children: [
              for (var n = 0; n <= max; n++)
                Center(child: Text('$n', style: TextStyle(fontSize: 22, color: Theme.of(context).colorScheme.onSurface))),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _pick<T>(String title, List<T> options, T selected, ValueChanged<T> onPick, [String suffix = '']) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 20),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        for (final o in options)
          ChoiceChip(label: Text('$o$suffix'), selected: o == selected, onSelected: (_) => setState(() => onPick(o))),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Every rep moves you forward.', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('Three taps. No login.'),
          _pick<String>('How active are you?', ['New', 'Sometimes', 'Regular'], _level, (v) => _level = v),
          _pick<String>('Where will you move?', ['Home', 'Gym', 'Outside'], _place, (v) => _place = v),
          const SizedBox(height: 20),
          const Text('Time on a normal day', style: TextStyle(fontWeight: FontWeight.w800)),
          const Text('Type it or turn the dial.'),
          const SizedBox(height: 8),
          Row(children: [
            _time('Hours', _hourText, _hourDial, 4),
            const SizedBox(width: 12),
            _time('Minutes', _minText, _minDial, 59),
          ]),
          if (_mins > 60) const Text('That is a long session. Build up slowly and rest between rounds.'),
          const SizedBox(height: 28),
          FilledButton(onPressed: _mins == 0 ? null : () => savePlan(Plan(_level, _place, _mins)), child: const Text('Make my plan')),
        ]),
      ),
    );
  }
}
