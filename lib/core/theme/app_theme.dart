import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/constants.dart';

ThemeData buildAppTheme() {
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
  final buttonText = kDefaultTextStyle.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );
  const buttonPadding = EdgeInsets.symmetric(horizontal: 16);
  const buttonSize = Size(0, 40);

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: kFontFamily,
    fontFamilyFallback: kFontFamilyFallback,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
      backgroundColor: AppColors.surface,
      titleTextStyle: kSectionTextStyle,
      contentTextStyle: kBodyTextStyle,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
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
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: buttonText,
        foregroundColor: AppColors.textMuted,
        selectedForegroundColor: AppColors.primary,
        selectedBackgroundColor: AppColors.primarySoft,
        side: const BorderSide(color: AppColors.inputBorder),
      ),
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
