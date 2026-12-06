import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Same swoosh as the home hero, minus the buildings, in the same
          // position — so the cross-fade to home leaves it sitting still.
          Positioned(
            top: 0,
            right: -4.w,
            child: SvgPicture.asset(
              AppAssets.swooshPlain,
              width: 60.w,
              height: 36.h,
              fit: BoxFit.cover,
              alignment: Alignment.topRight,
            ),
          ),

          // Soft echo, bottom-left, to balance a tall screen.
          Positioned(
            bottom: 0,
            left: -10.w,
            child: Transform.rotate(
              angle: 3.14159,
              child: SvgPicture.asset(
                AppAssets.echo,
                width: 56.w,
                height: 29.h,
                fit: BoxFit.cover,
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Stage(controller: controller),
                SizedBox(height: 5.5.h),
                _Wordmark(controller: controller),
              ],
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 11.h,
            child: _Loader(controller: controller),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 4.h,
            child: FadeTransition(
              opacity: controller.fadeIn(1300, 2000),
              // child: Text(
              //   AppConstants.eventLine,
              //   textAlign: TextAlign.center,
              //   style: AppText.footnote,
              // ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The halo, the two orbit rings and the molecule itself.
class _Stage extends StatelessWidget {
  const _Stage({required this.controller});

  final SplashController controller;

  @override
  Widget build(BuildContext context) {
    final size = 62.w;

    return SizedBox(
      width: 90.w,
      height: 90.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Halo — breathes in and out behind everything.
          ScaleTransition(
            scale: controller.haloScale,
            child: Container(
              width: 88.w,
              height: 88.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.blue.withOpacity(0.16),
                    const Color(0xFF7C3AED).withOpacity(0.09),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.40, 0.68],
                ),
              ),
            ),
          ),

          // Inner ring, clockwise.
          RotationTransition(
            turns: controller.ringInner,
            child: Container(
              width: 65.w,
              height: 65.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.blue.withOpacity(0.16),
                ),
              ),
            ),
          ),

          // Outer ring, counter-clockwise.
          RotationTransition(
            turns: Tween<double>(begin: 1, end: 0).animate(controller.ringOuter),
            child: Container(
              width: 79.w,
              height: 79.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF7C3AED).withOpacity(0.14),
                ),
              ),
            ),
          ),

          // The one animated element: tumble + bob.
          AnimatedBuilder(
            animation: controller.bobOffset,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, controller.bobOffset.value),
              child: child,
            ),
            child: RotationTransition(
              turns: controller.tumble,
              child: SvgPicture.asset(
                AppAssets.molecule,
                width: size,
                height: size,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.controller});

  final SplashController controller;

  @override
  Widget build(BuildContext context) {
    final fade = controller.fadeIn(450, 1350);

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.22),
          end: Offset.zero,
        ).animate(fade),
        child: Column(
          children: [
            Text(AppConstants.appName, style: AppText.splashWordmark),
            SizedBox(height: 1.7.h),
            Container(
              width: 14.w,
              height: 5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(
                  colors: [AppColors.blue, AppColors.blueSoft],
                ),
              ),
            ),
            SizedBox(height: 1.5.h),
            Text(
              AppConstants.tagline.toUpperCase(),
              style: AppText.splashTagline,
            ),
          ],
        ),
      ),
    );
  }
}

class _Loader extends StatelessWidget {
  const _Loader({required this.controller});

  final SplashController controller;

  @override
  Widget build(BuildContext context) {
    final fade = controller.fadeIn(1000, 1800);

    return FadeTransition(
      opacity: fade,
      child: Column(
        children: [
          SizedBox(
            width: 38.w,
            height: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Stack(
                children: [
                  Container(color: AppColors.track),
                  AnimatedBuilder(
                    animation: controller.shimmer,
                    builder: (context, _) {
                      return Align(
                        alignment: Alignment(
                          -1.6 + controller.shimmer.value * 3.2,
                          0,
                        ),
                        child: FractionallySizedBox(
                          widthFactor: 0.44,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  AppColors.blueSoft,
                                  AppColors.blue,
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 1.6.h),
          Text('LOADING EXPERIENCES', style: AppText.sectionCaps),
        ],
      ),
    );
  }
}
