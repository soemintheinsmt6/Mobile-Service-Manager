// Support for omni_datetime_picker, which is still built on
// `package:flutter/material.dart`. Its classes share names with material_ui but
// are different types, so the package cannot see this app's theme or
// localizations. Remove this file once it has moved.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';

/// Hands the app's theme and localizations to old packages. Wraps the whole
/// app, so the dialogs they open are covered too, such as the date picker.
class LegacyPackageBridge extends StatelessWidget {
  const LegacyPackageBridge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      MaterialUiCompatibilityBridge(child: child);
}

/// The app's text styles with [primary] as the main colour, for
/// omni_datetime_picker's `theme`.
legacy.ThemeData legacyPickerTheme(
  BuildContext context, {
  required Color primary,
}) =>
    legacy.ThemeData(
      colorScheme: legacy.ColorScheme.fromSeed(
        primary: primary,
        seedColor: Colors.white,
        brightness: Brightness.light,
      ),
      textTheme: legacy.Theme.of(context).textTheme,
    );
