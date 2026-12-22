import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/data/models/technician.dart';
import 'package:mobile_service_manager/presentation/providers/technician_provider.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import 'package:mobile_service_manager/core/utils/utils.dart';
import 'package:mobile_service_manager/presentation/widgets/buttons/bar_button.dart';
import '../../core/constants/constants.dart';
import '../../data/models/brand.dart';
import '../../data/models/fault.dart';
import '../providers/brand_provider.dart';
import '../providers/fault_provider.dart';
import '../providers/service_item_provider.dart';
import '../../core/utils/alert.dart';
import '../../core/utils/date_time_picker.dart';
import '../widgets/text_fields/custom_date_picker_text_field.dart';
import '../widgets/text_fields/custom_drop_down_text_field.dart';
import '../widgets/buttons/dismiss_button.dart';
import '../widgets/text_fields/custom_text_form_field.dart';

class SearchServiceItemsScreen extends ConsumerStatefulWidget {
  const SearchServiceItemsScreen({
    super.key,
  });

  @override
  ConsumerState<SearchServiceItemsScreen> createState() =>
      _EditServiceItemState();
}

class _EditServiceItemState extends ConsumerState<SearchServiceItemsScreen> {
  final TextEditingController _invoiceController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();

  late SingleValueDropDownController _brandController;
  late SingleValueDropDownController _faultController;
  late SingleValueDropDownController _technicianController;
  late SingleValueDropDownController _serviceStatusController;
  late SingleValueDropDownController _deliveryStatusController;

  final TextEditingController _specificDateController = TextEditingController();
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();

  final List<String> _dateTypes = [
    'No Date Selected',
    'Specific Date',
    'From Date To Date'
  ];

  String _selectedDateType = 'No Date Selected';

  Brand? _selectedBrand;
  Fault? _selectedFault;
  Technician? _selectedTechnician;

  DateTime? _specificDateTime;
  DateTime? _fromDateTime;
  DateTime? _toDateTime;
  String? _deviceStatus;
  String? _deliveryStatus;

  @override
  void initState() {
    super.initState();

    _brandController = SingleValueDropDownController();
    _faultController = SingleValueDropDownController();
    _technicianController = SingleValueDropDownController();
    _serviceStatusController = SingleValueDropDownController();
    _deliveryStatusController = SingleValueDropDownController();
  }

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

