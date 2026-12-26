import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_app/AppState.dart';
import 'package:gym_app/Crew.dart';
import 'package:gym_app/Dashboard.dart';
import 'package:gym_app/HomePage.dart';
import 'package:gym_app/Setup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadProgress();
  await loadPlan();
  await loadHistory();
  await loadSaved();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: lime,
        onPrimary: Color(0xFF101800),
        surface: Color(0xFF050706),
        onSurface: Color(0xFFF4F7F2),
        onSurfaceVariant: Color(0xFFA4AEA5),
      ),
      scaffoldBackgroundColor: const Color(0xFF050706),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Saath',
      // Lets a mouse drag the horizontal lists on web and desktop.
      scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: PointerDeviceKind.values.toSet()),
      theme: base.copyWith(textTheme: GoogleFonts.manropeTextTheme(base.textTheme)),
      // Keeps a phone-sized screen on laptops.
      builder: (_, child) => ColoredBox(
        color: Colors.black,
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 400), child: child)),
      ),
      home: ValueListenableBuilder<Plan?>(
        valueListenable: plan,
        builder: (_, value, __) => value == null ? const SetupPage() : const HomePage(),
      ),
    );
  }
}
