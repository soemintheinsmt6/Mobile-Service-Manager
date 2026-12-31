import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';

class CustomCheckBox extends StatelessWidget {
  const CustomCheckBox(
      {required this.name,
      required this.value,
      required this.onChanged,
      super.key});

  /// The space after the name.
  static const endPadding = 8.0;

  final String name;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(kRadius),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.only(right: endPadding),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: value,
              visualDensity: VisualDensity.compact,
              onChanged: (value) => onChanged(value ?? false),
            ),
            Text(name, style: kDefaultTextStyle),
          ],
        ),
      ),
    );
  }
}
