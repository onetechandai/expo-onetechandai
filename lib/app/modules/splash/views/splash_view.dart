import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controllers/splash_controller.dart';

/// Every size on the splash is worked out from the space actually available
/// (inside the safe area — notch, status bar, home indicator excluded), the
/// same way on iPhone, Android, tablets and the web. Designed at 402 x 874
/// (iPhone 16 Pro) and scaled from there, so short screens shrink the molecule
/// instead of letting the texts run into each other.
class _SplashMetrics {
  _SplashMetrics(this.w, this.h)
      : scale = math.min(w / 402, h / 800).clamp(0.78, 1.15).toDouble(),
        stage = math.min(w * 0.86, h * 0.44);

  final double w;
  final double h;
  final double scale;
  final double stage; // halo / rings / molecule box

  double get molecule => stage * 0.69;
  double get halo => stage * 0.98;
  double get ringInner => stage * 0.72;
  double get ringOuter => stage * 0.88;

  double get wordmark => 34 * scale;
  double get wordmarkSpacing => -0.6 * scale;
  double get tagline => 11.5 * scale;
  double get taglineSpacing => 3.2 * scale;
  double get loaderText => 10.5 * scale;
  double get loaderSpacing => 2.4 * scale;

  double get gapStageToWord => 28 * scale;
  double get gapWordToBar => 14 * scale;
  double get gapBarToTagline => 12 * scale;
  double get loaderWidth => math.min(w * 0.38, 170);
  double get bottomPad => 36 * scale;
}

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

          // Content: one column, top to bottom — nothing can overlap.
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final m = _SplashMetrics(c.maxWidth, c.maxHeight);
                return SizedBox(
                  width: c.maxWidth,
                  height: c.maxHeight,
                  child: Column(
                    children: [
                      const Spacer(flex: 5),
                      _Stage(controller: controller, m: m),
                      SizedBox(height: m.gapStageToWord),
                      _Wordmark(controller: controller, m: m),
                      const Spacer(flex: 4),
                      _Loader(controller: controller, m: m),
                      SizedBox(height: m.bottomPad),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The halo, the two orbit rings and the molecule itself.
class _Stage extends StatelessWidget {
  const _Stage({required this.controller, required this.m});

  final SplashController controller;
  final _SplashMetrics m;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: m.stage,
      height: m.stage,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Halo — breathes in and out behind everything.
          ScaleTransition(
            scale: controller.haloScale,
            child: Container(
              width: m.halo,
              height: m.halo,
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
              width: m.ringInner,
              height: m.ringInner,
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
              width: m.ringOuter,
              height: m.ringOuter,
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
                width: m.molecule,
                height: m.molecule,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.controller, required this.m});

  final SplashController controller;
  final _SplashMetrics m;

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
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConstants.appName,
              textAlign: TextAlign.center,
              style: AppText.splashWordmark.copyWith(
                fontSize: m.wordmark,
                letterSpacing: m.wordmarkSpacing,
                height: 1.1,
              ),
            ),
            SizedBox(height: m.gapWordToBar),
            Container(
              width: 56 * m.scale,
              height: 5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(
                  colors: [AppColors.blue, AppColors.blueSoft],
                ),
              ),
            ),
            SizedBox(height: m.gapBarToTagline),
            Text(
              AppConstants.tagline.toUpperCase(),
              textAlign: TextAlign.center,
              style: AppText.splashTagline.copyWith(
                fontSize: m.tagline,
                letterSpacing: m.taglineSpacing,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Loader extends StatelessWidget {
  const _Loader({required this.controller, required this.m});

  final SplashController controller;
  final _SplashMetrics m;

  @override
  Widget build(BuildContext context) {
    final fade = controller.fadeIn(1000, 1800);

    return FadeTransition(
      opacity: fade,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: m.loaderWidth,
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
          SizedBox(height: 12 * m.scale),
          Text(
            'LOADING EXPERIENCES',
            textAlign: TextAlign.center,
            style: AppText.sectionCaps.copyWith(
              fontSize: m.loaderText,
              letterSpacing: m.loaderSpacing,
            ),
          ),
        ],
      ),
    );
  }
}