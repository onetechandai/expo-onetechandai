import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sizer/sizer.dart';

import '../../../config/logo_overrides.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/station_palette.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/press_scale.dart';
import '../../../core/widgets/shine_button.dart';
import '../../../data/models/vision_app_model.dart';

/// One station in the grid.
///
/// Layout is a strict top-to-bottom stack — badge row, title, subtitle,
/// button. Nothing overlaps. The earlier design floated the artwork behind
/// the text, which worked for transparent illustrations and broke the moment
/// admin uploaded real logos with solid backgrounds.
class StationCard extends StatefulWidget {
  const StationCard({
    super.key,
    required this.item,
    required this.index,
    required this.number,
    required this.onTap,
  });

  final VisionApp item;
  final int index;
  final String number;
  final VoidCallback onTap;

  @override
  State<StationCard> createState() => _StationCardState();
}

class _StationCardState extends State<StationCard>
    with TickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: AppConstants.cardEntrance,
  );

  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: AppConstants.illustrationFloat,
  );

  late final Animation<double> _fade = CurvedAnimation(
    parent: _entrance,
    curve: Curves.easeOutCubic,
  );

  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.14),
    end: Offset.zero,
  ).animate(_fade);

  @override
  void initState() {
    super.initState();
    _float.repeat(reverse: true);
    Future.delayed(AppConstants.cardStagger * widget.index, () {
      if (mounted) _entrance.forward();
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = StationPalette.at(widget.index);

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: PressScale(
          onTap: widget.onTap,
          child: Container(
            decoration: BoxDecoration(
              gradient: c.card,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: Colors.white.withOpacity(0.75)),
              boxShadow: AppColors.soft,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned(
                  right: -7.w,
                  bottom: -7.w,
                  child: Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.accent.withOpacity(0.12),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.all(3.2.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badge and artwork share one row — neither can ever
                      // sit on top of the other.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 2.2.w,
                              vertical: 0.5.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(7),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.ink.withOpacity(0.10),
                                  blurRadius: 7,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              widget.number,
                              style: AppText.badge(c.accent),
                            ),
                          ),
                          const Spacer(),
                          AnimatedBuilder(
                            animation: _float,
                            builder: (context, child) {
                              final t =
                                  Curves.easeInOut.transform(_float.value);
                              return Transform.translate(
                                offset: Offset(0, -3 * t),
                                child: child,
                              );
                            },
                            child: StationArtwork(
                              item: widget.item,
                              index: widget.index,
                              size: 13.w,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 1.4.h),

                      // Full card width now — no artwork to avoid.
                      Text(
                        widget.item.product.isEmpty
                            ? 'Untitled'
                            : widget.item.product,
                        style: AppText.cardTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 0.6.h),
                      Text(
                        widget.item.title,
                        style: AppText.cardSub,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const Spacer(),
                      ShineButton(
                        label: 'Try Now',
                        gradient: c.button,
                        glowColor: c.accent,
                        onTap: widget.onTap,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded white tile holding either the admin-uploaded logo or the drawn
/// illustration for that position.
///
/// Both go in the same tile so a card with a real logo and a card without one
/// read as the same design. Logos are contained with padding, never cropped,
/// so a wide wordmark and a square mark both sit correctly.
class StationArtwork extends StatelessWidget {
  const StationArtwork({
    super.key,
    required this.item,
    required this.index,
    required this.size,
  });

  final VisionApp item;
  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = SvgPicture.asset(AppAssets.station(index));

    // A local override beats whatever admin uploaded. See
    // lib/app/config/logo_overrides.dart.
    final override = LogoOverrides.resolve(
      id: item.id,
      product: item.product,
      title: item.title,
    );

    late final Widget art;
    if (override == LogoOverrides.useIllustration) {
      art = fallback;
    } else if (override != null) {
      art = override.toLowerCase().endsWith('.svg')
          ? SvgPicture.asset(override, fit: BoxFit.contain)
          : Image.asset(
              override,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, __, ___) => fallback,
            );
    } else if (item.hasLogo) {
      art = CachedNetworkImage(
        imageUrl: item.logoUrl,
        fit: BoxFit.contain,
        fadeInDuration: const Duration(milliseconds: 220),
        placeholder: (_, __) => const SizedBox.shrink(),
        errorWidget: (_, __, ___) => fallback,
      );
    } else {
      art = fallback;
    }

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(size * 0.27),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withOpacity(0.10),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: art,
    );
  }
}
