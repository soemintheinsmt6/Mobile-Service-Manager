import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/constants.dart';

/// A text field with its own box, for places outside a FormSection.
InputDecoration kTextFieldDecoration({String? hintText}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderSide: BorderSide(color: color, width: width),
        borderRadius: BorderRadius.circular(kRadius),
      );

  return InputDecoration(
    hintText: hintText,
    contentPadding: const EdgeInsets.symmetric(vertical: 7, horizontal: 9),
    isDense: true,
    filled: true,
    fillColor: AppColors.surface,
    hoverColor: Colors.transparent,
    enabledBorder: border(AppColors.inputBorder),
    focusedBorder: border(AppColors.primary, 2),
  );
}
