import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/app_colors.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/presentation/widgets/status_chip.dart';

/// A column takes a fixed [width], or a [flex] share of what is left.
typedef _Column = ({double? width, int flex, Alignment alignment});

const _Column _flexible = (width: null, flex: 1, alignment: _left);
const _left = Alignment.centerLeft;
const _right = Alignment.centerRight;

const List<_Column> _columns = [
  (width: 46, flex: 0, alignment: _left), // No.
  (width: 86, flex: 0, alignment: _left), // Invoice
  _flexible, // Customer
  (width: 106, flex: 0, alignment: _left), // Phone
  _flexible, // Model
  _flexible, // Error
  (width: 80, flex: 0, alignment: _right), // Expense
  (width: 80, flex: 0, alignment: _right), // Price
  (width: 98, flex: 0, alignment: _left), // Date
  (width: 114, flex: 0, alignment: _left), // Status
  (width: 102, flex: 0, alignment: _left), // Delivery
  (width: 108, flex: 0, alignment: _left), // Delivery date
];

/// Lays out one row, so the header and the rows always line up.
class ServiceRow extends StatelessWidget {
  const ServiceRow({super.key, required this.cells})
      : assert(cells.length == _columns.length);

  final List<Widget> cells;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          for (final (i, column) in _columns.indexed)
            if (column.width == null)
              Expanded(flex: column.flex, child: _cell(i))
            else
              SizedBox(width: column.width, child: _cell(i)),
        ],
      ),
    );
  }

  Widget _cell(int i) => Container(
        alignment: _columns[i].alignment,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: cells[i],
      );
}

class ServiceTile extends StatelessWidget {
  const ServiceTile({
    super.key,
    required this.item,
    required this.index,
    this.onTap,
  });

  final ServiceItem item;
  final int index;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = item.brand.target?.name ?? '';

    return Material(
      color: AppColors.surface,
      shape: const Border(bottom: BorderSide(color: AppColors.border)),
      child: InkWell(
        onTap: onTap,
        hoverColor: AppColors.primarySoft,
        child: ServiceRow(
          cells: [
            _text('${index + 1}', color: AppColors.textMuted),
            _text('${item.invoiceId}', weight: FontWeight.w500),
            _text(item.customerName, weight: FontWeight.w500),
            _text(item.phoneNumber == 'null' ? '' : item.phoneNumber),
            _text('$brand ${item.model}'),
            _text(item.faults.map((e) => e.name).join(', ')),
            _text(item.expense?.formatted() ?? ''),
            _text(item.servicePrice?.formatted() ?? '',
                weight: FontWeight.w500),
            _text(item.issueDate.formattedDate),
            StatusChip(status: item.status),
            StatusChip(status: item.location),
            _text(item.deliveryDate?.formattedDate ?? ''),
          ],
        ),
      ),
    );
  }

  Widget _text(String text, {Color? color, FontWeight? weight}) => Text(
        text,
        style: kDefaultTextStyle.copyWith(color: color, fontWeight: weight),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
}
