import 'package:flutter/material.dart';

/// Port of `LyricsBadge.kt` — the small "[LIRIK]" outline badge on song rows.
class LyricsBadge extends StatelessWidget {
  const LyricsBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.primary, width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '[LIRIK]',
        style: TextStyle(fontSize: 10, color: scheme.primary, height: 1.1),
      ),
    );
  }
}
