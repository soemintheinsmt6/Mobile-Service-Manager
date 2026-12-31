import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';

class PaginationBar extends StatelessWidget {
  const PaginationBar({
    super.key,
    required this.page,
    required this.pageSize,
    required this.itemCount,
    required this.totalItems,
    required this.onPageChanged,
  });

  /// Counted from 0.
  final int page;
  final int pageSize;

  /// How many items the current page shows.
  final int itemCount;
  final int totalItems;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final start = page * pageSize;
    final range = totalItems == 0
        ? '0 ${t.ofLabel} 0'
        : '${(start + 1).formatted()}–${(start + itemCount).formatted()} '
            '${t.ofLabel} ${totalItems.formatted()}';

    return Container(
      height: 40,
      padding: const EdgeInsets.only(left: 16, right: 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(range, style: kMutedTextStyle)),
          IconButton(
            tooltip: t.previousPage,
            icon: const Icon(CupertinoIcons.chevron_left, size: 15),
            onPressed: page > 0 ? () => onPageChanged(page - 1) : null,
          ),
          IconButton(
            tooltip: t.nextPage,
            icon: const Icon(CupertinoIcons.chevron_right, size: 15),
            onPressed: (page + 1) * pageSize < totalItems
                ? () => onPageChanged(page + 1)
                : null,
          ),
        ],
      ),
    );
  }
}
