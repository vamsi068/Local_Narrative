import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/cafe_models.dart';
import '../theme/app_theme.dart';

/// Custom Local Narrative brand mark:
/// "LOCAL" + tilted layered heart emblem
/// "NARRATIVE"
class LocalNarrativeLogo extends StatelessWidget {
  const LocalNarrativeLogo({
    super.key,
    required this.line1,
    required this.line2,
    this.light = false,
    this.scale = 1.0,
    this.onTap,
  });

  final String line1;
  final String line2;
  final bool light;
  final double scale;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = light ? AppColors.creamCard : AppColors.forest;
    final logo = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              line1,
              style: AppTheme.serif(
                size: 13.5 * scale,
                weight: FontWeight.w600,
                color: textColor,
                height: 1.0,
                letterSpacing: 2.6 * scale,
              ),
            ),
            SizedBox(width: 7 * scale),
            SizedBox(
              width: 20 * scale,
              height: 16 * scale,
              child: CustomPaint(
                painter: _BrandHeartEmblemPainter(color: textColor),
              ),
            ),
          ],
        ),
        SizedBox(height: 2 * scale),
        Text(
          line2,
          style: AppTheme.serif(
            size: 15.5 * scale,
            weight: FontWeight.w500,
            color: textColor,
            height: 1.0,
            letterSpacing: 1.8 * scale,
          ),
        ),
      ],
    );

    if (onTap == null) return logo;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: logo),
    );
  }
}

class _BrandHeartEmblemPainter extends CustomPainter {
  _BrandHeartEmblemPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Primary tilted organic heart pointing toward bottom-left
    final heart = Path()
      ..moveTo(w * 0.14, h * 0.86)
      ..cubicTo(
        w * 0.04,
        h * 0.44,
        w * 0.10,
        h * 0.12,
        w * 0.34,
        h * 0.08,
      )
      ..cubicTo(
        w * 0.54,
        h * 0.05,
        w * 0.62,
        h * 0.22,
        w * 0.60,
        h * 0.36,
      )
      ..cubicTo(
        w * 0.78,
        h * 0.34,
        w * 0.88,
        h * 0.56,
        w * 0.76,
        h * 0.74,
      )
      ..cubicTo(
        w * 0.62,
        h * 0.93,
        w * 0.34,
        h * 0.93,
        w * 0.14,
        h * 0.86,
      )
      ..close();
    canvas.drawPath(heart, paint);

    // Secondary crescent echo hugging the upper-right lobe
    final crescent = Path()
      ..moveTo(w * 0.64, h * 0.30)
      ..cubicTo(
        w * 0.80,
        h * 0.16,
        w * 1.01,
        h * 0.32,
        w * 0.96,
        h * 0.55,
      )
      ..cubicTo(
        w * 0.93,
        h * 0.66,
        w * 0.87,
        h * 0.72,
        w * 0.82,
        h * 0.75,
      )
      ..cubicTo(
        w * 0.88,
        h * 0.58,
        w * 0.84,
        h * 0.36,
        w * 0.64,
        h * 0.30,
      )
      ..close();
    canvas.drawPath(crescent, paint);
  }

  @override
  bool shouldRepaint(covariant _BrandHeartEmblemPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Hand-drawn terracotta curved underline swoosh beneath italic hero words
class TerracottaSwoosh extends StatelessWidget {
  const TerracottaSwoosh({super.key, this.width = 160, this.height = 14});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _SwooshPainter()),
    );
  }
}

class _SwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()
      ..color = AppColors.terracotta.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final path1 = Path()
      ..moveTo(2, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.46,
        size.height * 0.12,
        size.width - 2,
        size.height * 0.56,
      );
    canvas.drawPath(path1, p1);

    final p2 = Paint()
      ..color = AppColors.terracotta.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final path2 = Path()
      ..moveTo(size.width * 0.22, size.height * 0.92)
      ..quadraticBezierTo(
        size.width * 0.60,
        size.height * 0.48,
        size.width * 0.94,
        size.height * 0.76,
      );
    canvas.drawPath(path2, p2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Fine-line botanical leaf sprig ornament
class BotanicalSprig extends StatelessWidget {
  const BotanicalSprig({
    super.key,
    this.size = 42,
    this.color = AppColors.terracotta,
    this.opacity = 0.65,
    this.angle = 0.0,
  });

  final double size;
  final Color color;
  final double opacity;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _BotanicalSprigPainter(color: color.withValues(alpha: opacity)),
        ),
      ),
    );
  }
}

class _BotanicalSprigPainter extends CustomPainter {
  _BotanicalSprigPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Central curved stem
    final stem = Path()
      ..moveTo(size.width * 0.12, size.height * 0.90)
      ..quadraticBezierTo(
        size.width * 0.46,
        size.height * 0.56,
        size.width * 0.88,
        size.height * 0.14,
      );
    canvas.drawPath(stem, stroke);

