import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import 'package:mobile_service_manager/core/utils/utils.dart';
import 'package:separated_row/separated_row.dart';

const _rowHeight = 35.0;
final _dividerColor = Colors.grey.shade300;
const _leftPadding = 8.0;
const _priceWidth = 80.0;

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
    final color = index % 2 == 0 ? Colors.white : Colors.grey.shade200;
    final phoneNumber =
        item.phoneNumber == 'null' ? '' : item.phoneNumber.toString();
    final error = item.faults.map((e) => e.name).join(', ');
    final expense = item.expense == null ? '' : item.expense!.formatted();
    final price =
        item.servicePrice == null ? '' : item.servicePrice!.formatted();
    final issueDate = item.issueDate.formattedDate;
    final deliveryDate =
        item.deliveryDate == null ? '' : item.deliveryDate!.formattedDate;

    return InkWell(
      hoverColor: Colors.transparent,
      onTap: onTap,
      child: Container(
        height: _rowHeight,
        decoration: BoxDecoration(
          color: color,
          border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
        ),
        child: SeparatedRow(
            separatorBuilder: (BuildContext context, int index) => _vDivider(),
            children: [
              _Box(text: (index + 1).toString(), width: 40),
              _Box(
                  text: item.invoiceId.toString(),
                  width: 85,
                  alignment: Alignment.centerLeft),
              _Cell(text: item.customerName, flex: 2),
              _Cell(text: phoneNumber),
              _Cell(
                  text: '${item.brand.target?.name ?? ''} ${item.model}',
                  flex: 2),
              _Cell(text: error, flex: 2),
              _Box(
                  text: expense,
                  width: _priceWidth,
                  alignment: Alignment.centerLeft),
              _Box(
                  text: price,
                  width: _priceWidth,
                  alignment: Alignment.centerLeft),
              _Cell(text: issueDate, isCenter: true),
              _Box(text: translate(item.status), color: setColor(item.status)),
              _Box(
                  text: translate(item.location),
                  color: setColor(item.location)),
              _Box(text: deliveryDate, color: Colors.grey.shade200),
            ]),
      ),
    );
  }
}

Widget serviceHeader(BuildContext context, {bool isTrash = false}) {
  final t = AppLocalizations.of(context)!;
  return Container(
    height: _rowHeight,
    decoration: BoxDecoration(
      color: isTrash ? Colors.black54 : const Color(0xFF4372C4),
      border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
    ),
    child: SeparatedRow(
        separatorBuilder: (BuildContext context, int index) => _vDivider(),
        children: [
          _Box(text: t.no, width: 40, isHeader: true),
          _Box(
              text: t.invoiceId,
              width: 85,
              alignment: Alignment.centerLeft,
              isHeader: true),
          _Cell(text: t.customerName, flex: 2, isHeader: true),
          _Cell(text: t.phoneNo, isHeader: true),
          _Cell(text: t.model, flex: 2, isHeader: true),
          _Cell(text: t.error, flex: 2, isHeader: true),
          _Box(
              text: t.expense,
              isHeader: true,
              width: _priceWidth,
              alignment: Alignment.centerLeft),
          _Box(
              text: t.price,
              isHeader: true,
              width: _priceWidth,
              alignment: Alignment.centerLeft),
          _Cell(text: t.date, isCenter: true, isHeader: true),
          _Box(text: t.status, isHeader: true),
          _Box(text: t.delivery, isHeader: true),
          _Box(text: t.deliveryDate, isHeader: true),
        ]),
  );
}

class _Cell extends StatelessWidget {
  final String text;
  final int flex;
  final bool isCenter;
  final bool isHeader;

  const _Cell({
    required this.text,
    this.flex = 1,
    this.isCenter = false,
    this.isHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = isHeader
        ? kBodyTextStyle.copyWith(
            color: Colors.white, fontWeight: FontWeight.w600)
        : kDefaultTextStyle;

    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsets.only(left: isCenter ? 0.0 : _leftPadding),
        child: Text(text,
            style: textStyle,
            textAlign: isCenter ? TextAlign.center : TextAlign.left,
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.text,
    this.color = Colors.transparent,
    this.width = 100,
    this.isHeader = false,
    this.alignment = Alignment.center,
  });

  final String text;
  final double width;
  final Color color;
  final bool isHeader;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final textStyle = isHeader
        ? kBodyTextStyle.copyWith(
            color: Colors.white, fontWeight: FontWeight.w600)
        : kDefaultTextStyle;
    final padding = alignment == Alignment.center ? 0.0 : _leftPadding;

    return Container(
        padding: EdgeInsets.only(left: padding),
        width: width,
        height: _rowHeight,
        color: color,
        alignment: alignment,
        child: Text(text,
            style: textStyle, maxLines: 1, overflow: TextOverflow.ellipsis));
  }
}

Widget _vDivider() => Container(width: 1, color: _dividerColor);
