import 'package:flutter/material.dart';

class WorkoutCard extends StatelessWidget {
  final String title;
  final String image;
  final String program;
  final VoidCallback onTap;
  const WorkoutCard({Key? key, required this.title, required this.image, required this.program, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = (MediaQuery.of(context).size.width * 0.44).clamp(140.0, 200.0).toDouble();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: size,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: size,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFF151F16),
                image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 8),
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(program, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
