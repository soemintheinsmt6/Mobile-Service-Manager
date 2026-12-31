import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/extension.dart';
import '../../core/utils/utils.dart';
import '../../l10n/app_localizations.dart';
import 'status_chip.dart';

/// How the services divide over some statuses: a bar with a part for each,
/// and below it their counts and shares.
class StatusBreakdown extends StatelessWidget {
  const StatusBreakdown({super.key, required this.title, required this.counts});

  final String title;

  /// The number of services by stored status, such as `in_progress`.
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final total = counts.values.fold(0, (sum, count) => sum + count);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: kDefaultTextStyle.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            _bar(total),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                for (final MapEntry(key: status, value: count)
                    in counts.entries)
                  Expanded(
                    child: _count(
                        localizedStatus(t, status), setColor(status), count,
                        total: total),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(int total) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          height: 8,
          child: total == 0
              ? const ColoredBox(
                  color: AppColors.segmentTrack, child: SizedBox.expand())
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 2,
                  children: [
                    for (final MapEntry(key: status, value: count)
                        in counts.entries)
                      if (count > 0)
                        Expanded(
                          flex: count,
                          child: ColoredBox(color: setColor(status)),
                        ),
                  ],
                ),
        ),
      );

  Widget _count(String label, Color color, int count, {required int total}) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 6,
            children: [
              StatusDot(color: color),
              Expanded(
                child: Text(label,
                    style: kMutedTextStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 6,
              children: [
                Text(
                  count.formatted(),
                  style: kHeaderTextStyle.copyWith(
                    fontSize: 20,
                    color: count == 0 ? AppColors.textMuted : null,
                  ),
                ),
                if (count > 0) Text(_share(count, total), style: kMutedTextStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _share(int count, int total) {
    final percent = count / total * 100;
    return percent < 1 ? '<1%' : '${percent.round()}%';
  }
}
