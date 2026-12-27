import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';

const kFieldPadding = EdgeInsets.symmetric(vertical: 6);

/// Puts a field's title above it.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.title,
    this.showTitle = true,
    this.padding = kFieldPadding,
    required this.child,
  });

  final String title;
  final bool showTitle;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle)
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 5),
              child: Text(title,
                  style: titleTextStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
          child,
        ],
      ),
    );
  }
}

/// Two fields side by side.
class FieldPair extends StatelessWidget {
  const FieldPair(this.first, this.second, {super.key});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [Expanded(child: first), Expanded(child: second)],
    );
  }
}
