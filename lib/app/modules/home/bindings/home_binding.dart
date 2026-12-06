import 'package:get/get.dart';

import '../../../data/repositories/vision_repository.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Put the repository if the splash was skipped (deep link, hot restart).
    if (!Get.isRegistered<VisionRepository>()) {
      Get.put<VisionRepository>(VisionRepository(), permanent: true);
    }
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
