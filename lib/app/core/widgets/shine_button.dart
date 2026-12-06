import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'press_scale.dart';
class ShineButton extends StatefulWidget {
  const ShineButton({
    super.key,
    required this.label,
    required this.gradient,
    required this.glowColor,
    this.onTap,
    this.expand = false,
    this.icon = Icons.arrow_forward_rounded,
    this.animate = true,
  });

  final String label;
  final Gradient gradient;
  final Color glowColor;
  final VoidCallback? onTap;
  final bool expand;
  final IconData icon;
  final bool animate;

  @override
  State<ShineButton> createState() => _ShineButtonState();
}

class _ShineButtonState extends State<ShineButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppConstants.buttonShine,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            widget.label,
            style: AppText.button,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(width: 1.8.w),
        Icon(widget.icon, size: 13.sp, color: Colors.white),
      ],
    );

    final pill = Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.expand ? 4.w : 4.2.w,
        vertical: widget.expand ? 1.8.h : 1.15.h,
      ),
      decoration: BoxDecoration(
        gradient: widget.gradient,
        borderRadius: BorderRadius.circular(999),
        boxShadow: AppColors.glow(widget.glowColor),
      ),
      child: content,
    );

    if (!widget.animate) return _tappable(pill);

    return _tappable(AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        // Hold off-screen for the first ~62% of the cycle, then sweep.
        final t = _c.value;
        final p = t < 0.62 ? -1.6 : ((t - 0.62) / 0.38) * 3.2 - 1.6;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment(p - 0.6, -1),
            end: Alignment(p + 0.6, 1),
            colors: [
              Colors.white.withOpacity(0.0),
              Colors.white.withOpacity(0.45),
              Colors.white.withOpacity(0.0),
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(rect),
          child: child,
        );
      },
      child: pill,
    ));
  }

  /// The pill is only ever a decoration; this is what makes it a button.
  /// Wrapping here rather than at each call site means no caller can forget.
  Widget _tappable(Widget child) => PressScale(
        onTap: widget.onTap,
        scale: 0.96,
        child: child,
      );
}
