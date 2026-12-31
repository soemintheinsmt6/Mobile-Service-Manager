import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/constants.dart';

ThemeData buildAppTheme() {
  // San Francisco on macOS, Segoe UI on Windows.
  final fontFamily = Typography.material2021(platform: defaultTargetPlatform)
      .black
      .bodyMedium!
      .fontFamily;

  // Buttons and dialogs replace the inherited style instead of merging with
  // it, so theirs must name the font.
  TextStyle withFont(TextStyle style) => style.copyWith(fontFamily: fontFamily);

  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    error: AppColors.danger,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textMuted,
    outline: AppColors.inputBorder,
    outlineVariant: AppColors.border,
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(kRadius),
  );
  final buttonText =
      withFont(kDefaultTextStyle.copyWith(fontWeight: FontWeight.w500));
  const buttonPadding = EdgeInsets.symmetric(horizontal: 14);
  const buttonSize = Size(0, kControlHeight);

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: fontFamily,
    fontFamilyFallback: kFontFamilyFallback,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: AppColors.hover,
    scaffoldBackgroundColor: AppColors.background,
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kCardRadius),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.background,
      titleTextStyle: withFont(kSectionTextStyle),
      contentTextStyle: withFont(kDefaultTextStyle),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
        foregroundColor: AppColors.text,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.inputBorder),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(kControlHeight),
        padding: EdgeInsets.zero,
        iconSize: 18,
        shape: buttonShape,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        // It is 40 high at standard density and ignores minimumSize. Each step
        // of density is 4 pixels, so this makes it kControlHeight.
        visualDensity: const VisualDensity(vertical: (kControlHeight - 40) / 4),
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
        foregroundColor: AppColors.text,
        selectedForegroundColor: Colors.white,
        selectedBackgroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.inputBorder),
      ),
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: MenuItemButton.styleFrom(
        minimumSize: const Size(0, 34),
        textStyle: buttonText,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: const BorderSide(color: AppColors.grey, width: 1.2),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 400),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      labelStyle: TextStyle(color: AppColors.text),
      hintStyle: TextStyle(color: AppColors.hintColor),
    ),
  );
}
