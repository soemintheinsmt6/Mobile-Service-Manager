import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// System fonts may lack Burmese letters. Bundled in pubspec.yaml.
const kFontFamilyFallback = ['NotoSansMyanmar'];

const kRadius = 7.0;
const kCardRadius = 10.0;
const kPagePadding = 20.0;
const kControlHeight = 32.0;
const kTableRowHeight = 42.0;
const kFormRowHeight = 38.0;
const kHeaderHeight = 56.0;

const kSidebarWidth = 204.0;
const kDetailsWidth = 320.0;

/// Below this content width the details cover the table instead of
/// sitting beside it.
const kDetailsBreakpoint = 900.0;

// These leave out the font family, so text uses the system font that
// buildAppTheme picks.
const kDefaultTextStyle = TextStyle(
  fontFamilyFallback: kFontFamilyFallback,
  fontSize: 13,
  letterSpacing: 0,
  color: AppColors.text,
);

const kSectionTextStyle = TextStyle(
  fontFamilyFallback: kFontFamilyFallback,
  fontSize: 15,
  letterSpacing: 0,
  fontWeight: FontWeight.w600,
  color: AppColors.text,
);

const kHeaderTextStyle = TextStyle(
  fontFamilyFallback: kFontFamilyFallback,
  fontSize: 15,
  letterSpacing: 0,
  fontWeight: FontWeight.w700,
  color: AppColors.text,
);

const kCaptionTextStyle = TextStyle(
  fontFamilyFallback: kFontFamilyFallback,
  fontSize: 11,
  letterSpacing: 0,
  fontWeight: FontWeight.w600,
  color: AppColors.textMuted,
);

const kMutedTextStyle = TextStyle(
  fontFamilyFallback: kFontFamilyFallback,
  fontSize: 12,
  letterSpacing: 0,
  color: AppColors.textMuted,
);
