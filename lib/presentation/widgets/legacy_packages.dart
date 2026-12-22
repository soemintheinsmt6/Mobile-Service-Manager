// Support for packages still built on `package:flutter/material.dart`
// (dropdown_textfield, omni_datetime_picker, rflutter_alert). Its classes share
// names with material_ui but are different types, so those packages cannot see
// this app's theme, localizations or Material. Remove this file once they have
// moved.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';

/// Hands the app's theme and localizations to old packages. Wraps the whole
/// app, so the dialogs they open are covered too, such as the date picker.
class LegacyPackageBridge extends StatelessWidget {
  const LegacyPackageBridge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inputTheme = Theme.of(context).inputDecorationTheme;
    return MaterialUiCompatibilityBridge(
      // The bridge copies colours and text styles, but not the input theme.
      child: Builder(
        builder: (context) => legacy.Theme(
          data: legacy.Theme.of(context).copyWith(
            inputDecorationTheme: legacy.InputDecorationTheme(
              labelStyle: inputTheme.labelStyle,
              hintStyle: inputTheme.hintStyle,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Hosts an old package's widget. Fixes its "No Material widget found", which
/// a material_ui Scaffold does not satisfy.
class LegacyMaterial extends StatelessWidget {
  const LegacyMaterial({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => legacy.Material(
        type: legacy.MaterialType.transparency,
        child: child,
      );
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

/// Converts a decoration for dropdown_textfield. Copies only the fields this
/// app's dropdowns set; add a field here before using it there.
extension LegacyInputDecoration on InputDecoration {
  legacy.InputDecoration toLegacy() => legacy.InputDecoration(
        hintText: hintText,
        contentPadding: contentPadding,
        isDense: isDense,
        border: _legacyBorder(border),
        enabledBorder: _legacyBorder(enabledBorder),
        focusedBorder: _legacyBorder(focusedBorder),
        errorBorder: _legacyBorder(errorBorder),
      );

  static legacy.InputBorder? _legacyBorder(InputBorder? border) =>
      switch (border) {
        null => null,
        OutlineInputBorder() => legacy.OutlineInputBorder(
            borderSide: border.borderSide,
            borderRadius: border.borderRadius,
          ),
        UnderlineInputBorder() => legacy.UnderlineInputBorder(
            borderSide: border.borderSide,
            borderRadius: border.borderRadius,
          ),
        _ => legacy.InputBorder.none,
      };
}
