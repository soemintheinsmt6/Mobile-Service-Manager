import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/data/models/technician.dart';
import 'package:mobile_service_manager/presentation/providers/technician_provider.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import 'package:mobile_service_manager/core/utils/utils.dart';
import '../../data/models/brand.dart';
import '../../data/models/fault.dart';
import '../../data/models/item.dart';
import '../providers/brand_provider.dart';
import '../providers/fault_provider.dart';
import '../providers/service_item_provider.dart';
import '../../core/utils/alert.dart';
import '../../core/utils/date_time_picker.dart';
import '../widgets/form_section.dart';
import '../widgets/picker_field.dart';
import '../widgets/status_chip.dart';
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

  _DateFilter _dateFilter = _DateFilter.none;

  Brand? _selectedBrand;
  Fault? _selectedFault;
  Technician? _selectedTechnician;

  DateTime? _specificDateTime;
  DateTime? _fromDateTime;
  DateTime? _toDateTime;

  // Stored values, such as `in_progress`.
  String? _deviceStatus;
  String? _deliveryStatus;

  @override
  void dispose() {
    _invoiceController.dispose();
    _customerNameController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(Date date, DateTime? initialDate) async {
    final dateTime =
        await showDateTimePicker(context, initialDate: initialDate);
    if (dateTime == null || !mounted) return;

    setState(() {
      switch (date) {
        case Date.specific:
          _specificDateTime = dateTime;
        case Date.from:
          _fromDateTime = dateTime;
        case Date.to:
          _toDateTime = dateTime;
      }
    });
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
    final parts = [
      _invoiceController.text,
      _customerNameController.text,
      _phoneNumberController.text,
      _selectedBrand?.name ?? '',
      _selectedFault?.name ?? '',
      _selectedTechnician?.name ?? '',
      translate(_deviceStatus ?? ''),
      translate(_deliveryStatus ?? ''),
      if (_dateFilter == _DateFilter.specific)
        _specificDateTime!.toString().formattedDate,
      if (_dateFilter == _DateFilter.range)
        '${_fromDateTime!.toString().formattedDate} - '
            '${_toDateTime!.toString().formattedDate}',
    ];

    return parts.where((part) => part.isNotEmpty).join('/');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return TitledPanel(
      title: t.search,
      action:
          FilledButton(onPressed: _searchServiceItems, child: Text(t.search)),
      child: FormColumns(
        left: [
          FormSection(
            title: t.customer,
            rows: [
              _textRow(t.invoiceId, _invoiceController, autofocus: true),
              _textRow(t.customerName, _customerNameController),
              _textRow(t.phoneNumber, _phoneNumberController),
            ],
          ),
          FormSection(title: t.date, rows: _dateRows(t)),
        ],
        right: [
          FormSection(
            title: t.repair,
            rows: [
              _itemRow(t.brand, ref.watch(brandsProvider),
                  value: _selectedBrand,
                  onChanged: (brand) => _selectedBrand = brand),
              _itemRow(t.error, ref.watch(faultsProvider),
                  value: _selectedFault,
                  onChanged: (fault) => _selectedFault = fault),
              _itemRow(t.technician, ref.watch(techniciansProvider),
                  value: _selectedTechnician,
                  onChanged: (technician) => _selectedTechnician = technician),
            ],
          ),
          FormSection(
            title: t.status,
            rows: [
              _statusRow(t, t.repair, serviceStatus,
                  value: _deviceStatus,
                  onChanged: (status) => _deviceStatus = status),
              _statusRow(t, t.delivery, deliveryStatus,
                  value: _deliveryStatus,
                  onChanged: (status) => _deliveryStatus = status),
            ],
          ),
        ],
      ),
    );
  }

  Widget _textRow(String label, TextEditingController controller,
          {bool autofocus = false}) =>
      FormTextRow(
        label: label,
        controller: controller,
        autofocus: autofocus,
        onSubmitted: _searchServiceItems,
      );

  List<Widget> _dateRows(AppLocalizations t) {
    return [
      FormRow(
        label: t.dateType,
        child: PickerField<_DateFilter>(
          options: _DateFilter.values,
          value: _dateFilter,
          labelOf: (filter) => switch (filter) {
            _DateFilter.none => t.none,
            _DateFilter.specific => t.specificDate,
            _DateFilter.range => t.fromDateToDate,
          },
          onChanged: (filter) => setState(() => _dateFilter = filter!),
        ),
      ),
      if (_dateFilter == _DateFilter.specific)
        _dateRow(t.specificDate, Date.specific, _specificDateTime),
      if (_dateFilter == _DateFilter.range) ...[
        _dateRow(t.fromDate, Date.from, _fromDateTime),
        _dateRow(t.toDate, Date.to, _toDateTime),
      ],
    ];
  }

  Widget _dateRow(String label, Date date, DateTime? value) => FormRow(
        label: label,
        child: DateField(date: value, onPressed: () => _pickDate(date, value)),
      );

  Widget _itemRow<T extends Item>(
    String label,
    List<T> items, {
    required T? value,
    required ValueChanged<T?> onChanged,
  }) =>
      FormRow(
        label: label,
        child: PickerField<T>(
          options: items,
          value: value,
          labelOf: (item) => item.name,
          isClearable: true,
          onChanged: (item) => setState(() => onChanged(item)),
        ),
      );

  Widget _statusRow(
    AppLocalizations t,
    String label,
    List<String> statuses, {
    required String? value,
    required ValueChanged<String?> onChanged,
  }) =>
      FormRow(
        label: label,
        child: PickerField<String>(
          options: statuses.map(store).toList(),
          value: value,
          labelOf: (status) => localizedStatus(t, status),
          leadingOf: (status) => StatusDot(color: setColor(status)),
          isClearable: true,
          onChanged: (status) => setState(() => onChanged(status)),
        ),
      );
}
