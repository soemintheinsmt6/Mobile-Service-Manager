import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/app_colors.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/presentation/widgets/status_chip.dart';

/// The columns of the service table, in order.
enum ServiceColumn {
  invoice(width: 84),
  customer(flex: 5),
  phone(width: 122, neededWidth: 1080),
  device(flex: 6),
  error(flex: 5),
  expense(width: 92, neededWidth: 1180, isNumber: true),
  price(width: 88, isNumber: true),
  date(width: 106, neededWidth: 800),
  status(width: 116),
  delivery(width: 112, neededWidth: 960),
  deliveryDate(width: 112, neededWidth: 1300);

  const ServiceColumn({
    this.width,
    this.flex = 0,
    this.neededWidth = 0,
    this.isNumber = false,
  });

  /// Fixed, or null to take a [flex] share of what is left.
  final double? width;
  final int flex;

  /// The column is left out when the table is narrower than this.
  final double neededWidth;
  final bool isNumber;

  /// A table this wide has room for every column.
  static const allColumnsWidth = 1300.0;

  String label(AppLocalizations t) => switch (this) {
        invoice => t.invoiceId,
        customer => t.customerName,
        phone => t.phoneNo,
        device => t.model,
        error => t.error,
        expense => t.expense,
        price => t.price,
        date => t.date,
        status => t.status,
        delivery => t.delivery,
        deliveryDate => t.deliveryDate,
      };
}

/// Lays out one row, so the header and the rows always line up.
class ServiceRow extends StatelessWidget {
  const ServiceRow({
    super.key,
    required this.height,
    required this.columns,
    required this.cellOf,
    this.checkbox,
  });

  /// Before the first column, in tables where rows can be ticked.
  final Widget? checkbox;
  final double height;
  final List<ServiceColumn> columns;
  final Widget Function(ServiceColumn column) cellOf;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          if (checkbox != null) SizedBox(width: 34, child: checkbox),
          for (final column in columns)
            if (column.width == null)
              Expanded(flex: column.flex, child: _cell(column))
            else
              SizedBox(width: column.width, child: _cell(column)),
        ],
      ),
    );
  }

  Widget _cell(ServiceColumn column) => Container(
        alignment:
            column.isNumber ? Alignment.centerRight : Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: cellOf(column),
      );
}

class ServiceTile extends StatelessWidget {
  const ServiceTile({
    super.key,
    required this.item,
    required this.columns,
    required this.isAlternate,
    this.isSelected = false,
    this.isChecked,
    this.onTap,
  });

  /// Whether the row is ticked, or null for a row without a checkbox.
  final bool? isChecked;

  final ServiceItem item;
  final List<ServiceColumn> columns;
  final bool isAlternate;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isChecked = this.isChecked;

    return Semantics(
      selected: isSelected || (isChecked ?? false),
      child: Material(
        color: isSelected
            ? AppColors.primary
            : isChecked ?? false
                ? AppColors.primarySoft
                : isAlternate
                    ? AppColors.rowAlternate
                    : AppColors.surface,
        child: InkWell(
          onTap: onTap,
          hoverColor: isSelected ? Colors.transparent : null,
          child: ServiceRow(
            height: kTableRowHeight,
            columns: columns,
            cellOf: _cell,
            // The row itself takes the focus and does the same.
            checkbox: isChecked == null
                ? null
                : ExcludeFocus(
                    child: Checkbox(
                      value: isChecked,
                      onChanged: (_) => onTap?.call(),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _cell(ServiceColumn column) => switch (column) {
        ServiceColumn.invoice => _text('${item.invoiceId}', isMuted: true),
        ServiceColumn.customer =>
          _text(item.customerName, weight: FontWeight.w600),
        ServiceColumn.phone => _text(
            item.phoneNumber == 'null' ? '' : item.phoneNumber,
            isMuted: true),
        ServiceColumn.device =>
          _text('${item.brand.target?.name ?? ''} ${item.model}'),
        ServiceColumn.error =>
          _text(item.faults.map((e) => e.name).join(', ')),
        ServiceColumn.expense =>
          _text(item.expense?.formatted() ?? '', isMuted: true),
        ServiceColumn.price => _text(item.servicePrice?.formatted() ?? ''),
        ServiceColumn.date =>
          _text(item.issueDate.formattedDate, isMuted: true),
        ServiceColumn.status => _status(item.status),
        ServiceColumn.delivery => _status(item.location),
        ServiceColumn.deliveryDate =>
          _text(item.deliveryDate?.formattedDate ?? '', isMuted: true),
      };

  Widget _status(String status) =>
      StatusLabel(status: status, color: isSelected ? Colors.white : null);

  Widget _text(String text, {bool isMuted = false, FontWeight? weight}) => Text(
        text,
        style: kDefaultTextStyle.copyWith(
          fontWeight: weight,
          color: isSelected
              ? Colors.white
              : isMuted
                  ? AppColors.textMuted
                  : null,
          // Digits of equal width, so amounts line up.
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
}
