import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';

/// Puts a field's title above it.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Text(title,
              style: kMutedTextStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        child,
      ],
    );
  }
}
