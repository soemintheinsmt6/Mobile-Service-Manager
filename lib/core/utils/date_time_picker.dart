import 'package:material_ui/material_ui.dart';
import 'package:omni_datetime_picker/omni_datetime_picker.dart';

import '../../presentation/widgets/legacy_packages.dart';
import '../constants/app_colors.dart';

Future<DateTime?> showDateTimePicker(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  DateTime? selectedDateTime = await showOmniDateTimePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    type: OmniDateTimePickerType.date,
    is24HourMode: false,
    isShowSeconds: false,
    minutesInterval: 1,
    secondsInterval: 1,
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    constraints: const BoxConstraints(
      maxWidth: 350,
      maxHeight: 650,
    ),
    theme: legacyPickerTheme(context, primary: AppColors.primaryButton),
    transitionBuilder: (context, anim1, anim2, child) {
      return FadeTransition(
          opacity: anim1.drive(
            Tween(begin: 0, end: 1),
          ),
          child: Localizations.override(
            context: context,
            locale: const Locale('en'),
            child: child,
          ));
    },
    transitionDuration: const Duration(milliseconds: 200),
    barrierDismissible: true,
  );

  return selectedDateTime;
}
