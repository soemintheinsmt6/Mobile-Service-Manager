import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import 'package:mobile_service_manager/data/models/revenue.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import 'package:mobile_service_manager/core/utils/utils.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import '../../core/constants/app_colors.dart';
import 'status_chip.dart';

/// The totals for the chosen dates: money first, then the status counts.
class RevenueCard extends StatelessWidget {
  const RevenueCard({
    super.key,
    required this.title,
    required this.revenue,
  });

  final String title;
  final Revenue revenue;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final margin = revenue.priceTotal > 0
        ? '${t.profitMargin}: '
            '${(revenue.profit / revenue.priceTotal * 100).toStringAsFixed(2)}%'
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: kSectionTextStyle),
        const SizedBox(height: 2),
        Text('${t.totalItems}: ${revenue.totalServiceItemCount.formatted()}',
            style: titleTextStyle),
        const SizedBox(height: 14),
        _equalHeightRow([
          _moneyTile(t.netProfit, revenue.profit,
              note: margin, isHeadline: true),
          _moneyTile(t.totalIncome, revenue.priceTotal),
          _moneyTile(t.totalExpense, revenue.expenseTotal),
        ]),
        const SizedBox(height: 14),
        _equalHeightRow([
          _countCard(t, t.serviceStatus, {
            'done': revenue.doneCount,
            'in_progress': revenue.inProgressCount,
            'return': revenue.returnCount,
            'free': revenue.freeCount,
          }),
          _countCard(t, t.deliveryStatus, {
            'in_store': revenue.inStoreCount,
            'delivered': revenue.deliveredCount,
          }),
        ]),
      ],
    );
  }

  Widget _equalHeightRow(List<Widget> children) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [for (final child in children) Expanded(child: child)],
        ),
      );

  Widget _moneyTile(String label, int amount,
      {String? note, bool isHeadline = false}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: titleTextStyle),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                amount.toMMks(),
                style: kHeaderTextStyle.copyWith(
                  fontSize: 24,
                  color:
                      isHeadline && amount < 0 ? AppColors.danger : null,
                ),
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: 6),
              Text(note, style: titleTextStyle),
            ],
          ],
        ),
      ),
    );
  }

  Widget _countCard(AppLocalizations t, String title, Map<String, int> counts) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: kBodyTextStyle.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final MapEntry(key: status, value: count) in counts.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  spacing: 10,
                  children: [
                    StatusDot(color: setColor(status)),
                    Expanded(
                      child: Text(localizedStatus(t, status),
                          style: kDefaultTextStyle.copyWith(fontSize: 13)),
                    ),
                    Text(count.formatted(),
                        style: kBodyTextStyle.copyWith(
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
