import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/date_time_picker.dart';
import '../../core/utils/extension.dart';
import '../../core/utils/utils.dart';
import '../../data/models/brand.dart';
import '../../data/models/fault.dart';
import '../../data/models/technician.dart';
import '../providers/brand_provider.dart';
import '../providers/fault_provider.dart';
import '../providers/technician_provider.dart';
import 'custom_check_box.dart';
import 'form_section.dart';
import 'picker_field.dart';
import 'service_draft.dart';
import 'status_chip.dart';

/// The fields of a service. A new one gets two columns, and leaves out what
/// is only known later: status, delivery and expense.
class ServiceFields extends ConsumerWidget {
  const ServiceFields({super.key, required this.draft, this.isNew = false});

  final ServiceDraft draft;
  final bool isNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final customer = _customer(context, t);
        final device = _device(t, ref.watch(brandsProvider));
        final repair = _repair(
          context,
          t,
          ref.watch(faultsProvider),
          ref.watch(techniciansProvider),
        );
        final payment = _payment(t);

        if (!isNew) {
          return Column(children: [repair, payment, customer, device]);
        }
        return FormColumns(
          left: [customer, device],
          right: [repair, payment],
        );
      },
    );
  }

  Widget _customer(BuildContext context, AppLocalizations t) => FormSection(
        title: t.customer,
        rows: [
          FormTextRow(
            label: t.invoiceId,
            controller: draft.invoiceId,
            hintText: t.required,
            autofocus: isNew,
          ),
          FormTextRow(
            label: t.customerName,
            controller: draft.customerName,
            hintText: t.required,
          ),
          FormTextRow(
            label: t.phoneNumber,
            controller: draft.phoneNumber,
            hintText: t.optional,
          ),
          _dateRow(
            context,
            label: t.issueDate,
            date: draft.issueDate,
            onPicked: (date) => draft.issueDate = date,
          ),
        ],
      );

  Widget _device(AppLocalizations t, List<Brand> brands) => FormSection(
        title: t.device,
        rows: [
          FormRow(
            label: t.brand,
            child: PickerField<Brand>(
              options: brands,
              value: draft.brand,
              labelOf: (brand) => brand.name,
              placeholder: t.required,
              onChanged: (brand) => draft.change(() => draft.brand = brand),
            ),
          ),
          FormTextRow(
            label: t.model,
            controller: draft.model,
            hintText: t.required,
          ),
          FormTextRow(
            label: t.imei,
            controller: draft.imei,
            hintText: t.optional,
          ),
          FormRow(
            label: t.accessories,
            child: Padding(
              padding: const EdgeInsets.only(
                  right: FormRow.iconSpace - CustomCheckBox.endPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 4,
                children: [
                  CustomCheckBox(
                    name: 'SIM',
                    value: draft.simIncluded,
                    onChanged: (value) =>
                        draft.change(() => draft.simIncluded = value),
                  ),
                  CustomCheckBox(
                    name: 'SD',
                    value: draft.sdIncluded,
                    onChanged: (value) =>
                        draft.change(() => draft.sdIncluded = value),
                  ),
                ],
              ),
            ),
          ),
        ],
      );

  Widget _repair(
    BuildContext context,
    AppLocalizations t,
    List<Fault> faults,
    List<Technician> technicians,
  ) =>
      FormSection(
        title: t.repair,
        rows: [
          if (!isNew)
            _statusRow(t, t.status, serviceStatus,
                value: draft.status,
                onChanged: (status) => draft.status = status),
          FormRow(
            label: t.error,
            child: MultiPickerField<Fault>(
              options: faults,
              values: draft.faults,
              labelOf: (fault) => fault.name,
              placeholder: t.required,
              onChanged: (faults) => draft.change(() => draft.faults = faults),
            ),
          ),
          FormRow(
            label: t.technician,
            child: PickerField<Technician>(
              options: technicians,
              value: draft.technician,
              labelOf: (technician) => technician.name,
              isClearable: true,
              onChanged: (technician) =>
                  draft.change(() => draft.technician = technician),
            ),
          ),
          if (!isNew) ...[
            _statusRow(t, t.delivery, deliveryStatus, value: draft.location,
                onChanged: (location) {
              draft.location = location;
              if (location == 'in_store') draft.deliveryDate = null;
            }),
            _dateRow(
              context,
              label: t.deliveryDate,
              date: draft.deliveryDate,
              onPicked: (date) => draft.deliveryDate = date,
            ),
          ],
          FormTextRow(
            label: t.remark,
            controller: draft.remark,
            hintText: t.optional,
            isMultiline: true,
          ),
        ],
      );

  Widget _payment(AppLocalizations t) => FormSection(
        title: t.payment,
        rows: [
          FormTextRow(
            label: t.price,
            controller: draft.price,
            hintText: isNew ? t.optional : '0',
          ),
          if (!isNew) ...[
            FormTextRow(
              label: t.expense,
              controller: draft.expense,
              hintText: '0',
            ),
            FormRow(
              label: t.profit,
              endsWithIcon: false,
              child: Text(
                draft.profit.toMMks(),
                textAlign: TextAlign.end,
                style: kDefaultTextStyle.copyWith(
                  fontWeight: FontWeight.w700,
                  color: draft.profit < 0 ? AppColors.danger : null,
                ),
              ),
            ),
          ],
        ],
      );

  Widget _statusRow(
    AppLocalizations t,
    String label,
    List<String> statuses, {
    required String value,
    required ValueChanged<String> onChanged,
  }) =>
      FormRow(
        label: label,
        child: PickerField<String>(
          options: statuses.map(store).toList(),
          value: value,
          labelOf: (status) => localizedStatus(t, status),
          leadingOf: (status) => StatusDot(color: setColor(status)),
          onChanged: (status) => draft.change(() => onChanged(status!)),
        ),
      );

  Widget _dateRow(
    BuildContext context, {
    required String label,
    required DateTime? date,
    required ValueChanged<DateTime> onPicked,
  }) =>
      FormRow(
        label: label,
        child: DateField(
          date: date,
          onPressed: () async {
            final picked = await showDateTimePicker(context, initialDate: date);
            if (picked != null && context.mounted) {
              draft.change(() => onPicked(picked));
            }
          },
        ),
      );
}
