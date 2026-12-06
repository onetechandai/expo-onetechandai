import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/repositories/vision_repository.dart';
import '../../../routes/app_pages.dart';

/// Owns the splash sequence and warms the catalog while the animation plays,
/// so the grid is already populated the moment home appears.
class SplashController extends GetxController
    with GetTickerProviderStateMixin {
  final VisionRepository _repo = Get.find<VisionRepository>();

  /// Drives the molecule tumble — one continuous rotation, never reversed.
  late final AnimationController tumble = AnimationController(
    vsync: this,
    duration: AppConstants.moleculeTumble,
  );

  /// Vertical bob, and the halo breathe, share this reversing controller.
  late final AnimationController bob = AnimationController(
    vsync: this,
    duration: AppConstants.moleculeBob,
  );

  late final AnimationController haloPulse = AnimationController(
    vsync: this,
    duration: AppConstants.halo,
  );

  late final AnimationController ringInner = AnimationController(
    vsync: this,
    duration: AppConstants.ringInner,
  );

  late final AnimationController ringOuter = AnimationController(
    vsync: this,
    duration: AppConstants.ringOuter,
  );

  late final AnimationController shimmer = AnimationController(
    vsync: this,
    duration: AppConstants.shimmer,
  );

  /// Entrance for the wordmark and the loader, staggered by their own delays.
  late final AnimationController entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );

  late final Animation<double> bobOffset = Tween<double>(begin: 0, end: -13)
      .animate(CurvedAnimation(parent: bob, curve: Curves.easeInOut));

  late final Animation<double> haloScale = Tween<double>(begin: 0.90, end: 1.12)
      .animate(CurvedAnimation(parent: haloPulse, curve: Curves.easeInOut));

  Animation<double> fadeIn(double startMs, double endMs) => CurvedAnimation(
        parent: entrance,
        curve: Interval(startMs / 2000, endMs / 2000, curve: Curves.easeOutCubic),
      );

  CatalogResult? warmed;

  @override
  void onInit() {
    super.onInit();
    tumble.repeat();
    bob.repeat(reverse: true);
    haloPulse.repeat(reverse: true);
    ringInner.repeat();
    ringOuter.repeat();
    shimmer.repeat();
    entrance.forward();

    _run();
  }

  Future<void> _run() async {
    // Fetch and hold run together; whichever takes longer decides when we move.
    final results = await Future.wait([
      _warmCatalog(),
      Future.delayed(AppConstants.splashHold),
    ]);
    warmed = results.first as CatalogResult?;

    if (!isClosed) {
      Get.offNamed(Routes.home, arguments: warmed);
    }
  }

  Future<CatalogResult?> _warmCatalog() async {
    try {
      return await _repo.fetchCatalog();
    } catch (_) {
      // Home will retry and fall back on its own; never block the splash.
      return null;
    }
  }

  @override
  void onClose() {
    tumble.dispose();
    bob.dispose();
    haloPulse.dispose();
    ringInner.dispose();
    ringOuter.dispose();
    shimmer.dispose();
    entrance.dispose();
    super.onClose();
  }
}
