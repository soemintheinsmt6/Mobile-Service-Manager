import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/constants.dart';
import '../../../core/utils/decoration.dart';
import '../legacy_packages.dart';
import 'labeled_field.dart';

class CustomDropDownTextField extends StatelessWidget {
  const CustomDropDownTextField(
      {super.key,
      required this.title,
      this.showTitle = true,
      required this.dropDownList,
      this.clearOption = false,
      this.enableSearch = true,
      this.initialValue,
      this.controller,
      this.onChanged,
      this.padding = kFieldPadding});

  final String title;
  final bool showTitle;
  final List<DropDownValueModel> dropDownList;
  final bool clearOption;
  final bool enableSearch;
  final dynamic initialValue;
  final dynamic controller;
  final Function(dynamic)? onChanged;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      title: title,
      showTitle: showTitle,
      padding: padding,
      child: SizedBox(
        height: 40,
        child: LegacyMaterial(
          child: DropDownTextField(
            initialValue: initialValue,
            textStyle: kDefaultTextStyle,
            searchTextStyle: kDefaultTextStyle,
            listTextStyle: kDefaultTextStyle,
            textFieldDecoration:
                kTextFieldDecoration(hintText: showTitle ? '' : title)
                    .toLegacy(),
            clearOption: clearOption,
            enableSearch: enableSearch,
            searchAutofocus: true,
            dropdownRadius: kRadius,
            dropDownIconProperty: IconProperty(
                icon: Icons.keyboard_arrow_down,
                color: AppColors.textMuted,
                size: 18),
            clearIconProperty: IconProperty(
                icon: Icons.clear, color: AppColors.textMuted, size: 16),
            dropDownList: dropDownList,
            controller: controller,
            onChanged: (item) => onChanged!(item),
            listPadding: ListPadding(top: 10, bottom: 10),
          ),
        ),
      ),
    );
  }
}
