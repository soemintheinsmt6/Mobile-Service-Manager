import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/data/models/brand.dart';
import 'package:mobile_service_manager/data/models/fault.dart';
import 'package:mobile_service_manager/data/models/item.dart';
import 'package:mobile_service_manager/data/models/technician.dart';
import 'package:mobile_service_manager/presentation/providers/brand_provider.dart';
import 'package:mobile_service_manager/presentation/providers/fault_provider.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import 'package:mobile_service_manager/presentation/widgets/revenue_card.dart';
import '../providers/revenue_provider.dart';
import '../providers/technician_provider.dart';
import '../../core/utils/date_time_picker.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_header.dart';
import '../widgets/text_fields/custom_date_picker_text_field.dart';
import '../widgets/text_fields/custom_drop_down_text_field.dart';

enum DateType { specific, from, to }

class RevenueScreen extends ConsumerStatefulWidget {
  const RevenueScreen({super.key});

  @override
  ConsumerState<RevenueScreen> createState() => _RevenueScreenState();
}

class _RevenueScreenState extends ConsumerState<RevenueScreen> {
  final _brandController = SingleValueDropDownController();
  final _faultController = SingleValueDropDownController();
  final _technicianController = SingleValueDropDownController();

  final _dateController = TextEditingController();
  final _fromDateController = TextEditingController();
  final _toDateController = TextEditingController();

  Brand? _selectedBrand;
  Fault? _selectedFault;
  Technician? _selectedTechnician;

  DateTime _selectedDate = DateTime.now();
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _isDateRangeMode = false;
  bool _isIssueDate = true;
  String _revenueTitle = '';

  @override
  void initState() {
    super.initState();

    _dateController.text = _selectedDate.toString().formattedDate;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadRevenue();
    });
  }

  @override
  void dispose() {
    _brandController.dispose();
    _faultController.dispose();
    _technicianController.dispose();
    _dateController.dispose();
    _fromDateController.dispose();
    _toDateController.dispose();
    super.dispose();
  }

  void _setRevenueTitle() {
    final t = AppLocalizations.of(context)!;
    final dateBy = _isIssueDate ? '${t.issueDate}: ' : '${t.deliveryDate}: ';
    final date = _isDateRangeMode
        ? '${_fromDate.toString().formattedDate} - ${_toDate.toString().formattedDate}'
        : _selectedDate.toString().formattedDate;
    final brand = _selectedBrand == null ? '' : ' / ${_selectedBrand!.name}';
    final fault = _selectedFault == null ? '' : ' / ${_selectedFault!.name}';
    final technician = _selectedTechnician == null
        ? ''
        : ' ${t.byLabel} ${_selectedTechnician!.name}';

    setState(() {
      _revenueTitle = '$dateBy$date$brand$fault$technician';
    });
  }

  void _loadRevenue() {
    final notifier = ref.read(revenueNotifierProvider.notifier);

    _setRevenueTitle();
    if (_isDateRangeMode) {
      notifier.loadRevenueForDateRange(_fromDate!, _toDate!,
          brandId: _selectedBrand?.id,
          faultId: _selectedFault?.id,
          technicianId: _selectedTechnician?.id,
          isIssueDate: _isIssueDate);
    } else {
      notifier.loadDailyRevenue(_selectedDate,
          brandId: _selectedBrand?.id,
          faultId: _selectedFault?.id,
          technicianId: _selectedTechnician?.id,
          isIssueDate: _isIssueDate);
    }
  }

  Future<void> _selectDate(DateType dateType, DateTime? initialDate) async {
    final DateTime? picked = await showDateTimePicker(
      context,
      initialDate: initialDate ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;

    final text = picked.toString().formattedDate;
    setState(() {
      switch (dateType) {
        case DateType.specific:
          _selectedDate = picked;
          _dateController.text = text;

        case DateType.from:
          _fromDate = picked;
          _fromDateController.text = text;

        case DateType.to:
          _toDate = picked;
          _toDateController.text = text;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final revenueData = ref.watch(revenueNotifierProvider);
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      body: Column(
        children: [
          PageHeader(title: t.revenueReport),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(kPagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _filters(t),
                  const SizedBox(height: 24),
                  if (revenueData == null)
                    EmptyState(
                      icon: Icons.bar_chart_rounded,
                      title: t.noDataAvailable,
                    )
                  else
                    RevenueCard(title: _revenueTitle, revenue: revenueData),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filters(AppLocalizations t) {
    final isValidToSubmit =
        !_isDateRangeMode || (_fromDate != null && _toDate != null);
    final dateTypes = [t.issueDate, t.deliveryDate];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(t.specificDate)),
                ButtonSegment(value: true, label: Text(t.fromDateToDate)),
              ],
              selected: {_isDateRangeMode},
              onSelectionChanged: (selection) =>
                  setState(() => _isDateRangeMode = selection.first),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                if (_isDateRangeMode) ...[
                  _dateField(t.fromDate, _fromDateController,
                      () => _selectDate(DateType.from, _fromDate)),
                  _dateField(t.toDate, _toDateController,
                      () => _selectDate(DateType.to, _toDate)),
                ] else
                  _dateField(t.specificDate, _dateController,
                      () => _selectDate(DateType.specific, _selectedDate)),
                _filterBox(
                  const ValueKey('dateType'),
                  CustomDropDownTextField(
                    title: t.dateType,
                    initialValue: dateTypes[0],
                    enableSearch: false,
                    padding: EdgeInsets.zero,
                    dropDownList: [
                      for (final type in dateTypes)
                        DropDownValueModel(value: type, name: type),
                    ],
                    onChanged: (item) =>
                        _isIssueDate = item.value == dateTypes[0],
                  ),
                ),
                _itemFilter(t.brand, ref.watch(brandsProvider),
                    controller: _brandController,
                    onChanged: (item) => _selectedBrand = item),
                _itemFilter(t.error, ref.watch(faultsProvider),
                    controller: _faultController,
                    onChanged: (item) => _selectedFault = item),
                _itemFilter(t.technician, ref.watch(techniciansProvider),
                    controller: _technicianController,
                    onChanged: (item) => _selectedTechnician = item),
                FilledButton(
                  onPressed: isValidToSubmit ? _loadRevenue : null,
                  child: Text(t.submit),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The [key] keeps a filter's value when the date fields before it change.
  Widget _filterBox(Key key, Widget child) =>
      SizedBox(key: key, width: 176, child: child);

  Widget _dateField(
      String title, TextEditingController controller, VoidCallback onTap) {
    return _filterBox(
      ObjectKey(controller),
      CustomDatePickerTextField(
        title: title,
        controller: controller,
        padding: EdgeInsets.zero,
        onTap: onTap,
      ),
    );
  }

  Widget _itemFilter<T extends Item>(String title, List<T> items,
      {required SingleValueDropDownController controller,
      required ValueChanged<T?> onChanged}) {
    return _filterBox(
      ObjectKey(controller),
      CustomDropDownTextField(
        title: title,
        clearOption: true,
        padding: EdgeInsets.zero,
        controller: controller,
        dropDownList: [
          for (final item in items)
            DropDownValueModel(value: item, name: item.name),
        ],
        onChanged: (item) =>
            onChanged(item is DropDownValueModel ? item.value as T : null),
      ),
    );
  }
}
