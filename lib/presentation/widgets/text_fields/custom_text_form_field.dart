import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import '../../../core/utils/decoration.dart';
import 'labeled_field.dart';

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    required this.title,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.controller,
    this.onSaved,
    this.focusNode,
    this.onFieldSubmitted,
  });

  final String title;
  final TextInputType keyboardType;
  final int? maxLines;
  final TextEditingController? controller;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      title: title,
      child: TextFormField(
        maxLines: maxLines,
        style: kDefaultTextStyle,
        decoration: kTextFieldDecoration(),
        keyboardType: keyboardType,
        focusNode: focusNode,
        autofocus: true,
        onSaved: onSaved,
        controller: controller,
        onFieldSubmitted: onFieldSubmitted,
      ),
    );
  }
}
