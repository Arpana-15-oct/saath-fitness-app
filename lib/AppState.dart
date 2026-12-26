import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved workouts, kept on the device.
final savedWorkouts = ValueNotifier<Set<String>>({});

Future<void> loadSaved() async {
  final p = await SharedPreferences.getInstance();
  savedWorkouts.value = (p.getStringList('saved') ?? <String>[]).toSet();
}

Future<void> _store(Set<String> next) async {
  savedWorkouts.value = next;
  final p = await SharedPreferences.getInstance();
  await p.setStringList('saved', next.toList());
}

void toggleSaved(String title) {
  final next = {...savedWorkouts.value};
  if (!next.remove(title)) next.add(title);
  _store(next);
}

void clearSaved() => _store({});
