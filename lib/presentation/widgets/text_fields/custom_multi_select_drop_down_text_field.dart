import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/app_colors.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import '../../../core/constants/constants.dart';
import '../../../core/utils/decoration.dart';
import 'package:multi_dropdown/multi_dropdown.dart';
import '../../../data/models/fault.dart';
import 'labeled_field.dart';

class CustomMultiSelectDropDownTextField extends StatelessWidget {
  const CustomMultiSelectDropDownTextField({
    super.key,
    required this.title,
    this.showTitle = true,
    required this.items,
    this.onChanged,
    this.controller,
  });

  final String title;
  final bool showTitle;
  final List<DropdownItem<Fault>> items;
  final MultiSelectController<Fault>? controller;
  final Function(List<Fault>)? onChanged;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      title: title,
      showTitle: showTitle,
      child: MultiDropdown(
        controller: controller,
        onSelectionChange: (selectedOptions) {
          if (onChanged != null) {
            onChanged!(selectedOptions);

            controller!.closeDropdown();
          }
        },
        items: items,
        searchEnabled: true,
        chipDecoration: const ChipDecoration(
          spacing: 4,
          runSpacing: 4,
          labelStyle: kDefaultTextStyle,
          deleteIcon: Icon(Icons.close, size: 14, color: AppColors.textMuted),
          backgroundColor: AppColors.primarySoft,
        ),
        fieldDecoration: FieldDecoration(
          showClearIcon: false,
          suffixIcon: const Icon(Icons.keyboard_arrow_down,
              size: 18, color: AppColors.textMuted),
          inputDecoration: kTextFieldDecoration(
            hintText: showTitle ? '' : title,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          ).copyWith(
            hintStyle: kDefaultTextStyle.copyWith(color: AppColors.hintColor),
            suffixIconConstraints:
                const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
        ),
        searchDecoration: SearchFieldDecoration(
          hintText: AppLocalizations.of(context)!.search,
          textStyle: kDefaultTextStyle,
          hintStyle: kDefaultTextStyle.copyWith(color: AppColors.hintColor),
          searchIcon: const Icon(Icons.search, size: 18),
        ),
        dropdownDecoration: const DropdownDecoration(
          elevation: 4,
          marginTop: 4,
          borderRadius: BorderRadius.all(Radius.circular(kRadius)),
        ),
        dropdownItemDecoration: const DropdownItemDecoration(
          textStyle: kDefaultTextStyle,
          selectedIcon: Icon(Icons.check, size: 16, color: AppColors.primary),
        ),
      ),
    );
  }
}
