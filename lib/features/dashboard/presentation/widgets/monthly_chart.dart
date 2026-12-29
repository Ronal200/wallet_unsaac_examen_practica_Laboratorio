import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

/// Barras de saldo mensual; los saldos negativos quedan bajo el eje cero.
class MonthlyChart extends StatelessWidget {
  const MonthlyChart({super.key, required this.data});

  final List<MonthlyBalance> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: Text('Sin movimientos para el periodo seleccionado.'),
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final values = data.map((item) => item.balance);
    final lowest = math.min(0.0, values.reduce(math.min));
    final highest = math.max(0.0, values.reduce(math.max));
    final maxY = lowest == 0 && highest == 0 ? 1.0 : highest * 1.2;

    return SizedBox(
      key: const ValueKey('monthly-chart'),
      height: 220,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            // 64 px por mes evita que las etiquetas se solapen.
            width: math.max(constraints.maxWidth, data.length * 64.0 + 56),
            child: BarChart(
              BarChartData(
                minY: lowest * 1.2,
                maxY: maxY,
                borderData: FlBorderData(show: false),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(y: 0, color: scheme.outline, strokeWidth: 1),
                  ],
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 48),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          data[value.toInt()].label,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ),
                ),
                barGroups: [
                  for (final (index, item) in data.indexed)
                    BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: item.balance,
                          width: 18,
                          color: item.balance < 0
                              ? scheme.error
                              : scheme.primary,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
