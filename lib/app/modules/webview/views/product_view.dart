import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/constants/station_palette.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/press_scale.dart';
import '../../../core/widgets/shine_button.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/product_view_controller.dart';

class ProductView extends GetView<ProductViewController> {
  const ProductView({super.key});

  @override
  Widget build(BuildContext context) {
    final home = Get.find<HomeController>();
    final index = home.items.indexWhere((e) => e.id == controller.item.id);
    final c = StationPalette.at(index < 0 ? 0 : index);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        if (await controller.handleBack()) Get.back<void>();
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              _Bar(colors: c),
              Obx(
                () => SizedBox(
                  height: 2.5,
                  child: controller.loading.value
                      ? LinearProgressIndicator(
                          value: controller.progress.value / 100,
                          backgroundColor: AppColors.track,
                          valueColor: AlwaysStoppedAnimation(c.accent),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              Expanded(
                child: Obx(
                  () => controller.error.value != null
                      ? _Error(colors: c, message: controller.error.value!)
                      : WebViewWidget(controller: controller.web),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bar extends GetView<ProductViewController> {
  const _Bar({required this.colors});

  final StationColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(3.w, 1.2.h, 3.w, 1.2.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          PressScale(
            onTap: () async {
              if (await controller.handleBack()) Get.back<void>();
            },
            scale: 0.88,
            child: Container(
              width: 10.w,
              height: 10.w,
              decoration: BoxDecoration(
                color: colors.tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                size: 16.sp,
                color: colors.deep,
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.item.product,
                  style: AppText.cardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  Uri.tryParse(controller.item.url)?.host ?? '',
                  style: AppText.footnote,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          PressScale(
            onTap: controller.openExternally,
            scale: 0.88,
            child: Padding(
              padding: EdgeInsets.all(2.w),
              child: Icon(
                Icons.open_in_new_rounded,
                size: 16.sp,
                color: AppColors.ink3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Error extends GetView<ProductViewController> {
  const _Error({required this.colors, required this.message});

  final StationColors colors;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 9.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18.w,
              height: 18.w,
              decoration: BoxDecoration(
                color: colors.tint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 26.sp,
                color: colors.accent,
              ),
            ),
            SizedBox(height: 2.6.h),
            Text(
              'This station did not load',
              style: AppText.stateTitle,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 1.h),
            Text(
              message,
              style: AppText.stateBody,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),
            ShineButton(
              label: 'Try again',
              gradient: colors.button,
              glowColor: colors.accent,
              icon: Icons.refresh_rounded,
              onTap: controller.reload,
            ),
          ],
        ),
      ),
    );
  }
}
