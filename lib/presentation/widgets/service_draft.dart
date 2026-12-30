import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../data/models/brand.dart';
import '../../data/models/fault.dart';
import '../../data/models/service_item.dart';
import '../../data/models/technician.dart';

/// The values being typed for a new or existing service. The [ServiceItem]
/// itself only changes in [applyTo].
class ServiceDraft extends ChangeNotifier {
  ServiceDraft.empty() : issueDate = DateTime.now() {
    _start();
  }

  ServiceDraft.from(ServiceItem item)
      : issueDate = DateTime.parse(item.issueDate) {
    invoiceId.text = '${item.invoiceId}';
    customerName.text = item.customerName;
    phoneNumber.text = item.phoneNumber == 'null' ? '' : item.phoneNumber;
    model.text = item.model;
    imei.text = item.imei;
    price.text = item.servicePrice?.toString() ?? '';
    expense.text = item.expense?.toString() ?? '';
    remark.text = item.remark ?? '';
    brand = item.brand.target;
    technician = item.technician.target;
    faults = item.faults.toList();
    simIncluded = item.simIncluded;
    sdIncluded = item.sdIncluded;
    final delivered = item.deliveryDate;
    deliveryDate = delivered == null ? null : DateTime.parse(delivered);
    status = item.status;
    location = item.location;
    _start();
  }

  final invoiceId = TextEditingController();
  final customerName = TextEditingController();
  final phoneNumber = TextEditingController();
  final model = TextEditingController();
  final imei = TextEditingController();
  final price = TextEditingController();
  final expense = TextEditingController();
  final remark = TextEditingController();

  Brand? brand;
  Technician? technician;
  List<Fault> faults = [];
  bool simIncluded = false;
  bool sdIncluded = false;
  DateTime issueDate;
  DateTime? deliveryDate;
  String status = 'in_progress';
  String location = 'in_store';

  late List<Object?> _saved;

  late final _controllers = [
    invoiceId,
    customerName,
    phoneNumber,
    model,
    imei,
    price,
    expense,
    remark,
  ];

  void _start() {
    _saved = _values;
    for (final controller in _controllers) {
      controller.addListener(notifyListeners);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Everything the user can change, in a form that can be compared.
  List<Object?> get _values => [
        for (final controller in _controllers) controller.text,
        brand?.id,
        technician?.id,
        (faults.map((e) => e.id).toList()..sort()).join(','),
        simIncluded,
        sdIncluded,
        issueDate,
        deliveryDate,
        status,
        location,
      ];

  bool get hasChanges => !listEquals(_values, _saved);

  int get profit =>
      (int.tryParse(price.text) ?? 0) - (int.tryParse(expense.text) ?? 0);

  /// Runs [edit], which sets fields of this draft, and updates the form.
  void change(VoidCallback edit) {
    edit();
    notifyListeners();
  }

  /// The first problem that prevents saving, or null.
  String? validate(AppLocalizations t) {
    if ((int.tryParse(invoiceId.text) ?? 0) == 0) return t.invoiceIdInvalid;
    if (customerName.text.isEmpty) return t.customerNameEmpty;
    if (brand == null) return t.brandEmpty;
    if (model.text.isEmpty) return t.modelEmpty;
    if (faults.isEmpty) return t.errorFieldEmpty;
    if (location == 'delivered' && deliveryDate == null) {
      return t.deliveryDateRequired;
    }
    return null;
  }

  ServiceItem createItem() {
    final item = ServiceItem(
      invoiceId: 0,
      customerName: '',
      phoneNumber: '',
      model: '',
      imei: '',
      issueDate: '',
    );
    applyTo(item);
    return item;
  }

  /// Copies the values to [item]. Call [validate] first.
  void applyTo(ServiceItem item) {
    item.invoiceId = int.parse(invoiceId.text);
    item.customerName = customerName.text;
    item.phoneNumber = phoneNumber.text;
    item.brand.target = brand;
    item.model = model.text;
    item.imei = imei.text;
    item.setFaults(faults);
    item.servicePrice = int.tryParse(price.text);
    item.expense = int.tryParse(expense.text);
    item.technician.target = technician;
    item.remark = remark.text;
    item.issueDate = issueDate.toString();
    item.deliveryDate = deliveryDate?.toString();
    item.simIncluded = simIncluded;
    item.sdIncluded = sdIncluded;
    item.status = status;
    item.location = location;

    _saved = _values;
  }
}
