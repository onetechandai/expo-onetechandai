import 'package:get/get.dart';

import '../../../data/repositories/vision_repository.dart';
import '../controllers/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    // Repository is permanent: the home screen reuses the same instance, so
    // the catalog fetched during the splash hold is already in memory.
    Get.put<VisionRepository>(VisionRepository(), permanent: true);
    Get.lazyPut<SplashController>(() => SplashController());
  }
}
