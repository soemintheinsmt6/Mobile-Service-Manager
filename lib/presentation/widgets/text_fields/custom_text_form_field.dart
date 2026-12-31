import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import '../../../core/utils/decoration.dart';
import 'labeled_field.dart';

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    required this.title,
    this.controller,
    this.onFieldSubmitted,
  });

  final String title;
  final TextEditingController? controller;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      title: title,
      child: TextFormField(
        style: kDefaultTextStyle,
        decoration: kTextFieldDecoration(),
        autofocus: true,
        controller: controller,
        onFieldSubmitted: onFieldSubmitted,
      ),
    );
  }
}
