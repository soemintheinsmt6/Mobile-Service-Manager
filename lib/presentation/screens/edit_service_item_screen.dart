import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import 'package:multi_dropdown/multi_dropdown.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/alert.dart';
import '../../core/utils/date_time_picker.dart';
import '../../core/utils/utils.dart';
import '../../data/models/brand.dart';
import '../../data/models/fault.dart';
import '../../data/models/service_item.dart';

import '../../data/models/technician.dart';
import '../providers/brand_provider.dart';
import '../providers/fault_provider.dart';
import '../providers/service_item_provider.dart';
import '../providers/technician_provider.dart';

import '../widgets/custom_check_box.dart';
import '../widgets/text_fields/custom_date_picker_text_field.dart';
import '../widgets/text_fields/custom_drop_down_text_field.dart';
import '../widgets/text_fields/custom_multi_select_drop_down_text_field.dart';
import '../widgets/text_fields/custom_text_form_field.dart';
import '../widgets/text_fields/labeled_field.dart';
import '../widgets/titled_panel.dart';

class EditServiceItemScreen extends ConsumerStatefulWidget {
  final ServiceItem serviceItem;

  const EditServiceItemScreen({super.key, required this.serviceItem});

  @override
  ConsumerState<EditServiceItemScreen> createState() => _EditServiceItemState();
}

class _EditServiceItemState extends ConsumerState<EditServiceItemScreen> {
  final TextEditingController _invoiceController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _imeiController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _expenseController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();

  late SingleValueDropDownController _brandController;
  late SingleValueDropDownController _technicianController;

  // Created on first build, when the app's language is known.
  late final _deviceStatusController = _statusController(_deviceStatus);
  late final _deliveryStatusController = _statusController(_deliveryStatus);

  final MultiSelectController<Fault> _faultsController =
      MultiSelectController();
  final TextEditingController _issueDateController = TextEditingController();
  final TextEditingController _deliveryDateController = TextEditingController();

  final _invoiceFocus = FocusNode();
  final _customerNameFocus = FocusNode();
  final _phoneNumberFocus = FocusNode();
  final _modelFocus = FocusNode();
  final _imeiFocus = FocusNode();
  final _priceFocus = FocusNode();
  final _expenseFocus = FocusNode();
  final _remarkFocus = FocusNode();

  Brand? _selectedBrand;
  Technician? _selectedTechnician;
  List<Fault> _selectedFaults = [];
  List<int> _selectedFaultIds = [];

  late bool _simIncluded;
  late bool _sdIncluded;
  DateTime? _issuedDateTime;
  DateTime? _deliveryDateTime;
  late String _deviceStatus;
  late String _deliveryStatus;

  int _profit = 0;

  @override
  void initState() {
    super.initState();

    final item = widget.serviceItem;
    _invoiceController.text = item.invoiceId.toString();
    _customerNameController.text = item.customerName;
    _phoneNumberController.text =
        item.phoneNumber == 'null' ? '' : item.phoneNumber.toString();
    _modelController.text = item.model;
    _imeiController.text = item.imei;
    _priceController.text = item.servicePrice?.toString() ?? '';
    _expenseController.text = item.expense?.toString() ?? '';
    _priceController.addListener(_calculateProfit);
    _expenseController.addListener(_calculateProfit);
    _calculateProfit();

    _remarkController.text = item.remark ?? '';
    _simIncluded = item.simIncluded;
    _sdIncluded = item.sdIncluded;

    _selectedBrand = item.brand.target;
    _brandController = SingleValueDropDownController(
        data: DropDownValueModel(
            name: _selectedBrand?.name ?? '', value: _selectedBrand));

    _selectedTechnician = item.technician.target;
    _technicianController = SingleValueDropDownController(
        data: _selectedTechnician == null
            ? null
            : DropDownValueModel(
                name: _selectedTechnician?.name ?? '',
                value: _selectedTechnician));

    _selectedFaults = item.faults.toList();
    _selectedFaultIds = _selectedFaults.map((e) => e.id).toList();

    _issuedDateTime = DateTime.parse(item.issueDate);
    _issueDateController.text = _issuedDateTime.toString().formattedDate;
    _deliveryDateTime =
        item.deliveryDate == null ? null : DateTime.parse(item.deliveryDate!);
    _deliveryDateController.text = _deliveryDateTime == null
        ? ''
        : _deliveryDateTime.toString().formattedDate;

    _deviceStatus = item.status;
    _deliveryStatus = item.location;
  }

  SingleValueDropDownController _statusController(String status) =>
      SingleValueDropDownController(
          data: DropDownValueModel(
              name: localizedStatus(AppLocalizations.of(context)!, status),
              value: translate(status)));

