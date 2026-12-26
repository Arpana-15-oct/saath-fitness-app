import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gym_app/Crew.dart';
import 'package:gym_app/Dashboard.dart';
import 'package:http/http.dart' as http;

// Pass at run/build time: --dart-define=COACH_URL=https://...workers.dev
const coachUrl = String.fromEnvironment('COACH_URL');

class CoachPage extends StatefulWidget {
  const CoachPage({Key? key}) : super(key: key);
  @override
  State<CoachPage> createState() => _CoachPageState();
}

class _CoachPageState extends State<CoachPage> {
  final _input = TextEditingController();
  final List<Map<String, String>> _chat = [];
  bool _busy = false;
  static bool _josh = false;
  @override
  void initState() {
    super.initState();
    if (coachUrl.isNotEmpty) _greet();
  }

  /// The coach speaks first, using today's streak.
  Future<void> _greet() {
    final h = history.value;
    final done = h.days.contains(Progress.today);
    return _send('Greet me in 2 short lines and motivate me. My streak is ${h.streak} days. '
        'Today I have ${done ? 'already exercised' : 'not exercised yet'}.');
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send([String? kickoff]) async {
    final text = kickoff ?? _input.text.trim();
    if (text.isEmpty || _busy) return;
    if (kickoff == null) _input.clear();
    setState(() {
      // The kick-off prompt is sent to the coach but not shown.
      _chat.add({'role': 'user', 'content': text, if (kickoff != null) 'hidden': 'yes'});
      _busy = true;
    });
    String reply;
    try {
      if (coachUrl.isEmpty) throw Exception('COACH_URL missing');
      final res = await http
          .post(Uri.parse(coachUrl), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'messages': _chat, 'josh': _josh}))
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      reply = jsonDecode(utf8.decode(res.bodyBytes))['reply'] as String;
    } catch (_) {
      reply = 'The AI coach is not reachable right now. You can still start a 2-minute session from Home.';
    }
    if (!mounted) return;
    setState(() {
      _chat.add({'role': 'assistant', 'content': reply});
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('AI Coach')),
      body: SafeArea(
        child: Column(children: [
          SwitchListTile(
            title: const Text('Beast mode'),
            subtitle: const Text('Tough, commanding pep talk (optional)'),
            value: _josh,
            onChanged: (v) => setState(() => _josh = v),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              const Text('General fitness ideas, not medical advice. AI can be wrong.'),
              for (final m in _chat.where((m) => m['hidden'] == null))
                Align(
                  alignment: m['role'] == 'user' ? Alignment.centerRight : Alignment.centerLeft,
                  child: Card(
                    color: m['role'] == 'user' ? colors.primary : const Color(0xFF151F16),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m['content']!, style: TextStyle(color: m['role'] == 'user' ? colors.onPrimary : colors.onSurface)),
                      ]),
                    ),
                  ),
                ),
              if (_busy) const LinearProgressIndicator(),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _input,
              maxLength: 500,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: 'I have 10 minutes at home...',
                suffixIcon: IconButton(tooltip: 'Send', icon: const Icon(Icons.send), onPressed: () => _send()),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}