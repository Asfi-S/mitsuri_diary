import 'package:flutter/material.dart';
import '../models/chronicle_rune.dart';

class RuneBadge extends StatelessWidget {
  final ChronicleRune rune;

  const RuneBadge({super.key, required this.rune});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        color: Colors.pink.shade100,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        rune.label,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }
}