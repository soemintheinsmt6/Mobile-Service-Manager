import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Bundled in pubspec.yaml, so text looks the same offline.
const kFontFamily = 'Montserrat';

/// Montserrat has no Burmese letters.
const kFontFamilyFallback = ['NotoSansMyanmar'];

const kRadius = 8.0;
const kCardRadius = 12.0;
const kPagePadding = 20.0;

/// Below this content width the entry form opens as a dialog.
const kSidePanelBreakpoint = 1000.0;
const kSidePanelWidth = 320.0;

const kDefaultTextStyle = TextStyle(
  fontFamily: kFontFamily,
  fontFamilyFallback: kFontFamilyFallback,
  fontSize: 12,
  color: AppColors.text,
);

const kBodyTextStyle = TextStyle(
  fontFamily: kFontFamily,
  fontFamilyFallback: kFontFamilyFallback,
  fontSize: 14,
  color: AppColors.text,
);

const kSectionTextStyle = TextStyle(
  fontFamily: kFontFamily,
  fontFamilyFallback: kFontFamilyFallback,
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: AppColors.text,
);

const kHeaderTextStyle = TextStyle(
  fontFamily: kFontFamily,
  fontFamilyFallback: kFontFamilyFallback,
  fontSize: 20,
  fontWeight: FontWeight.bold,
  color: AppColors.text,
);

final titleTextStyle = kDefaultTextStyle.copyWith(
  fontWeight: FontWeight.w500,
  color: AppColors.textMuted,
);
