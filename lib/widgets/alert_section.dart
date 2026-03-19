import 'package:flutter/material.dart';

class AlertSection extends StatelessWidget {
  final String title;
  final Color color;
  final List<String> medicines;

  const AlertSection({
    super.key,
    required this.title,
    required this.color,
    required this.medicines,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          ...medicines.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $m', style: const TextStyle(fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }
}
