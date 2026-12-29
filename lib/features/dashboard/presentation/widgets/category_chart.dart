import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

/// Gráfica circular de egresos por categoría, con leyenda.
class CategoryChart extends StatelessWidget {
  const CategoryChart({super.key, required this.data});

  final List<CategoryTotal> data;

  static const List<Color> _palette = <Color>[
    Color(0xFF7B1E2B),
    Color(0xFF1565C0),
    Color(0xFF2E7D32),
    Color(0xFFB45309),
    Color(0xFF6A1B9A),
    Color(0xFF00838F),
    Color(0xFF5D4037),
    Color(0xFF455A64),
  ];

  @override
  Widget build(BuildContext context) {
    final total = data.fold<double>(0, (sum, item) => sum + item.amount);
    if (total <= 0) {
      return const SizedBox(
        height: 220,
        child: Center(child: Text('Sin gastos para el filtro seleccionado.')),
      );
    }
    return Column(
      key: const ValueKey('category-chart'),
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 36,
              sections: [
                for (final (index, item) in data.indexed)
                  PieChartSectionData(
                    value: item.amount,
                    color: _palette[index % _palette.length],
                    radius: 58,
                    title: '${(item.amount * 100 / total).round()}%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final (index, item) in data.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 12,
                  color: _palette[index % _palette.length],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(item.category, overflow: TextOverflow.ellipsis),
                ),
                Text(MoneyFormat.soles(item.amount)),
              ],
            ),
          ),
      ],
    );
  }
}
