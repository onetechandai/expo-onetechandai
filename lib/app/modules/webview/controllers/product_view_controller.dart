import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/vision_app_model.dart';

/// Opens one product inside the app so the visitor stays in OneTech rather
/// than being dropped into Chrome with no way back to the grid.
class ProductViewController extends GetxController {
  late final VisionApp item;
  late final WebViewController web;

  final RxInt progress = 0.obs;
  final RxBool loading = true.obs;
  final RxnString error = RxnString();

  @override
  void onInit() {
    super.onInit();
    item = Get.arguments as VisionApp;

    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.surface)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) => progress.value = p,
          onPageStarted: (_) {
            loading.value = true;
            error.value = null;
          },
          onPageFinished: (_) => loading.value = false,
          onWebResourceError: (e) {
            // Sub-resources fail all the time on venue WiFi; only surface a
            // failure of the main document.
            if (e.isForMainFrame ?? true) {
              loading.value = false;
              error.value = e.description.isEmpty
                  ? 'This page could not be loaded.'
                  : e.description;
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(item.url));
  }

  Future<void> reload() async {
    error.value = null;
    await web.reload();
  }

  Future<void> openExternally() async {
    final uri = Uri.tryParse(item.url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<bool> handleBack() async {
    if (await web.canGoBack()) {
      await web.goBack();
      return false;
    }
    return true;
  }
}
