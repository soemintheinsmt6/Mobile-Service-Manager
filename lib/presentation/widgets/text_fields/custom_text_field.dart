import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import '../../../core/utils/decoration.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.title,
    this.showTitle = true,
    this.controller,
    this.onChanged,
    this.padding = const EdgeInsets.symmetric(vertical: 15),
    this.obscureText = false,
    this.showHint = true,
    this.textInputType = TextInputType.number,
  });

  final String title;
  final bool showTitle;
  final TextEditingController? controller;
  final Function(String)? onChanged;
  final EdgeInsetsGeometry padding;
  final bool obscureText;
  final bool showHint;
  final TextInputType textInputType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (showTitle)
            Padding(
              padding: const EdgeInsets.only(left: 4.0, bottom: 8),
              child: Text(title, style: titleTextStyle),
            ),
          TextField(
            keyboardType: textInputType,
            textInputAction: TextInputAction.next,
            autofocus: true,
            style: kDefaultTextStyle,
            obscureText: obscureText,
            decoration: kTextFieldDecoration(
                hintText: showHint ? title : null,
                contentPadding: const EdgeInsets.all(20),
                borderRadius: 12),
            controller: controller,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
