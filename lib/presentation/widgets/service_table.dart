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
    this.verticalController,
    this.onTap,
  });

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
          onTap: widget.onTap == null ? null : () => widget.onTap!(item),
        );
      },
    );
  }

  Widget _header(AppLocalizations t, List<ServiceColumn> columns) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ServiceRow(
        height: 28,
        columns: columns,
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
