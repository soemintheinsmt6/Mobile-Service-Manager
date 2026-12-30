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

/// A status with its dot, both in the status's colour unless [color] is set.
class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.status, this.color});

  /// The stored value, such as `in_progress`.
  final String status;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? setColor(status);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        StatusDot(color: color),
        Flexible(
          child: Text(
            localizedStatus(AppLocalizations.of(context)!, status),
            style: kDefaultTextStyle.copyWith(
                color: color, fontWeight: FontWeight.w500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
