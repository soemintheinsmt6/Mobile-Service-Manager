import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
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
import '../widgets/picker_field.dart';
import '../widgets/text_fields/labeled_field.dart';

enum DateType { specific, from, to }

class RevenueScreen extends ConsumerStatefulWidget {
  const RevenueScreen({super.key});

  @override
  ConsumerState<RevenueScreen> createState() => _RevenueScreenState();
}

class _RevenueScreenState extends ConsumerState<RevenueScreen> {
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadRevenue();
    });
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

    setState(() {
      switch (dateType) {
        case DateType.specific:
          _selectedDate = picked;
        case DateType.from:
          _fromDate = picked;
        case DateType.to:
          _toDate = picked;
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
                  const SizedBox(height: 22),
                  if (revenueData == null)
                    EmptyState(
                      icon: CupertinoIcons.chart_bar_alt_fill,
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                if (_isDateRangeMode) ...[
                  _dateField(t.fromDate, DateType.from, _fromDate),
                  _dateField(t.toDate, DateType.to, _toDate),
                ] else
                  _dateField(t.specificDate, DateType.specific, _selectedDate),
                _filterBox(
                  t.dateType,
                  PickerField<bool>(
                    options: const [true, false],
                    value: _isIssueDate,
                    labelOf: (isIssueDate) =>
                        isIssueDate ? t.issueDate : t.deliveryDate,
                    isBoxed: true,
                    onChanged: (value) => setState(() => _isIssueDate = value!),
                  ),
                ),
                _itemFilter(t.brand, ref.watch(brandsProvider),
                    value: _selectedBrand,
                    onChanged: (item) => _selectedBrand = item),
                _itemFilter(t.error, ref.watch(faultsProvider),
                    value: _selectedFault,
                    onChanged: (item) => _selectedFault = item),
                _itemFilter(t.technician, ref.watch(techniciansProvider),
                    value: _selectedTechnician,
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

  Widget _filterBox(String title, Widget child) => SizedBox(
        width: 156,
        child: LabeledField(title: title, child: child),
      );

  Widget _dateField(String title, DateType type, DateTime? date) => _filterBox(
        title,
        DateField(
          date: date,
          isBoxed: true,
          onPressed: () => _selectDate(type, date),
        ),
      );

  Widget _itemFilter<T extends Item>(
    String title,
    List<T> items, {
    required T? value,
    required ValueChanged<T?> onChanged,
  }) =>
      _filterBox(
        title,
        PickerField<T>(
          options: items,
          value: value,
          labelOf: (item) => item.name,
          isClearable: true,
          isBoxed: true,
          onChanged: (item) => setState(() => onChanged(item)),
        ),
      );
}