    switch (date) {
      case Date.specific:
        _specificDateTime = dateTime;
        _specificDateController.text =
            _specificDateTime?.toString().formattedDate ?? '';

      case Date.from:
        _fromDateTime = dateTime;
        _fromDateController.text =
            _fromDateTime?.toString().formattedDate ?? '';

      case Date.to:
        _toDateTime = dateTime;
        _toDateController.text = _toDateTime?.toString().formattedDate ?? '';
    }
  }

  bool _validateInput() {
    final t = AppLocalizations.of(context)!;

    if (_invoiceController.text.isNotEmpty &&
        int.tryParse(_invoiceController.text) == null) {
      showErrorMessage(context, t.invoiceIdInvalid);
      return false;
    }

    if (_selectedDateType == _dateTypes[1] && _specificDateTime == null) {
      showErrorMessage(context, t.pleaseAddSpecificDate);
      return false;
    }

    if (_selectedDateType == _dateTypes[1] && _specificDateTime == null) {
      showErrorMessage(context, t.pleaseAddSpecificDate);
      return false;
    }

    if (_selectedDateType == _dateTypes[2] && _fromDateTime == null) {
      showErrorMessage(context, t.fromDateRequired);
      return false;
    }

    if (_selectedDateType == _dateTypes[2] && _toDateTime == null) {
      showErrorMessage(context, t.toDateRequired);
      return false;
    }
    return true;
  }

  void _searchServiceItems() {
    if (!_validateInput()) return;

    // Get the service items notifier
    final serviceItemsNotifier = ref.read(serviceItemsProvider.notifier);

    // Perform the search
    serviceItemsNotifier.searchServiceItems(
      invoiceId: _invoiceController.text.trim(),
      customerName: _customerNameController.text.trim(),
      phoneNumber: _phoneNumberController.text,
      brand: _selectedBrand,
      fault: _selectedFault,
      technician: _selectedTechnician,
      deviceStatus: _deviceStatus,
      deliveryStatus: _deliveryStatus,
      specificDate:
          _selectedDateType == _dateTypes[1] ? _specificDateTime : null,
      fromDate: _selectedDateType == _dateTypes[2] ? _fromDateTime : null,
      toDate: _selectedDateType == _dateTypes[2] ? _toDateTime : null,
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

    if (_selectedDateType == _dateTypes[1] && _specificDateTime != null) {
      parts.add(_specificDateTime!.toString().formattedDate);
    }

    if (_selectedDateType == _dateTypes[2]) {
      if (_fromDateTime != null && _toDateTime != null) {
        final from = _fromDateTime!.toString().formattedDate;
        final to = _toDateTime!.toString().formattedDate;
        parts.add('$from - $to');
      }
    }

    return parts.join('/');
  }

  @override
  Widget build(BuildContext context) {
    final brands = ref.watch(brandsProvider);
    final faults = ref.watch(faultsProvider);
    final technicians = ref.watch(techniciansProvider);
    final t = AppLocalizations.of(context)!;

    return Card(
      child: Stack(
        children: [
          const DismissButton(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 45.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CustomTextFormField(
                    title: t.invoiceId, controller: _invoiceController),
                CustomTextFormField(
                  title: t.customerName,
                  controller: _customerNameController,
                ),
                CustomTextFormField(
                  title: t.phoneNumber,
                  controller: _phoneNumberController,
                ),
                CustomDropDownTextField(
                  title: t.brand,
                  clearOption: true,
                  controller: _brandController,
                  dropDownList: brands.map((brand) {
                    return DropDownValueModel(value: brand, name: brand.name);
                  }).toList(),
                  onChanged: (item) {
                    if (item is DropDownValueModel) {
                      _selectedBrand = item.value;
                    } else {
                      _selectedBrand = null;
                    }
                  },
                ),
                CustomDropDownTextField(
                  title: t.error,
                  clearOption: true,
                  controller: _faultController,
                  dropDownList: faults.map((fault) {
                    return DropDownValueModel(value: fault, name: fault.name);
                  }).toList(),
                  onChanged: (item) {
                    if (item is DropDownValueModel) {
                      _selectedFault = item.value;
                    } else {
                      _selectedFault = null;
                    }
                  },
                ),
                CustomDropDownTextField(
                  title: t.technician,
                  clearOption: true,
                  controller: _technicianController,
                  dropDownList: technicians.map((technician) {
                    return DropDownValueModel(
                        value: technician, name: technician.name);
                  }).toList(),
                  onChanged: (item) {
                    if (item is DropDownValueModel) {
                      _selectedTechnician = item.value;
                    } else {
                      _selectedTechnician = null;
                    }
                  },
                ),
                _changeDeviceStatusTile(),
                CustomDropDownTextField(
                  title: t.dateType,
                  initialValue: _selectedDateType,
                  enableSearch: false,
                  dropDownList: _dateTypes.map((type) {
                    return DropDownValueModel(value: type, name: type);
                  }).toList(),
                  onChanged: (item) {
                    setState(() {
                      _selectedDateType = item.value;
                    });
                  },
                ),
                _datePickerTextFields(),
                Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 10),
                    child: BarButton(
                        title: t.search, onPressed: _searchServiceItems)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _datePickerTextFields() {
    final t = AppLocalizations.of(context)!;
    return Column(
      children: [
        if (_selectedDateType == _dateTypes[1])
          CustomDatePickerTextField(
            title: t.specificDate,
            showTitle: false,
            controller: _specificDateController,
            onTap: () async {
              await _createDateTimePicker(Date.specific);
            },
          ),
        if (_selectedDateType == _dateTypes[2]) _fromDateToDate()
      ],
    );
  }

  Widget _fromDateToDate() {
    final t = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: CustomDatePickerTextField(
            title: t.fromDate,
            showTitle: false,
            controller: _fromDateController,
            onTap: () async {
              await _createDateTimePicker(Date.from);
            },
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: CustomDatePickerTextField(
            title: t.toDate,
            showTitle: false,
            controller: _toDateController,
            onTap: () async {
              await _createDateTimePicker(Date.to);
            },
          ),
        )
      ],
    );
  }

  Widget _changeDeviceStatusTile() {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(t.status, style: titleTextStyle),
          ),
          SizedBox(
            width: double.infinity,
            child: Row(
              children: [
                Expanded(
                  child: CustomDropDownTextField(
                    title: t.serviceStatus,
                    padding: EdgeInsets.zero,
                    showTitle: false,
                    enableSearch: false,
                    clearOption: true,
                    controller: _serviceStatusController,
                    dropDownList: serviceStatus
                        .map((e) => DropDownValueModel(name: e, value: e))
                        .toList(),
                    onChanged: (item) {
                      if (item is DropDownValueModel) {
                        _deviceStatus = store(item.value);
                      } else {
                        _deviceStatus = null;
                      }
                    },
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: CustomDropDownTextField(
                    title: t.deliveryStatus,
                    padding: EdgeInsets.zero,
                    showTitle: false,
                    enableSearch: false,
                    clearOption: true,
                    controller: _deliveryStatusController,
                    dropDownList: deliveryStatus
                        .map((e) => DropDownValueModel(name: e, value: e))
                        .toList(),
                    onChanged: (item) {
                      if (item is DropDownValueModel) {
                        _deliveryStatus = store(item.value);
                      } else {
                        _deliveryStatus = null;
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