  void _calculateProfit() {
    try {
      final int price = int.parse(
          _priceController.text.isEmpty ? '0' : _priceController.text);
      final int expense = int.parse(
          _expenseController.text.isEmpty ? '0' : _expenseController.text);

      setState(() {
        _profit = price - expense;
      });
    } catch (e) {
      setState(() {
        _profit = 0;
      });
      debugPrint('Error parsing input: $e');
    }
  }

  @override
  void dispose() {
    _invoiceController.dispose();
    _customerNameController.dispose();
    _phoneNumberController.dispose();
    _modelController.dispose();
    _imeiController.dispose();
    _priceController.removeListener(_calculateProfit);
    _expenseController.removeListener(_calculateProfit);
    _priceController.dispose();
    _expenseController.dispose();
    _remarkController.dispose();
    _brandController.dispose();
    _technicianController.dispose();
    _faultsController.dispose();
    _issueDateController.dispose();
    _deliveryDateController.dispose();
    _deviceStatusController.dispose();
    _deliveryStatusController.dispose();

    _invoiceFocus.dispose();
    _customerNameFocus.dispose();
    _phoneNumberFocus.dispose();
    _modelFocus.dispose();
    _imeiFocus.dispose();
    _priceFocus.dispose();
    _expenseFocus.dispose();
    _remarkFocus.dispose();
    super.dispose();
  }

  void _changeFocus(FocusNode focusNode) {
    FocusScope.of(context).requestFocus(focusNode);
  }

  Future<void> _createDateTimePicker({bool isDelivery = false}) async {
    final initialDate = isDelivery ? _deliveryDateTime : _issuedDateTime;
    final dateTime =
        await showDateTimePicker(context, initialDate: initialDate);

    if (dateTime != null) {
      if (isDelivery) {
        _deliveryDateTime = dateTime;
        _deliveryDateController.text =
            _deliveryDateTime.toString().formattedDate;
      } else {
        _issuedDateTime = dateTime;
        _issueDateController.text = _issuedDateTime.toString().formattedDate;
      }
    }
  }

  bool _validateInput() {
    final t = AppLocalizations.of(context)!;

    if (_invoiceController.text.isEmpty ||
        int.tryParse(_invoiceController.text) == 0) {
      showErrorMessage(context, t.invoiceIdInvalid);
      return false;
    }

    if (_customerNameController.text.isEmpty) {
      showErrorMessage(context, t.customerNameEmpty);
      return false;
    }

    if (_selectedBrand == null) {
      showErrorMessage(context, t.brandEmpty);
      return false;
    }

    if (_modelController.text.isEmpty) {
      showErrorMessage(context, t.modelEmpty);
      return false;
    }

    if (_selectedFaults.isEmpty) {
      showErrorMessage(context, t.errorFieldEmpty);
      return false;
    }

    if (_deliveryStatus == 'delivered' && _deliveryDateTime == null) {
      showErrorMessage(context, t.deliveryDateRequired);
      return false;
    }

    return true;
  }

  void _updateServiceItem() {
    if (!_validateInput()) return;

    final updated = widget.serviceItem;
    updated.invoiceId = int.parse(_invoiceController.text);
    updated.customerName = _customerNameController.text;
    updated.phoneNumber = _phoneNumberController.text;
    updated.brand.target = _selectedBrand;
    updated.model = _modelController.text;
    updated.imei = _imeiController.text;
    updated.setFaults(_selectedFaults);
    updated.servicePrice = int.tryParse(_priceController.text);
    updated.expense = int.tryParse(_expenseController.text);
    updated.technician.target = _selectedTechnician;
    updated.remark = _remarkController.text;
    updated.issueDate = _issuedDateTime.toString();
    updated.deliveryDate = _deliveryDateTime?.toString();
    updated.simIncluded = _simIncluded;
    updated.sdIncluded = _sdIncluded;
    updated.status = _deviceStatus;
    updated.location = _deliveryStatus;

    ref.read(serviceItemsProvider.notifier).updateServiceItem(updated);

    Navigator.pop(context);
  }

  Future<void> _deleteServiceItem() async {
    if (await showDeleteAlert(context) != true || !mounted) return;

    ref
        .read(serviceItemsProvider.notifier)
        .moveToTrash(widget.serviceItem.id, ref);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return TitledPanel(
      title: '${t.editService} #${widget.serviceItem.invoiceId}',
      footer: _footer(t),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _section(t.customer),
          ..._customerFields(t),
          _section(t.device),
          ..._deviceFields(t),
          _section(t.repair),
          ..._repairFields(t),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 4),
        child: Text(title,
            style: kBodyTextStyle.copyWith(fontWeight: FontWeight.bold)),
      );

