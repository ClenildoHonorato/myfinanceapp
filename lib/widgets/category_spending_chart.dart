import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';

class CategorySpendingChart extends StatelessWidget {
  const CategorySpendingChart({super.key, required this.data});

  final Map<String, double> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox.shrink();
    }

    final total = data.values.fold<double>(0, (sum, value) => sum + value);
    final colors = [
      const Color(0xFFD32F2F),
      const Color(0xFFEF6C00),
      const Color(0xFF00897B),
      const Color(0xFF5E35B1),
      const Color(0xFF3949AB),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gastos por categoria',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...data.entries.toList().asMap().entries.map((indexedEntry) {
              final index = indexedEntry.key;
              final entry = indexedEntry.value;
              final percent = total == 0 ? 0.0 : entry.value / total;
              final color = colors[index % colors.length];

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entry.key),
                        Text(AppFormatters.currency.format(entry.value)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: percent,
                        minHeight: 9,
                        backgroundColor: color.withValues(alpha: 0.18),
                        color: color,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
