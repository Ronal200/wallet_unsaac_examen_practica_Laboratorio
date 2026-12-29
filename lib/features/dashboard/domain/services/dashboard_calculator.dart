import 'package:wallet_unsaac/core/utils/date_format.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_filter.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Cálculos del panel financiero.
///
/// Es una clase pura: no conoce Flutter, Firestore ni el bloc. Recibe la lista
/// de movimientos y un filtro, y devuelve un [DashboardData] listo para pintar.
/// Al ser pura se puede probar con casos límite sin levantar widgets.
abstract final class DashboardCalculator {
  static DashboardData calculate(
    List<Movement> movements, {
    DashboardFilter filter = const DashboardFilter(),
  }) {
    final from = filter.from == null ? null : dateOnly(filter.from!);
    final to = filter.to == null ? null : dateOnly(filter.to!);
    if (from != null && to != null && from.isAfter(to)) {
      return const DashboardData.empty();
    }

    var income = 0.0;
    var expenses = 0.0;
    var count = 0;
    final byCategory = <String, double>{};
    final byMonth = <(int, int), double>{};

    for (final movement in movements) {
      final day = dateOnly(movement.date);
      if (filter.type != null && movement.type != filter.type) continue;
      if (from != null && day.isBefore(from)) continue;
      if (to != null && day.isAfter(to)) continue;

      count++;
      if (movement.isIncome) {
        income += movement.amount;
      } else {
        expenses += movement.amount;
        byCategory[movement.category] =
            (byCategory[movement.category] ?? 0) + movement.amount;
      }
      final month = (day.year, day.month);
      byMonth[month] = (byMonth[month] ?? 0) + movement.signedAmount;
    }

    if (count == 0) return const DashboardData.empty();

    final categories =
        [
          for (final entry in byCategory.entries)
            CategoryTotal(category: entry.key, amount: entry.value),
        ]..sort((a, b) {
          final byAmount = b.amount.compareTo(a.amount);
          return byAmount != 0 ? byAmount : a.category.compareTo(b.category);
        });

    final months =
        [
          for (final entry in byMonth.entries)
            MonthlyBalance(
              year: entry.key.$1,
              month: entry.key.$2,
              balance: entry.value,
            ),
        ]..sort((a, b) {
          final byYear = a.year.compareTo(b.year);
          return byYear != 0 ? byYear : a.month.compareTo(b.month);
        });

    return DashboardData(
      income: income,
      expenses: expenses,
      balance: income - expenses,
      count: count,
      expensesByCategory: categories,
      monthlyBalance: months,
    );
  }
}