    void drawLeaf(Offset base, double len, double rot) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(rot);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(len * 0.35, -len * 0.32, len, 0)
        ..quadraticBezierTo(len * 0.35, len * 0.32, 0, 0);
      canvas.drawPath(leaf, stroke);
      canvas.restore();
    }

    drawLeaf(Offset(size.width * 0.32, size.height * 0.72), size.width * 0.28, -1.35);
    drawLeaf(Offset(size.width * 0.38, size.height * 0.66), size.width * 0.26, 0.15);
    drawLeaf(Offset(size.width * 0.54, size.height * 0.48), size.width * 0.27, -1.25);
    drawLeaf(Offset(size.width * 0.60, size.height * 0.44), size.width * 0.25, 0.20);
    drawLeaf(Offset(size.width * 0.74, size.height * 0.28), size.width * 0.22, -0.78);
  }

  @override
  bool shouldRepaint(covariant _BotanicalSprigPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Subtle warm botanical palm leaf shadow watermark on left canvas edge
class PalmShadowWatermark extends StatelessWidget {
  const PalmShadowWatermark({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: 240,
        height: 460,
        child: CustomPaint(painter: _PalmWatermarkPainter()),
      ),
    );
  }
}

class _PalmWatermarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD2C4AE).withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 6; i++) {
      canvas.save();
      canvas.translate(-20, 40.0 + i * 52);
      canvas.rotate(-0.48 + i * 0.12);
      final frond = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(110, -28, 210, 8)
        ..quadraticBezierTo(100, 18, 0, 14)
        ..close();
      canvas.drawPath(frond, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Editorial eyebrow label with warm hairline rule
class EyebrowLabel extends StatelessWidget {
  const EyebrowLabel({
    super.key,
    required this.text,
    this.showLeadingDash = false,
    this.showTrailingLine = true,
    this.color = AppColors.terracotta,
    this.centered = false,
  });

  final String text;
  final bool showLeadingDash;
  final bool showTrailingLine;
  final Color color;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: centered ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (showLeadingDash) ...[
          Container(
            width: 18,
            height: 1,
            color: color.withValues(alpha: 0.55),
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            text.toUpperCase(),
            style: AppTheme.sans(
              size: 11.5,
              weight: FontWeight.w600,
              color: color,
              letterSpacing: 2.2,
            ),
          ),
        ),
        if (showTrailingLine) ...[
          const SizedBox(width: 12),
          Container(
            width: showLeadingDash ? 18 : 64,
            height: 1,
            color: color.withValues(alpha: 0.35),
          ),
        ],
      ],
    );
  }
}

/// Hero Display Headline combining upright Forest serif + italic Terracotta serif + optional swoosh & sprig
class EditorialHeadline extends StatelessWidget {
  const EditorialHeadline({
    super.key,
    required this.regular,
    required this.accent,
    this.suffix = '',
    this.fontSize = 52,
    this.showSwoosh = true,
    this.showSprig = false,
    this.regularColor = AppColors.forest,
  });

  final String regular;
  final String accent;
  final String suffix;
  final double fontSize;
  final bool showSwoosh;
  final bool showSprig;
  final Color regularColor;

  @override
  Widget build(BuildContext context) {
    final normalizedRegular = regular.replaceAll(r'\n', '\n');
    final normalizedSuffix = suffix.replaceAll(r'\n', '\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            RichText(
              text: TextSpan(
                style: AppTheme.serif(
                  size: fontSize,
                  weight: FontWeight.w500,
                  color: regularColor,
                  height: 1.08,
                ),
                children: [
                  TextSpan(text: '$normalizedRegular '),
                  TextSpan(
                    text: accent,
                    style: AppTheme.serif(
                      size: fontSize,
                      weight: FontWeight.w500,
                      style: FontStyle.italic,
                      color: AppColors.terracotta,
                      height: 1.08,
                    ),
                  ),
                  if (normalizedSuffix.isNotEmpty)
                    TextSpan(text: normalizedSuffix),
                ],
              ),
            ),
            if (showSprig)
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 6),
                child: BotanicalSprig(size: fontSize * 0.78),
              ),
          ],
        ),
        if (showSwoosh)
          Padding(
            padding: EdgeInsets.only(
              top: 2,
              left: math.min(fontSize * 1.9, 120),
            ),
            child: TerracottaSwoosh(width: math.max(120, fontSize * 2.7)),
          ),
      ],
    );
  }
}

/// 5-star terracotta rating row
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    this.rating = 5,
    this.size = 15,
    this.spacing = 2,
  });

  final double rating;
  final double size;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final filled = index < rating.round();
        return Padding(
          padding: EdgeInsets.only(right: index < 4 ? spacing : 0),
          child: Icon(
            filled ? Icons.star_rounded : Icons.star_border_rounded,
            color: AppColors.starColor,
            size: size,
          ),
        );
      }),
    );
  }
}

