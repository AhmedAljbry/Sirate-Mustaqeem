import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sirat_e_mustaqeem/src/core/util/svg_color_filter.dart';

import '../../../core/util/controller/url_launcher_controller.dart';
import '../model/social_media.dart';

class SocialMediaButton extends StatelessWidget {
  const SocialMediaButton(this.socialMedia);

  final SocialMedia socialMedia;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await launchURL(socialMedia.url);
      },
      child: Row(
        children: [
          SvgPicture.asset(
            socialMedia.imagePath,
            width: 16.w,
            colorFilter: svgColorFilter(Theme.of(context).primaryColor),
          ),
          SizedBox(width: 8.w),
          LocalizedText(
            socialMedia.name,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
