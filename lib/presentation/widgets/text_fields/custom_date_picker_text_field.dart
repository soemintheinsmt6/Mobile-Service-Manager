import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/app_colors.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import '../../../core/utils/decoration.dart';
import '../../../core/utils/utils.dart';
import 'labeled_field.dart';

class CustomDatePickerTextField extends StatefulWidget {
  const CustomDatePickerTextField({
    super.key,
    required this.title,
    this.controller,
    this.padding = kFieldPadding,
    required this.onTap,
  });

  final String title;
  final TextEditingController? controller;
  final EdgeInsetsGeometry padding;
  final VoidCallback onTap;

  @override
  State<CustomDatePickerTextField> createState() =>
      _CustomDatePickerTextFieldState();
}

class _CustomDatePickerTextFieldState extends State<CustomDatePickerTextField> {
  final _focusNode = AlwaysDisabledFocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      title: widget.title,
      padding: widget.padding,
      child: TextField(
        style: kDefaultTextStyle,
        mouseCursor: SystemMouseCursors.click,
        decoration: kTextFieldDecoration(
          hintText: AppLocalizations.of(context)!.selectDate,
        ).copyWith(
          suffixIcon: const Icon(Icons.calendar_today_outlined,
              size: 16, color: AppColors.textMuted),
          suffixIconConstraints:
              const BoxConstraints(minWidth: 36, minHeight: 36),
        ),
        focusNode: _focusNode,
        controller: widget.controller,
        onTap: widget.onTap,
      ),
    );
  }
}
