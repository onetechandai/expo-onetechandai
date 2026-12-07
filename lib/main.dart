import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'app/core/constants/app_constants.dart';
import 'app/core/theme/app_theme.dart';
import 'app/routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    // Portrait only — the layout is a two-column phone grid by design.
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setSystemUIOverlayStyle(AppTheme.overlay);
  }

  runApp(kIsWeb ? const _WebPhoneFrame(child: OneTechApp()) : const OneTechApp());
}

class OneTechApp extends StatelessWidget {
  const OneTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return GetMaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          themeMode: ThemeMode.light,
          initialRoute: AppPages.initial,
          getPages: AppPages.pages,
          defaultTransition: Transition.fadeIn,
          // Lock text scale: the design relies on sp sizing already, and a
          // device set to 200% font would break the two-column grid.
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: 0.9,
            maxScaleFactor: 1.15,
            child: child!,
          ),
        );
      },
    );
  }
}
class _WebPhoneFrame extends StatelessWidget {
  const _WebPhoneFrame({required this.child});

  final Widget child;

  static const double _maxWidth = 440;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFE6ECF5),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: LayoutBuilder(
            builder: (context, box) {
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(size: Size(box.maxWidth, box.maxHeight)),
                child: ClipRect(child: child),
              );
            },
          ),
        ),
      ),
    );
  }
}