/// Maps Supabase `icon_name` strings to cohesive thin-line cafe icons
IconData mapCafeIcon(String iconName) {
  switch (iconName.toLowerCase()) {
    case 'coffee':
      return Icons.coffee_outlined;
    case 'cold_brew':
      return Icons.local_cafe_outlined;
    case 'leaf':
      return Icons.eco_outlined;
    case 'heart':
      return Icons.favorite_border_rounded;
    case 'community':
      return Icons.groups_outlined;
    case 'food':
      return Icons.lunch_dining_outlined;
    case 'fries':
      return Icons.fastfood_outlined;
    case 'croissant':
      return Icons.bakery_dining_outlined;
    case 'shake':
      return Icons.local_bar_outlined;
    case 'combo':
      return Icons.restaurant_menu_outlined;
    case 'gift':
      return Icons.card_giftcard_outlined;
    case 'music':
      return Icons.music_note_outlined;
    case 'cake':
      return Icons.cake_outlined;
    case 'clock':
      return Icons.schedule_outlined;
    case 'sprout':
      return Icons.spa_outlined;
    case 'storefront':
      return Icons.storefront_outlined;
    case 'sun_plant':
      return Icons.wb_sunny_outlined;
    default:
      return Icons.eco_outlined;
  }
}

/// Horizontal row of feature highlights with fine vertical dividers
class FeatureHighlightsStrip extends StatelessWidget {
  const FeatureHighlightsStrip({
    super.key,
    required this.items,
    this.showDividers = true,
  });

  final List<FeatureHighlightModel> items;
  final bool showDividers;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 18,
      runSpacing: 14,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: List.generate(items.length, (index) {
        final item = items[index];
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              mapCafeIcon(item.icon),
              color: AppColors.terracotta,
              size: 22,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  style: AppTheme.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                ),
                Text(
                  item.subtitle,
                  style: AppTheme.sans(
                    size: 11.5,
                    color: AppColors.textMuted,
                    height: 1.25,
                  ),
                ),
              ],
            ),
            if (showDividers && index < items.length - 1) ...[
              const SizedBox(width: 18),
              Container(width: 1, height: 28, color: AppColors.divider),
            ],
          ],
        );
      }),
    );
  }
}

/// Primary Dark Forest Green Pill Button with trailing arrow
class ForestPillButton extends StatelessWidget {
  const ForestPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.showArrow = true,
    this.light = false,
    this.outlined = false,
    this.fullWidth = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool showArrow;
  final bool light;
  final bool outlined;
  final bool fullWidth;
  final EdgeInsetsGeometry padding;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final bgColor = outlined
        ? Colors.transparent
        : (light ? AppColors.creamCard : AppColors.forest);
    final fgColor = outlined
        ? (light ? AppColors.creamCard : AppColors.forest)
        : (light ? AppColors.forest : AppColors.creamCard);

    final child = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: fgColor),
          )
        else ...[
          Text(
            label,
            style: AppTheme.sans(
              size: 13.5,
              weight: FontWeight.w600,
              color: fgColor,
            ),
          ),
          if (showArrow) ...[
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded, size: 15, color: fgColor),
          ],
        ],
      ],
    );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: Material(
        color: bgColor,
        shape: StadiumBorder(
          side: outlined
              ? BorderSide(
                  color: light
                      ? AppColors.creamCard.withValues(alpha: 0.55)
                      : AppColors.terracotta.withValues(alpha: 0.45),
                )
              : BorderSide.none,
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: loading ? null : onPressed,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Renders image URLs or asset paths supplied dynamically from Supabase rows
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.borderRadius,
  });

  final String url;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B4D39), Color(0xFF1A3425)],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.local_cafe_outlined,
        color: AppColors.creamCard.withValues(alpha: 0.65),
        size: 30,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = url.trim();
    final isAsset = trimmed.startsWith('assets/') || trimmed.startsWith('asset://');
    final assetPath = trimmed.replaceFirst('asset://', '');

    Widget img = isAsset
        ? Image.asset(
            assetPath,
            width: width,
            height: height,
            fit: fit,
            alignment: alignment,
            errorBuilder: (context, _, _) => _fallback(),
          )
        : Image.network(
            trimmed,
            width: width,
            height: height,
            fit: fit,
            alignment: alignment,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(
                width: width,
                height: height,
                color: AppColors.creamSoft,
                alignment: Alignment.center,
                child: const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: AppColors.terracotta,
                  ),
                ),
              );
            },
            errorBuilder: (context, _, _) => _fallback(),
          );

    if (borderRadius != null) {
      img = ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }
}

/// Small circular terracotta badge with leaf icon (seen on hero photos)
class TerracottaLeafBadge extends StatelessWidget {
  const TerracottaLeafBadge({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.terracotta,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.creamBg, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(Icons.eco_outlined, color: AppColors.creamCard, size: size * 0.5),
    );
  }
}

/// Responsive centered container with max width 1240px matching desktop web layout
class PageContainer extends StatelessWidget {
  const PageContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 28),
    this.maxWidth = 1240,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
