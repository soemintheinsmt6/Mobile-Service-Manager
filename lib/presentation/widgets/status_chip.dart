import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/constants.dart';
import '../../core/utils/utils.dart';

class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  /// The stored value, such as `in_progress`.
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = setColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          StatusDot(color: color),
          Flexible(
            child: Text(
              localizedStatus(AppLocalizations.of(context)!, status),
              style: kDefaultTextStyle.copyWith(
                  fontSize: 11, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
