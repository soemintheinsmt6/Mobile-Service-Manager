import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/data/models/technician.dart';
import 'package:mobile_service_manager/presentation/providers/technician_provider.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import 'package:mobile_service_manager/core/utils/utils.dart';
import '../../data/models/brand.dart';
import '../../data/models/fault.dart';
import '../providers/brand_provider.dart';
import '../providers/fault_provider.dart';
import '../providers/service_item_provider.dart';
import '../../core/utils/alert.dart';
import '../../core/utils/date_time_picker.dart';
import '../widgets/text_fields/custom_date_picker_text_field.dart';
import '../widgets/text_fields/custom_drop_down_text_field.dart';
import '../widgets/text_fields/custom_text_form_field.dart';
import '../widgets/text_fields/labeled_field.dart';
import '../widgets/titled_panel.dart';

enum _DateFilter { none, specific, range }

/// The search dialog. Pops a summary of the filters after searching.
class SearchServiceItemsScreen extends ConsumerStatefulWidget {
  const SearchServiceItemsScreen({
    super.key,
  });

  @override
  ConsumerState<SearchServiceItemsScreen> createState() =>
      _SearchServiceItemsState();
}

class _SearchServiceItemsState extends ConsumerState<SearchServiceItemsScreen> {
  final TextEditingController _invoiceController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();

  final _brandController = SingleValueDropDownController();
  final _faultController = SingleValueDropDownController();
  final _technicianController = SingleValueDropDownController();
  final _serviceStatusController = SingleValueDropDownController();
  final _deliveryStatusController = SingleValueDropDownController();

  final TextEditingController _specificDateController = TextEditingController();
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();

  _DateFilter _dateFilter = _DateFilter.none;

  Brand? _selectedBrand;
  Fault? _selectedFault;
  Technician? _selectedTechnician;

  DateTime? _specificDateTime;
  DateTime? _fromDateTime;
  DateTime? _toDateTime;
  String? _deviceStatus;
  String? _deliveryStatus;

  @override
  void dispose() {
    _invoiceController.dispose();
    _customerNameController.dispose();
    _phoneNumberController.dispose();
    _brandController.dispose();
    _faultController.dispose();
    _technicianController.dispose();
    _specificDateController.dispose();
    _fromDateController.dispose();
    _toDateController.dispose();
    _serviceStatusController.dispose();
    _deliveryStatusController.dispose();
    super.dispose();
  }

  Future<void> _createDateTimePicker(Date date) async {
    final dateTime = await showDateTimePicker(context);
    if (dateTime == null || !mounted) return;

    final text = dateTime.toString().formattedDate;

    switch (date) {
      case Date.specific:
        _specificDateTime = dateTime;
        _specificDateController.text = text;

      case Date.from:
        _fromDateTime = dateTime;
        _fromDateController.text = text;

      case Date.to:
        _toDateTime = dateTime;
        _toDateController.text = text;
    }
  }

  bool _validateInput() {
    final t = AppLocalizations.of(context)!;

    if (_invoiceController.text.isNotEmpty &&
        int.tryParse(_invoiceController.text) == null) {
      showErrorMessage(context, t.invoiceIdInvalid);
      return false;
    }

    if (_dateFilter == _DateFilter.specific && _specificDateTime == null) {
      showErrorMessage(context, t.pleaseAddSpecificDate);
      return false;
    }

    if (_dateFilter == _DateFilter.range && _fromDateTime == null) {
      showErrorMessage(context, t.fromDateRequired);
      return false;
    }

    if (_dateFilter == _DateFilter.range && _toDateTime == null) {
      showErrorMessage(context, t.toDateRequired);
      return false;
    }
    return true;
  }

  void _searchServiceItems() {
    if (!_validateInput()) return;

    final isSpecific = _dateFilter == _DateFilter.specific;
    final isRange = _dateFilter == _DateFilter.range;

    ref.read(serviceItemsProvider.notifier).searchServiceItems(
          invoiceId: _invoiceController.text.trim(),
          customerName: _customerNameController.text.trim(),
          phoneNumber: _phoneNumberController.text,
          brand: _selectedBrand,
          fault: _selectedFault,
          technician: _selectedTechnician,
          deviceStatus: _deviceStatus,
          deliveryStatus: _deliveryStatus,
          specificDate: isSpecific ? _specificDateTime : null,
          fromDate: isRange ? _fromDateTime : null,
          toDate: isRange ? _toDateTime : null,
        );

    // Close the search dialog
    Navigator.of(context).pop(_generateSearchString());
  }

