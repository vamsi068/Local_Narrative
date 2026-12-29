import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Fallback stylized map for non-web platforms (Android/iOS/Desktop)
class LiveMapView extends StatelessWidget {
  const LiveMapView({
    super.key,
    required this.query,
    required this.placeTitle,
    required this.landmarkPrimary,
    required this.landmarkSecondary,
  });

  final String query;
  final String placeTitle;
  final String landmarkPrimary;
  final String landmarkSecondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF3EFE4),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _FallbackMapPainter()),
          ),
          Positioned(
            left: 24,
            top: 64,
            child: Transform.rotate(
              angle: -0.95,
              child: Text(
                landmarkPrimary,
                style: AppTheme.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
          Positioned(
            right: 24,
            bottom: 70,
            child: Text(
              landmarkSecondary,
              style: AppTheme.sans(
                size: 11.5,
                weight: FontWeight.w600,
                color: AppColors.forest.withValues(alpha: 0.78),
              ),
            ),
          ),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.terracotta.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.terracotta,
                    size: 36,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.creamCard,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    placeTitle,
                    style: AppTheme.serif(
                      size: 14.5,
                      weight: FontWeight.w600,
                      color: AppColors.forest,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FallbackMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final parkPaint = Paint()..color = const Color(0xFFD5E4C8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.06, size.height * 0.50, size.width * 0.24,
            size.height * 0.34),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.56, size.height * 0.62, size.width * 0.24,
            size.height * 0.20),
        const Radius.circular(12),
      ),
      parkPaint,
    );
    final roadMajor = Paint()
      ..color = Colors.white
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, size.height * 0.45),
      Offset(size.width * 0.48, 0),
      roadMajor,
    );
    canvas.drawLine(
      Offset(size.width * 0.18, 0),
      Offset(size.width, size.height * 0.78),
      roadMajor,
    );
    canvas.drawLine(
      Offset(size.width * 0.42, size.height),
      Offset(size.width * 0.88, 0),
      roadMajor,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
