import 'package:flutter/material.dart';

/// One colour identity per station, applied to the number badge, card tint,
/// illustration and Try Now button. Position in the API `items` array decides
/// which pair a product gets, so reordering in admin recolours automatically.
///
/// Every [accent] passes WCAG AA (4.5:1) on white.
class StationColors {
  const StationColors(this.accent, this.deep, this.tint);

  final Color accent;
  final Color deep;
  final Color tint;

  LinearGradient get button => LinearGradient(
        colors: [accent, deep],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  LinearGradient get card => LinearGradient(
        colors: [tint, Colors.white],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.74],
      );
}

class StationPalette {
  StationPalette._();

  static const List<StationColors> all = [
    StationColors(Color(0xFF2563EB), Color(0xFF143E8F), Color(0xFFE8F1FE)),
    StationColors(Color(0xFF7C3AED), Color(0xFF4A1D96), Color(0xFFF2EBFE)),
    StationColors(Color(0xFF15803D), Color(0xFF0B4F26), Color(0xFFE7F6EC)),
    StationColors(Color(0xFFC2570C), Color(0xFF7C3406), Color(0xFFFDF0E3)),
    StationColors(Color(0xFFBE1D62), Color(0xFF7E0F3F), Color(0xFFFDEBF3)),
    StationColors(Color(0xFF0E7490), Color(0xFF06566B), Color(0xFFE4F4F9)),
    StationColors(Color(0xFF4F46E5), Color(0xFF2E2799), Color(0xFFECECFE)),
    StationColors(Color(0xFFA16207), Color(0xFF6B4204), Color(0xFFFAF3E0)),
  ];

  static StationColors at(int index) => all[index % all.length];
}
