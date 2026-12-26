import 'package:flutter/material.dart';
import 'package:gym_app/AppState.dart';
import 'package:gym_app/BottomNavigation.dart';
import 'package:gym_app/HeadingTitle.dart';
import 'package:gym_app/Screens.dart';
import 'package:gym_app/Setup.dart';
import 'package:gym_app/WorkoutCard.dart';
import 'package:gym_app/Coach.dart';
import 'package:gym_app/Crew.dart';
import 'package:gym_app/Dashboard.dart';
import 'package:gym_app/Friends.dart';

const _workouts = [
  Workout('Weight Lifting', 'assets/images/Workout-rafiki.webp'),
  Workout('Cardio', 'assets/images/Fitness tracker-rafiki.webp'),
  Workout('Bicep', 'assets/images/Gym-rafiki.webp'),
];

const _forYou = [
  Workout('Gymnastic', 'assets/images/Gymnastic-rafiki.webp'),
  Workout('Pilates', 'assets/images/Pilates-rafiki.webp'),
  Workout('Yoga', 'assets/images/Yoga with face masks-rafiki.webp'),
];

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _titles = ["Let's train", 'Saved', 'Crew', 'Settings'];
  final _searchController = TextEditingController();
  int _tab = 0;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          elevation: 0,
        centerTitle: false,
        actions: const [StreakButton()],
        title: Text(_titles[_tab], style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: [_home, _saved, () => const CrewTab(), _settings][_tab](),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.smart_toy),
              label: const Text('AI Coach'),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CoachPage())),
            )
          : null,
      bottomNavigationBar: BottomNavigation(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }

  Widget _home() {
    final query = _query.trim().toLowerCase();
    final matches = [..._workouts, ..._forYou].where((w) => w.title.toLowerCase().contains(query)).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        TodayCard(onStart: () => openWorkout(context, const Workout(quickStart, 'assets/images/Workout-rafiki.webp'))),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: OutlinedButton(
            onPressed: () => openWorkout(context, const Workout("Today's plan", 'assets/images/Workout-rafiki.webp')),
            child: Text('My ${plan.value!.minutes}-min ${plan.value!.place.toLowerCase()} plan'),
          ),
        ),
        _search(),
        if (query.isEmpty) ...[
          ..._section('Workouts', _workouts),
          ..._section('For You', _forYou),
        ] else if (matches.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text('No workouts found. Try another name.', textAlign: TextAlign.center),
          )
        else
          for (final w in matches)
            ListTile(
              leading: Image.asset(w.image, width: 56),
              title: Text(w.title),
              subtitle: Text(w.programText),
              onTap: () => openWorkout(context, w),
            ),
      ],
    );
  }

  Widget _saved() {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: savedWorkouts,
      builder: (context, saved, _) {
        final items = [..._workouts, ..._forYou].where((w) => saved.contains(w.title)).toList();
        if (items.isEmpty) {
          return const Center(child: Text('Tap the heart on a workout to save it.'));
        }
        return ListView(
          children: [
            for (final w in items)
              ListTile(
                leading: Image.asset(w.image, width: 56),
                title: Text(w.title),
                subtitle: Text(w.programText),
                trailing: IconButton(
                  tooltip: 'Remove from saved',
                  icon: const Icon(Icons.favorite),
                  onPressed: () => toggleSaved(w.title),
                ),
                onTap: () => openWorkout(context, w),
              ),
          ],
        );
      },
    );
  }

  Widget _settings() {
    return ListView(
      children: [
        ListTile(
          title: const Text('Change my plan'),
          onTap: () => plan.value = null,
        ),
        ListTile(
          title: const Text('Clear saved workouts'),
          onTap: clearSaved,
        ),
        const AboutListTile(applicationName: 'Gym App', applicationVersion: '1.0.0'),
      ],
    );
  }

  Widget _search() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: 'Search workouts',
          filled: true,
          fillColor: Theme.of(context).colorScheme.onSurface.withAlpha(20),
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Clear search',
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  List<Widget> _section(String title, List<Workout> items) {
    return [
      HeadingTitle(
        title: title,
        onViewAll: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AllWorkoutsPage(title: title, workouts: items)),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (final w in items)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: WorkoutCard(title: w.title, image: w.image, program: w.programText, onTap: () => openWorkout(context, w)),
              ),
          ],
        ),
      ),
    ];
  }
}
