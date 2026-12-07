import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/vision_app_model.dart';
import '../../../data/repositories/vision_repository.dart';
import '../../../routes/app_pages.dart';

enum HomeState { loading, ready, empty }

class HomeController extends GetxController {
  final VisionRepository _repo = Get.find<VisionRepository>();

  final RxList<VisionApp> items = <VisionApp>[].obs;
  final Rx<HomeState> state = HomeState.loading.obs;
  final Rx<CatalogSource> source = CatalogSource.bundled.obs;
  final RxBool reconnecting = false.obs;
  final RxnString notice = RxnString();

  final ScrollController scroll = ScrollController();
  final RxBool showFab = true.obs;

  bool get isOffline => source.value != CatalogSource.live;

  @override
  void onInit() {
    super.onInit();
    scroll.addListener(_onScroll);

    final warmed = Get.arguments;
    if (warmed is CatalogResult) {
      _apply(warmed);
    } else {
      load();
    }
  }

  Future<void> load() async {
    state.value = HomeState.loading;
    _apply(await _repo.fetchCatalog());
  }

  /// Pull to refresh. Keeps whatever is on screen if the call fails.
  Future<void> refresh() async {
    final result = await _repo.fetchCatalog();
    if (result.items.isNotEmpty) _apply(result);
  }

  /// Manual retry from the offline strip or a disabled Try Now button.
  Future<void> retry() async {
    if (reconnecting.value) return;
    reconnecting.value = true;
    try {
      final result = await _repo.fetchCatalog();
      _apply(result);
      if (result.source == CatalogSource.live) {
        Get.snackbar(
          'Back online',
          'Catalog updated.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          duration: const Duration(milliseconds: 1600),
        );
      } else {
        Get.snackbar(
          'Still offline',
          'Check your internet connection and try again.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 3),
        );
      }
    } finally {
      reconnecting.value = false;
    }
  }

  void _apply(CatalogResult result) {
    // Never re-sort: the API already returns admin drag-and-drop order.
    items.assignAll(result.items);
    source.value = result.source;
    notice.value = result.warning;
    state.value = result.items.isEmpty ? HomeState.empty : HomeState.ready;
  }

  void _onScroll() {
    if (!scroll.hasClients) return;
    final atEnd = scroll.offset >= scroll.position.maxScrollExtent - 60;
    if (showFab.value == atEnd) showFab.value = !atEnd;
  }

  void scrollDown() {
    if (!scroll.hasClients) return;
    final target = (scroll.offset + Get.height * 0.72)
        .clamp(0.0, scroll.position.maxScrollExtent);
    scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  /// What the Try Now button should say for a given product.
  ///
  /// A missing link means two different things, and telling a visitor the
  /// wrong one wastes their time: offline, the link exists but we cannot see
  /// it; online, admin genuinely has not set one.
  String labelFor(VisionApp item) {
    if (item.hasUrl) return 'Start the walkthrough';
    if (reconnecting.value) return 'Connecting…';
    if (isOffline) return 'Check your connection';
    return 'Link not set yet';
  }

  IconData iconFor(VisionApp item) {
    if (item.hasUrl) return Icons.arrow_forward_rounded;
    if (reconnecting.value) return Icons.sync_rounded;
    if (isOffline) return Icons.wifi_off_rounded;
    return Icons.info_outline_rounded;
  }

  /// Opens the product, or retries the connection when that is the real
  /// problem. Never leaves a tap with nothing happening.
  Future<void> openProduct(VisionApp item) async {
    if (item.hasUrl) {
      if (kIsWeb) {
        // The in-app WebView has no web implementation, and a browser is
        // already a browser: open the product in a new tab so the catalog
        // stays open behind it. Called synchronously from the tap, so mobile
        // browsers treat it as user-initiated and do not block it.
        await launchUrl(Uri.parse(item.url), webOnlyWindowName: '_blank');
        return;
      }
      Get.toNamed(Routes.productView, arguments: item);
      return;
    }

    if (isOffline) {
      await retry();
      return;
    }

    Get.snackbar(
      'No link yet',
      'This product has no address set in the admin panel.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  Future<void> openExternally(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Tap-to-copy on the demo credentials. Typing `learn26` on a phone keyboard
  /// at a noisy stall is where visitors give up.
  Future<void> copy(String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    Get.snackbar(
      'Copied',
      '$label copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(milliseconds: 1400),
    );
  }

  String numberFor(int index) => (index + 1).toString().padLeft(2, '0');

  Duration staggerFor(int index) => AppConstants.cardStagger * index;

  @override
  void onClose() {
    scroll.removeListener(_onScroll);
    scroll.dispose();
    super.onClose();
  }
}