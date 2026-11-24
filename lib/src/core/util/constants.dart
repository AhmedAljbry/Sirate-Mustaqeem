import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../design/app_design_system.dart';

const String PRAYER_TIMING_URL = 'https://api.aladhan.com/v1/timings/';

const String DATABASE_FILE = 'siratemustaqeem-db.db';

const String PLAY_STORE_URL =
    'https://play.google.com/store/apps/details?id=com.devtechnologies.siratemustaqeem';
const WEBSITE_URL = 'https://talhasultan.dev/';
const EMAIL_URL =
    'mailto:talhasultan.dev@gmail.com?subject=Sirate%20Mustaqeem%20Query';
const MEDIUM_URL = 'https://medium.com/@muhammadtalhasultan';
const YOUTUBE_URL = 'https://www.youtube.com/channel/UC-cBM3nBHd5t6BKKznR3GNg';
const FACEBOOK_URL = 'https://www.facebook.com/groups/218761196363628';
const INSTA_URL = 'https://www.instagram.com/talhasultandev/';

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
