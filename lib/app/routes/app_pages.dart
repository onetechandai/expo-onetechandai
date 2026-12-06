import 'package:get/get.dart';

import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/webview/bindings/product_view_binding.dart';
import '../modules/webview/views/product_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const String initial = Routes.splash;

  static final List<GetPage> pages = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      // Cross-fade from the splash: the blue swoosh sits in the same place on
      // both screens, so it appears to hold still while the rest changes.
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 520),
    ),
    GetPage(
      name: Routes.productView,
      page: () => const ProductView(),
      binding: ProductViewBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 320),
    ),
  ];
}
