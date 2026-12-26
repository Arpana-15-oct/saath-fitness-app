import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:gym_app/Crew.dart';

/// Steps needed to reach one peak. After that the crew starts the next one.
const peakSteps = 40;

/// A mountain with a trail. Each member's flag stands where their steps end,
/// so the crew's climb is visibly built from everyone's effort.
class SummitCard extends StatelessWidget {
  final int total;
  final List<String> names;
  final List<int> steps;
  const SummitCard({Key? key, required this.total, required this.names, required this.steps}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final peak = total ~/ peakSteps + 1, climbed = total % peakSteps;
    final camp = climbed < 10 ? 'Base camp' : climbed < 20 ? 'Forest camp' : climbed < 30 ? 'Ridge camp' : 'Final push';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF101A10), Color(0xFF0E1410)]),
        border: Border.all(color: Colors.white.withAlpha(23)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Peak $peak · $camp', style: const TextStyle(color: lime, fontWeight: FontWeight.w800)),
        Text('$climbed / $peakSteps', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800)),
        Text('${peakSteps - climbed} crew steps to the summit'),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: climbed / peakSteps),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (_, t, __) => SizedBox(height: 220, width: double.infinity, child: CustomPaint(painter: _Mountain(t, names, steps))),
        ),
      ]),
    );
  }
}

class _Mountain extends CustomPainter {
  final double climbed;
  final List<String> names;
  final List<int> steps;
  _Mountain(this.climbed, this.names, this.steps);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, h)
        ..lineTo(w * .22, h * .62)
        ..lineTo(w * .36, h * .70)
        ..lineTo(w * .68, h * .12)
        ..lineTo(w, h * .75)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = const Color(0xFF1B2A1C),
    );
    // Zig-zag trail from the foot of the mountain to the peak.
    final trail = Path()
      ..moveTo(w * .06, h * .95)
      ..lineTo(w * .42, h * .82)
      ..lineTo(w * .38, h * .68)
      ..lineTo(w * .64, h * .48)
      ..lineTo(w * .57, h * .34)
      ..lineTo(w * .68, h * .12);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = Colors.white24;
    canvas.drawPath(trail, line);
    final ui.PathMetric m = trail.computeMetrics().first;
    Offset at(double t) => m.getTangentForOffset(m.length * t.clamp(0.0, 1.0))!.position;
    canvas.drawPath(m.extractPath(0, m.length * climbed), line..color = lime);
    for (final camp in [.25, .5, .75]) {
      canvas.drawCircle(at(camp), 5, Paint()..color = climbed >= camp ? lime : Colors.white38);
    }
    _text(canvas, '⛰️', at(1) - const Offset(0, 16), 18);

    // Flags: each member's share of the climb, stacked in order.
    final sum = steps.fold<int>(0, (a, b) => a + b);
    var reached = 0;
    for (var i = 0; i < names.length && i < 6 && sum > 0; i++) {
      reached += steps[i];
      final p = at(climbed * reached / sum);
      canvas.drawCircle(p, 10, Paint()..color = lime);
      _text(canvas, names[i].characters.first.toUpperCase(), p, 11, const Color(0xFF101800));
    }
    canvas.drawCircle(at(climbed), 16, Paint()..color = lime.withAlpha(50));
  }

  void _text(Canvas canvas, String s, Offset centre, double fontSize, [Color color = Colors.white]) {
    final t = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(canvas, centre - Offset(t.width / 2, t.height / 2));
  }

  @override
  bool shouldRepaint(_Mountain old) => old.climbed != climbed || old.steps != steps;
}