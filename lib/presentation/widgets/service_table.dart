import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../data/models/service_item.dart';
import 'service_tile.dart';

/// The service list, under a header that stays in place.
///
/// A narrow table leaves out the less important columns. With
/// [showAllColumns] it scrolls sideways instead, for places without a details
/// panel to show the rest.
class ServiceTable extends StatefulWidget {
  const ServiceTable({
    super.key,
    required this.items,
    required this.emptyState,
    this.showAllColumns = false,
    this.selectedId,
    this.checkedIds,
    this.onCheckAll,
    this.verticalController,
    this.onTap,
  });

  /// The ticked services, or null for a table without checkboxes. Clicking a
  /// checkbox runs [onTap], and the one in the header [onCheckAll].
  final Set<int>? checkedIds;
  final ValueChanged<bool>? onCheckAll;

  final List<ServiceItem> items;
  final Widget emptyState;
  final bool showAllColumns;
  final int? selectedId;
  final ScrollController? verticalController;
  final ValueChanged<ServiceItem>? onTap;

  @override
  State<ServiceTable> createState() => _ServiceTableState();
}

class _ServiceTableState extends State<ServiceTable> {
  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return widget.emptyState;

    return ColoredBox(
      color: AppColors.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = widget.showAllColumns
              ? math.max(constraints.maxWidth, ServiceColumn.allColumnsWidth)
              : constraints.maxWidth;
          final columns = [
            for (final column in ServiceColumn.values)
              if (width >= column.neededWidth) column,
          ];

          return Scrollbar(
            controller: _horizontalController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _horizontalController,
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: SizedBox(
                width: width,
                child: Column(
                  children: [
                    _header(AppLocalizations.of(context)!, columns),
                    Expanded(child: _rows(columns)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _rows(List<ServiceColumn> columns) {
    return ListView.builder(
      controller: widget.verticalController,
      itemCount: widget.items.length,
      itemBuilder: (context, index) {
        final item = widget.items[index];
        return ServiceTile(
          item: item,
          columns: columns,
          isAlternate: index.isOdd,
          isSelected: item.id == widget.selectedId,
          isChecked: widget.checkedIds?.contains(item.id),
          onTap: widget.onTap == null ? null : () => widget.onTap!(item),
        );
      },
    );
  }

  Widget _checkAll(AppLocalizations t) {
    final count = widget.checkedIds!.length;
    final isAll = count == widget.items.length;

    return Tooltip(
      message: t.selectAll,
      child: Checkbox(
        tristate: true,
        // Null shows a dash: some are ticked.
        value: isAll ? true : (count == 0 ? false : null),
        onChanged: (_) => widget.onCheckAll?.call(!isAll),
      ),
    );
  }

  Widget _header(AppLocalizations t, List<ServiceColumn> columns) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ServiceRow(
        height: 32,
        columns: columns,
        checkbox: widget.checkedIds == null ? null : _checkAll(t),
        cellOf: (column) => Text(
          column.label(t),
          style: kCaptionTextStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
