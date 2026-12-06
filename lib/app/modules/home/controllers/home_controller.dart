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

  /// Non-null when the catalog came from cache or the bundled set.
  final RxnString notice = RxnString();

  final ScrollController scroll = ScrollController();
  final RxBool showFab = true.obs;

  @override
  void onInit() {
    super.onInit();
    scroll.addListener(_onScroll);

    // The splash already fetched; use that rather than hitting the network
    // a second time on the first frame.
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

  void _apply(CatalogResult result) {
    // Never re-sort: the API already returns admin drag-and-drop order.
    items.assignAll(result.items);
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

  /// Opens the product. Prefers the in-app WebView so the visitor stays inside
  /// the app; falls back to the system browser if the WebView cannot start.
  Future<void> openProduct(VisionApp item) async {
    if (!item.hasUrl) {
      Get.snackbar(
        'No link yet',
        'This product has no address set in admin.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
      return;
    }
    Get.toNamed(Routes.productView, arguments: item);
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