  String _generateSearchString() {
    List<String> parts = [];

    if (_invoiceController.text.isNotEmpty) {
      parts.add(_invoiceController.text);
    }
    if (_customerNameController.text.isNotEmpty) {
      parts.add(_customerNameController.text);
    }

    if (_phoneNumberController.text.isNotEmpty) {
      parts.add(_phoneNumberController.text);
    }

    if (_selectedBrand != null) {
      parts.add(_selectedBrand!.name);
    }
    if (_selectedFault != null) {
      parts.add(_selectedFault!.name);
    }
    if (_selectedTechnician != null) {
      parts.add(_selectedTechnician!.name);
    }

    if (_deviceStatus != null && _deviceStatus!.isNotEmpty) {
      parts.add(translate(_deviceStatus!));
    }
    if (_deliveryStatus != null && _deliveryStatus!.isNotEmpty) {
      parts.add(translate(_deliveryStatus!));
    }

    if (_dateFilter == _DateFilter.specific) {
      parts.add(_specificDateTime!.toString().formattedDate);
    }

    if (_dateFilter == _DateFilter.range) {
      final from = _fromDateTime!.toString().formattedDate;
      final to = _toDateTime!.toString().formattedDate;
      parts.add('$from - $to');
    }

    return parts.join('/');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return TitledPanel(
      title: t.search,
      footer:
          FilledButton(onPressed: _searchServiceItems, child: Text(t.search)),
      child: Column(
        children: [
          FieldPair(
            CustomTextFormField(
                title: t.invoiceId,
                controller: _invoiceController,
                onFieldSubmitted: (_) => _searchServiceItems()),
            CustomTextFormField(
                title: t.customerName,
                controller: _customerNameController,
                onFieldSubmitted: (_) => _searchServiceItems()),
          ),
          FieldPair(
            CustomTextFormField(
                title: t.phoneNumber,
                controller: _phoneNumberController,
                onFieldSubmitted: (_) => _searchServiceItems()),
            _dropDown(
              title: t.brand,
              controller: _brandController,
              options: [
                for (final brand in ref.watch(brandsProvider))
                  DropDownValueModel(value: brand, name: brand.name),
              ],
              onChanged: (value) => _selectedBrand = value,
            ),
          ),
          FieldPair(
            _dropDown(
              title: t.error,
              controller: _faultController,
              options: [
                for (final fault in ref.watch(faultsProvider))
                  DropDownValueModel(value: fault, name: fault.name),
              ],
              onChanged: (value) => _selectedFault = value,
            ),
            _dropDown(
              title: t.technician,
              controller: _technicianController,
              options: [
                for (final technician in ref.watch(techniciansProvider))
                  DropDownValueModel(value: technician, name: technician.name),
              ],
              onChanged: (value) => _selectedTechnician = value,
            ),
          ),
          FieldPair(
            _statusDropDown(t, t.serviceStatus, serviceStatus,
                controller: _serviceStatusController,
                onChanged: (status) => _deviceStatus = status),
            _statusDropDown(t, t.deliveryStatus, deliveryStatus,
                controller: _deliveryStatusController,
                onChanged: (status) => _deliveryStatus = status),
          ),
          CustomDropDownTextField(
            title: t.dateType,
            initialValue: t.noDateSelected,
            enableSearch: false,
            dropDownList: [
              DropDownValueModel(
                  value: _DateFilter.none, name: t.noDateSelected),
              DropDownValueModel(
                  value: _DateFilter.specific, name: t.specificDate),
              DropDownValueModel(
                  value: _DateFilter.range, name: t.fromDateToDate),
            ],
            onChanged: (item) => setState(() => _dateFilter = item.value),
          ),
          if (_dateFilter == _DateFilter.specific)
            CustomDatePickerTextField(
              title: t.specificDate,
              controller: _specificDateController,
              onTap: () => _createDateTimePicker(Date.specific),
            ),
          if (_dateFilter == _DateFilter.range)
            FieldPair(
              CustomDatePickerTextField(
                title: t.fromDate,
                controller: _fromDateController,
                onTap: () => _createDateTimePicker(Date.from),
              ),
              CustomDatePickerTextField(
                title: t.toDate,
                controller: _toDateController,
                onTap: () => _createDateTimePicker(Date.to),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dropDown({
    required String title,
    required SingleValueDropDownController controller,
    required List<DropDownValueModel> options,
    required ValueChanged<dynamic> onChanged,
    bool enableSearch = true,
  }) {
    return CustomDropDownTextField(
      title: title,
      clearOption: true,
      enableSearch: enableSearch,
      controller: controller,
      dropDownList: options,
      onChanged: (item) =>
          onChanged(item is DropDownValueModel ? item.value : null),
    );
  }

  Widget _statusDropDown(
      AppLocalizations t, String title, List<String> statuses,
      {required SingleValueDropDownController controller,
      required ValueChanged<String?> onChanged}) {
    return _dropDown(
      title: title,
      controller: controller,
      enableSearch: false,
      options: [
        for (final status in statuses)
          DropDownValueModel(name: localizedStatus(t, status), value: status),
      ],
      onChanged: (value) => onChanged(value == null ? null : store(value)),
    );
  }
}
