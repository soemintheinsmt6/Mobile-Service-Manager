import 'package:material_ui/material_ui.dart';

/// Shows [child], usually an AppDialog, no wider than [width] and never
/// larger than the window.
Future<T?> showCustomDialog<T>(
  BuildContext context, {
  double width = 360,
  required Widget child,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: child,
      ),
    ),
  );
}
