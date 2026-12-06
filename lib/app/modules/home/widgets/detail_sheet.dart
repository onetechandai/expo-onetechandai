import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import '../../../core/constants/station_palette.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/press_scale.dart';
import '../../../data/models/vision_app_model.dart';
import '../../../data/repositories/vision_repository.dart';
import '../controllers/home_controller.dart';
import 'station_card.dart';

/// Bottom sheet for one station. Opened with the object already in memory —
/// the list response carries every field, so there is no second network call
/// and no spinner between the tap and the content.
class DetailSheet extends StatelessWidget {
  const DetailSheet({
    super.key,
    required this.item,
    required this.index,
    required this.number,
  });

  final VisionApp item;
  final int index;
  final String number;

  static Future<void> show({
    required VisionApp item,
    required int index,
    required String number,
  }) {
    return Get.bottomSheet(
      DetailSheet(item: item, index: index, number: number),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.ink.withOpacity(0.55),
      enterBottomSheetDuration: const Duration(milliseconds: 380),
      exitBottomSheetDuration: const Duration(milliseconds: 260),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = StationPalette.at(index);
    final controller = Get.find<HomeController>();

    return Container(
      constraints: BoxConstraints(maxHeight: 86.h),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tinted head
            Container(
              width: double.infinity,
              decoration: BoxDecoration(gradient: c.card),
              padding: EdgeInsets.fromLTRB(5.5.w, 1.6.h, 5.5.w, 2.6.h),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      width: 11.w,
                      height: 5,
                      decoration: BoxDecoration(
                        color: AppColors.ink.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  SizedBox(height: 2.2.h),
                  Row(
                    children: [
                      StationArtwork(item: item, index: index, size: 15.w),
                      SizedBox(width: 3.6.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'STATION $number',
                              style: AppText.stationLabel(c.accent),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(item.product, style: AppText.sheetTitle),
                          ],
                        ),
                      ),
                      PressScale(
                        onTap: () => Get.back<void>(),
                        scale: 0.86,
                        child: Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.85),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 14.sp,
                            color: AppColors.ink2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.fromLTRB(5.5.w, 2.2.h, 5.5.w, 3.5.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${item.title}. ',
                          style: AppText.sheetLead(c.deep),
                        ),
                        TextSpan(
                          text: item.description,
                          style: AppText.sheetBody,
                        ),
                      ],
                    ),
                  ),
                  if (item.points.isNotEmpty) ...[
                    SizedBox(height: 2.2.h),
                    ...item.points.map((p) => _Point(text: p, colors: c)),
                  ],
                  if (item.hasCredentials) ...[
                    SizedBox(height: 2.2.h),
                    _Credentials(item: item, controller: controller),
                  ],
                  SizedBox(height: 2.6.h),
                  Obx(() {
                    // Read both observables first, on every build. When the
                    // item has a link, labelFor() returns before touching
                    // them — and GetX throws on an Obx that reads nothing.
                    final busy = controller.reconnecting.value;
                    final source = controller.source.value;
                    assert(busy == busy && source == source);

                    return _SheetCta(
                      label: controller.labelFor(item),
                      icon: controller.iconFor(item),
                      gradient: c.button,
                      glow: c.accent,
                      onTap: () {
                        // Offline: stay on the sheet and retry, so the visitor
                        // sees the result rather than being dropped back to
                        // the grid with nothing changed.
                        if (item.hasUrl) Get.back<void>();
                        controller.openProduct(item);
                      },
                    );
                  }),
                  Obx(
                    () => (controller.source.value != CatalogSource.live &&
                            !item.hasUrl)
                        ? Padding(
                            padding: EdgeInsets.only(top: 1.2.h),
                            child: Text(
                              'Showing a saved copy of the catalog. '
                              'Product links need a connection.',
                              textAlign: TextAlign.center,
                              style: AppText.footnote,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.text, required this.colors});

  final String text;
  final StationColors colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 5.w,
            height: 5.w,
            margin: EdgeInsets.only(top: 0.2.h),
            decoration: BoxDecoration(
              color: colors.tint,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.check_rounded, size: 11.sp, color: colors.accent),
          ),
          SizedBox(width: 2.6.w),
          Expanded(child: Text(text, style: AppText.listItem)),
        ],
      ),
    );
  }
}

/// Tap any value to copy it. Visitors mistype `learn26` on a phone keyboard,
/// and a wrong password at the stall reads as a broken demo.
class _Credentials extends StatelessWidget {
  const _Credentials({required this.item, required this.controller});

  final VisionApp item;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.7.h),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('DEMO LOGIN FOR THIS STATION', style: AppText.sectionCaps),
          SizedBox(height: 1.2.h),
          if (item.username.isNotEmpty)
            _Row(
              label: 'Username',
              value: item.username,
              onCopy: () => controller.copy(item.username, 'Username'),
            ),
          if (item.password.isNotEmpty)
            _Row(
              label: 'Password',
              value: item.password,
              onCopy: () => controller.copy(item.password, 'Password'),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final String label;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onCopy,
      scale: 0.98,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 0.7.h),
        child: Row(
          children: [
            Text(label, style: AppText.credLabel),
            const Spacer(),
            Text(value, style: AppText.credValue),
            SizedBox(width: 2.w),
            Icon(Icons.copy_rounded, size: 12.sp, color: AppColors.ink3),
          ],
        ),
      ),
    );
  }
}

/// The sheet's primary action.
///
/// Deliberately plain: a fixed height, a gradient fill and no shader effects.
/// The grid's Try Now pills carry the shine; a full-width CTA that must stay
/// readable in every state is not the place to risk a paint quirk.
class _SheetCta extends StatelessWidget {
  const _SheetCta({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.glow,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Gradient gradient;
  final Color glow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scale: 0.97,
      child: Container(
        width: double.infinity,
        height: 7.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: glow.withOpacity(0.34),
              blurRadius: 18,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.button.copyWith(fontSize: 12.sp),
              ),
            ),
            SizedBox(width: 2.4.w),
            Icon(icon, size: 15.sp, color: Colors.white),
          ],
        ),
      ),
    );
  }
}