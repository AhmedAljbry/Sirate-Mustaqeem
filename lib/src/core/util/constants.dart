import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../design/app_design_system.dart';

const String PRAYER_TIMING_URL = 'https://api.aladhan.com/v1/timings/';

const String DATABASE_FILE = 'siratemustaqeem-db.db';

const String DEVELOPER_NAME_EN = 'Ahmed Algabri';
const String DEVELOPER_NAME_AR = 'أحمد الجبري';
const String DEVELOPER_GITHUB_URL = 'https://github.com/AhmedAljbry';
const String PROJECT_GITHUB_URL =
    'https://github.com/AhmedAljbry/Sirate-Mustaqeem';
const String PLAY_STORE_URL = PROJECT_GITHUB_URL;
const String WEBSITE_URL = 'https://www.ahmedalgabri.com/';
const String EMAIL_URL = PROJECT_GITHUB_URL;
const String MEDIUM_URL = DEVELOPER_GITHUB_URL;
const String YOUTUBE_URL = DEVELOPER_GITHUB_URL;
const String FACEBOOK_URL = DEVELOPER_GITHUB_URL;
const String INSTA_URL = DEVELOPER_GITHUB_URL;

const Color kLightPrimary = AppColors.primary;
const Color kLightAccent = AppColors.accent;
const Color kLightTextColor = AppColors.lightText;
const Color kLightPlaceholder = AppColors.lightBorder;
const Color kLightPlaceholderText = AppColors.lightSecondaryText;
const Color kLightBg = AppColors.lightBackground;
const Color kLightError = AppColors.lightError;

const Color kDarkPrimary = AppColors.darkPrimary;
const Color kDarkAccent = AppColors.darkAccent;
const Color kDarkTextColor = AppColors.darkText;
const Color kDarkPlaceholder = AppColors.darkBorder;
const Color kDarkPlaceholderText = AppColors.darkSurface;
const Color kDarkBg = AppColors.darkBackground;
const Color kDarkError = AppColors.darkError;

const Duration kAnimationDuration = Duration(milliseconds: 300);
const Curve kAnimationCurve = Curves.easeInOut;
const double kCategoryTileHeight = 58;

EdgeInsets kPagePadding = EdgeInsets.symmetric(horizontal: AppSpacing.page.w);

EdgeInsets kCardPadding = EdgeInsets.symmetric(
  horizontal: 16.w,
  vertical: 16.h,
);

EdgeInsets kInputFieldPadding = EdgeInsets.symmetric(
  horizontal: 16.w,
  vertical: 16.h,
);

BorderRadiusGeometry kCardBorderRadius = BorderRadius.circular(
  AppRadius.card.r,
);

BorderRadius kAppIconBorderRadius = BorderRadius.circular(8.r);

BorderRadiusGeometry kBottomSheetBorderRadius = BorderRadius.only(
  topLeft: Radius.circular(16.r),
  topRight: Radius.circular(16.r),
);
