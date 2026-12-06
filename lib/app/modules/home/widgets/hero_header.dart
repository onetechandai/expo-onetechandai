import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sizer/sizer.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
class HeroHeader extends StatelessWidget {
  const HeroHeader({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: -4.w,
            child: SvgPicture.asset(
              AppAssets.swoosh,
              width: 60.w,
              height: 32.h,
              fit: BoxFit.cover,
              alignment: Alignment.topRight,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              width: 62.w,
              height: 32.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.surface,
                    AppColors.surface.withOpacity(0.92),
                    AppColors.surface.withOpacity(0.0),
                  ],
                  stops: const [0.58, 0.82, 1.0],
                ),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(5.5.w, 0, 5.5.w, 3.2.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 1.8.h),
                const _Brand(),
                SizedBox(height: 3.4.h),
                SizedBox(
                  width: 60.w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppConstants.welcome, style: AppText.heroWelcome),
                      Text(AppConstants.appName, style: AppText.heroBrand),
                      SizedBox(height: 1.8.h),
                      Text(
                        AppConstants.exploreLine(count),
                        style: AppText.heroAccent,
                      ),
                      SizedBox(height: 0.6.h),
                      Text(AppConstants.chooseLine, style: AppText.heroSub),
                      SizedBox(height: 1.8.h),
                      Container(
                        width: 15.w,
                        height: 5,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: const LinearGradient(
                            colors: [AppColors.blue, AppColors.blueSoft],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            AppAssets.logo,
            width: 10.w,
            height: 10.w,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
          ),
        ),
        SizedBox(width: 2.6.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConstants.appName,
              style: AppText.heroWelcome.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              AppConstants.tagline,
              style: AppText.footnote.copyWith(color: AppColors.ink3),
            ),
          ],
        ),
      ],
    );
  }
}
