import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/press_scale.dart';
import '../controllers/home_controller.dart';
import '../widgets/detail_sheet.dart';
import '../widgets/hero_header.dart';
import '../widgets/station_card.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: controller.refresh,
            color: AppColors.blue,
            backgroundColor: AppColors.surface,
            child: CustomScrollView(
              controller: controller.scroll,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Obx(
                      () => HeroHeader(count: controller.items.length),
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: Obx(() => _offlineStrip())),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(5.5.w, 2.2.h, 5.5.w, 14.h),
                  sliver: Obx(() => _body()),
                ),
              ],
            ),
          ),
          Positioned(right: 5.5.w, bottom: 4.h, child: _fab()),
        ],
      ),
    );
  }

  Widget _body() {
    switch (controller.state.value) {
      case HomeState.loading:
        return SliverGrid(
          gridDelegate: _grid,
          delegate: SliverChildBuilderDelegate(
            (_, __) => const _Skeleton(),
            childCount: 8,
          ),
        );

      case HomeState.empty:
        return const SliverToBoxAdapter(
          child: _Message(
            title: 'Catalog is empty',
            body:
                'The API answered but returned no items. Add a product in the '
                'admin panel, then pull down to refresh.',
          ),
        );

      case HomeState.ready:
        return SliverGrid(
          gridDelegate: _grid,
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              final item = controller.items[i];
              final number = controller.numberFor(i);
              return StationCard(
                item: item,
                index: i,
                number: number,
                onTap: () => DetailSheet.show(
                  item: item,
                  index: i,
                  number: number,
                ),
              );
            },
            childCount: controller.items.length,
          ),
        );
    }
  }

  /// Shown only when the catalog on screen is cached or bundled. Quiet enough
  /// that it does not look broken at the stall, visible enough that nobody
  /// ships an offline build by accident again.
  Widget _offlineStrip() {
    if (!controller.isOffline) return const SizedBox.shrink();

    final busy = controller.reconnecting.value;

    return Padding(
      padding: EdgeInsets.fromLTRB(5.5.w, 2.2.h, 5.5.w, 0),
      child: PressScale(
        onTap: busy ? null : controller.retry,
        scale: 0.985,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6E6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF2DDB4)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 4.6.w,
                height: 4.6.w,
                child: busy
                    ? const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation(Color(0xFF9A6700)),
                      )
                    : Icon(
                        Icons.wifi_off_rounded,
                        size: 13.sp,
                        color: const Color(0xFF9A6700),
                      ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  busy
                      ? 'Connecting…'
                      : 'No connection — showing a saved catalog',
                  style: AppText.cardSub.copyWith(
                    color: const Color(0xFF7A5200),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!busy)
                Text(
                  'RETRY',
                  style: AppText.sectionCaps
                      .copyWith(color: const Color(0xFF9A6700)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  SliverGridDelegate get _grid => SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 1.5.h,
        crossAxisSpacing: 3.w,
        childAspectRatio: 0.74,
      );

  Widget _fab() {
    return Obx(
      () => AnimatedOpacity(
        opacity: controller.showFab.value ? 1 : 0,
        duration: const Duration(milliseconds: 260),
        child: IgnorePointer(
          ignoring: !controller.showFab.value,
          child: PressScale(
            onTap: controller.scrollDown,
            scale: 0.88,
            child: Container(
              width: 12.w,
              height: 12.w,
              decoration: BoxDecoration(
                color: AppColors.ink,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink.withOpacity(0.5),
                    blurRadius: 26,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_downward_rounded,
                size: 17.sp,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatefulWidget {
  const _Skeleton();

  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: AppColors.line),
          gradient: LinearGradient(
            begin: Alignment(-1.6 + _c.value * 3.2, -0.4),
            end: Alignment(-0.6 + _c.value * 3.2, 0.4),
            colors: const [
              AppColors.surface,
              Color(0xFFEEF3FA),
              AppColors.surface,
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFCFDBEE)),
      ),
      child: Column(
        children: [
          Text(title, style: AppText.stateTitle, textAlign: TextAlign.center),
          SizedBox(height: 1.h),
          Text(body, style: AppText.stateBody, textAlign: TextAlign.center),
          SizedBox(height: 2.h),
          Text(AppConstants.eventLine, style: AppText.footnote),
        ],
      ),
    );
  }
}