  Widget _footer(AppLocalizations t) {
    return Row(
      spacing: 16,
      children: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: _deleteServiceItem,
          icon: const Icon(Icons.delete_outline, size: 18),
          label: Text(t.delete),
        ),
        Expanded(
          child: _profit == 0
              ? const SizedBox()
              : Text('${t.profit}: ${_profit.toMMks()}',
                  textAlign: TextAlign.end,
                  style: kDefaultTextStyle.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: _profit < 0 ? AppColors.danger : null)),
        ),
        FilledButton(onPressed: _updateServiceItem, child: Text(t.save)),
      ],
    );
  }

  List<Widget> _customerFields(AppLocalizations t) {
    return [
      FieldPair(
        CustomTextFormField(
          title: t.invoiceId,
          focusNode: _invoiceFocus,
          controller: _invoiceController,
          onFieldSubmitted: (_) => _changeFocus(_customerNameFocus),
        ),
        CustomTextFormField(
          title: t.customerName,
          focusNode: _customerNameFocus,
          controller: _customerNameController,
          onFieldSubmitted: (_) => _changeFocus(_phoneNumberFocus),
        ),
      ),
      FieldPair(
        CustomTextFormField(
          title: t.phoneNumber,
          focusNode: _phoneNumberFocus,
          controller: _phoneNumberController,
          onFieldSubmitted: (_) => _changeFocus(_modelFocus),
        ),
        CustomDatePickerTextField(
          title: t.issueDate,
          controller: _issueDateController,
          onTap: _createDateTimePicker,
        ),
      ),
    ];
  }

  List<Widget> _deviceFields(AppLocalizations t) {
    return [
      FieldPair(
        CustomDropDownTextField(
          title: t.brand,
          controller: _brandController,
          dropDownList: [
            for (final brand in ref.watch(brandsProvider))
              DropDownValueModel(value: brand, name: brand.name),
          ],
          onChanged: (item) =>
              _selectedBrand = item is DropDownValueModel ? item.value : null,
        ),
        CustomTextFormField(
          title: t.model,
          focusNode: _modelFocus,
          controller: _modelController,
          onFieldSubmitted: (_) => _changeFocus(_imeiFocus),
        ),
      ),
      FieldPair(
        CustomTextFormField(
          title: t.imei,
          focusNode: _imeiFocus,
          controller: _imeiController,
          onFieldSubmitted: (_) => _changeFocus(_priceFocus),
        ),
        LabeledField(
          title: t.accessories,
          child: Row(
            children: [
              CustomCheckBox(
                name: 'SIM',
                value: _simIncluded,
                onChanged: (value) => setState(() => _simIncluded = value),
              ),
              CustomCheckBox(
                name: 'SD',
                value: _sdIncluded,
                onChanged: (value) => setState(() => _sdIncluded = value),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _repairFields(AppLocalizations t) {
    return [
      FieldPair(
        CustomMultiSelectDropDownTextField(
          title: t.error,
          items: ref
              .watch(faultsProvider)
              .map((e) => DropdownItem(
                  label: e.name,
                  value: e,
                  selected: _selectedFaultIds.contains(e.id)))
              .toList(),
          controller: _faultsController,
          onChanged: (items) => _selectedFaults = items,
        ),
        CustomDropDownTextField(
          title: t.technician,
          controller: _technicianController,
          dropDownList: [
            for (final technician in ref.watch(techniciansProvider))
              DropDownValueModel(value: technician, name: technician.name),
          ],
          onChanged: (item) => _selectedTechnician =
              item is DropDownValueModel ? item.value : null,
        ),
      ),
      FieldPair(
        CustomTextFormField(
          title: t.price,
          focusNode: _priceFocus,
          controller: _priceController,
          onFieldSubmitted: (_) => _changeFocus(_expenseFocus),
        ),
        CustomTextFormField(
          title: t.expense,
          focusNode: _expenseFocus,
          controller: _expenseController,
          onFieldSubmitted: (_) => _changeFocus(_remarkFocus),
        ),
      ),
      FieldPair(
        CustomDropDownTextField(
          title: t.status,
          enableSearch: false,
          controller: _deviceStatusController,
          dropDownList: [
            for (final status in serviceStatus)
              DropDownValueModel(
                  name: localizedStatus(t, status), value: status),
          ],
          onChanged: (item) => _deviceStatus =
              item is DropDownValueModel ? store(item.value) : '',
        ),
        CustomDropDownTextField(
          title: t.delivery,
          enableSearch: false,
          controller: _deliveryStatusController,
          dropDownList: [
            for (final status in deliveryStatus)
              DropDownValueModel(
                  name: localizedStatus(t, status), value: status),
          ],
          onChanged: (item) {
            _deliveryStatus =
                item is DropDownValueModel ? store(item.value) : '';

            if (_deliveryStatus == 'in_store') {
              _deliveryDateTime = null;
              _deliveryDateController.text = '';
            }
          },
        ),
      ),
      FieldPair(
        CustomDatePickerTextField(
          title: t.deliveryDate,
          controller: _deliveryDateController,
          onTap: () => _createDateTimePicker(isDelivery: true),
        ),
        CustomTextFormField(
          title: t.remark,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          focusNode: _remarkFocus,
          controller: _remarkController,
        ),
      ),
    ];
  }
}
