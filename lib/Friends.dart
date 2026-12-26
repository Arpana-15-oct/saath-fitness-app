import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_app/Coach.dart';
import 'package:gym_app/Crew.dart';
import 'package:gym_app/Dashboard.dart';
import 'package:gym_app/Summit.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CrewTab extends StatefulWidget {
  const CrewTab({Key? key}) : super(key: key);
  @override
  State<CrewTab> createState() => _CrewTabState();
}

class _CrewTabState extends State<CrewTab> {
  final _name = TextEditingController(text: progress.value.name);
  final _code = TextEditingController();
  List<dynamic> _members = [];
  String _message = 'Everyone who enters the same crew code shows up here.';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      _code.text = p.getString('crewCode') ?? '';
      if (_name.text.isEmpty) _name.text = p.getString('crewName') ?? '';
      if (_code.text.isNotEmpty) _sync();
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  /// A random code, so two groups are very unlikely to end up in the same crew.
  void _create() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    _code.text = List.generate(8, (_) => chars[random.nextInt(chars.length)]).join();
    setState(() => _members = []);
    if (_name.text.trim().isEmpty) {
      setState(() => _message = 'Code created. Add your name, then tap Join.');
    } else {
      _sync();
    }
  }

  Future<void> _sync() async {
    final name = _name.text.trim(), code = _code.text.trim().toUpperCase();
    if (name.isEmpty || !RegExp(r'^[A-Z0-9]{4,12}$').hasMatch(code)) {
      setState(() => _message = 'Enter your name and a crew code of 4 to 12 letters or numbers.');
      return;
    }
    setState(() => _message = 'Syncing...');
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('crewCode', code);
      await p.setString('crewName', name);
      // A per-device id, so two friends with the same name stay separate.
      var id = p.getString('crewId');
      if (id == null) {
        final random = Random.secure();
        id = List.generate(16, (_) => random.nextInt(16).toRadixString(16)).join();
        await p.setString('crewId', id);
      }
      final h = history.value;
      final res = await http
          .post(Uri.parse(coachUrl).resolve('/crew'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'code': code,
                'id': id,
                'name': name,
                'streak': h.streak,
                'steps': progress.value.steps,
                'last': h.days.isEmpty ? 0 : h.days.reduce((a, b) => a > b ? a : b),
              }))
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final list = jsonDecode(utf8.decode(res.bodyBytes))['members'] as List<dynamic>;
      // A streak is over once more than one day has been missed.
      for (final m in list) {
        if (Progress.today - (m['last'] as int) > 2) m['streak'] = 0;
      }
      list.sort((a, b) => (b['streak'] as int).compareTo(a['streak'] as int));
      if (!mounted) return;
      setState(() {
        _members = list;
        _message = 'New friends can take a minute to appear. Tap refresh.';
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'Could not reach the crew server. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _members.isEmpty
        ? progress.value.steps
        : _members.fold<int>(0, (sum, m) => sum + ((m['steps'] ?? 0) as int));
    return ListView(padding: const EdgeInsets.all(16), children: [
      SummitCard(
        total: total,
        names: _members.isEmpty ? [_name.text.isEmpty ? 'You' : _name.text] : [for (final m in _members) '${m['name']}'],
        steps: _members.isEmpty ? [total] : [for (final m in _members) (m['steps'] ?? 0) as int],
      ),
      const SizedBox(height: 16),
      TextField(controller: _name, maxLength: 16, decoration: const InputDecoration(labelText: 'Your name')),
      TextField(controller: _code, maxLength: 12, decoration: const InputDecoration(labelText: 'Crew code (same for all friends)')),
      FilledButton(onPressed: _sync, child: const Text('Join / refresh')),
      TextButton(onPressed: _create, child: const Text('Create a new crew code')),
      TextButton.icon(
        icon: const Icon(Icons.copy),
        label: const Text('Copy invite for friends'),
        onPressed: () async {
          final code = _code.text.trim().toUpperCase();
          if (code.isEmpty) {
            setState(() => _message = 'Create or enter a crew code first.');
            return;
          }
          await Clipboard.setData(ClipboardData(text: 'Climb with me on Saath! Crew code: $code'));
          if (mounted) setState(() => _message = 'Invite copied. Paste it to your friends.');
        },
      ),
      Text(_message),
      for (final m in _members)
        Card(
          child: ListTile(
            title: Text('${m['name']}'),
            subtitle: Text('${m['steps'] ?? 0} steps climbed · ${m['last'] == Progress.today ? 'Trained today' : 'Not yet today'}'),
            trailing: Text('🔥 ${m['streak']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
        ),
    ]);
  }
}