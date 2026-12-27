import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../data/models/service_item.dart';
import 'service_tile.dart';

const _minTableWidth = 1240.0;

/// The service list. The header stays in place while the rows scroll, and both
/// move together when the table is wider than the window.
class ServiceTable extends StatefulWidget {
  const ServiceTable({
    super.key,
    required this.items,
    required this.startIndex,
    required this.emptyState,
    this.verticalController,
    this.onTap,
  });

  final List<ServiceItem> items;

  /// The position of the first item in the whole list.
  final int startIndex;
  final Widget emptyState;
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
        builder: (context, constraints) => Scrollbar(
          controller: _horizontalController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _horizontalController,
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            child: SizedBox(
              width: constraints.maxWidth > _minTableWidth
                  ? constraints.maxWidth
                  : _minTableWidth,
              child: Column(
                children: [
                  _header(AppLocalizations.of(context)!),
                  Expanded(
                    child: ListView.builder(
                      controller: widget.verticalController,
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: widget.items.length,
                      itemBuilder: (context, index) {
                        final item = widget.items[index];
                        return ServiceTile(
                          item: item,
                          index: widget.startIndex + index,
                          onTap: widget.onTap == null
                              ? null
                              : () => widget.onTap!(item),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(AppLocalizations t) {
    final labels = [
      t.no,
      t.invoiceId,
      t.customerName,
      t.phoneNo,
      t.model,
      t.error,
      t.expense,
      t.price,
      t.date,
      t.status,
      t.delivery,
      t.deliveryDate,
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ServiceRow(
        cells: [
          for (final label in labels)
            Text(label,
                style: titleTextStyle.copyWith(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
