import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/constants.dart';

InputDecoration kTextFieldDecoration({
  String? hintText,
  EdgeInsetsGeometry? contentPadding =
      const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderSide: BorderSide(color: color, width: width),
        borderRadius: BorderRadius.circular(kRadius),
      );

  return InputDecoration(
    hintText: hintText,
    contentPadding: contentPadding,
    isDense: true,
    border: border(AppColors.inputBorder),
    enabledBorder: border(AppColors.inputBorder),
    focusedBorder: border(AppColors.primary, 1.5),
    errorBorder: border(AppColors.danger, 1.5),
  );
}
