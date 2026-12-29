import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/cafe_models.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({
    super.key,
    required this.data,
    required this.onNavigate,
  });

  final AppDataBundle data;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final page = data.pages['about']!;
    final settings = data.settings;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 980;

    return Stack(
      children: [
        const Positioned(left: 0, top: 0, child: PalmShadowWatermark()),
        Column(
          children: [
            // 1. HERO SPLIT
            Padding(
              padding: EdgeInsets.only(top: isDesktop ? 28 : 18, bottom: 32),
              child: PageContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 48, child: _heroLeft(page, isDesktop)),
                          const SizedBox(width: 36),
                          Expanded(
                              flex: 52,
                              child: _heroRight(page, settings, isDesktop)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _heroLeft(page, isDesktop),
                          const SizedBox(height: 28),
                          _heroRight(page, settings, isDesktop),
                        ],
                      ),
              ),
            ),

            // 2. OUR PHILOSOPHY (3 Vertical Photos + Numbered Pillars)
            Container(
              width: double.infinity,
              color: AppColors.creamCard.withValues(alpha: 0.55),
              padding: const EdgeInsets.symmetric(vertical: 34),
              child: PageContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 48,
                            child: _philosophyPhotos(data.philosophyItems),
                          ),
                          const SizedBox(width: 40),
                          Expanded(
                            flex: 52,
                            child: _philosophyContent(
                                page, data.philosophyItems),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _philosophyPhotos(data.philosophyItems),
                          const SizedBox(height: 24),
                          _philosophyContent(page, data.philosophyItems),
                        ],
                      ),
              ),
            ),

            // 3. WHAT MAKES US — DARK FOREST GREEN BAND
            Container(
              width: double.infinity,
              color: AppColors.forest,
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: PageContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 36,
                            child: _differenceIntro(page),
                          ),
                          const SizedBox(width: 28),
                          Expanded(
                            flex: 64,
                            child: Row(
                              children: data.differences
                                  .map((d) => Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6),
                                          child: _differenceCard(d),
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _differenceIntro(page),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: data.differences
                                .map((d) => SizedBox(
                                      width: 170,
                                      child: _differenceCard(d),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
              ),
            ),

            // 4. A JOURNEY IN THE MAKING (Botanical Timeline)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: PageContainer(
                child: Column(
                  children: [
                    EyebrowLabel(
                      text: page.extra('journey_eyebrow'),
                      showTrailingLine: false,
                      centered: true,
                    ),
                    const SizedBox(height: 26),
                    if (isDesktop)
                      Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          Positioned(
                            top: 18,
                            left: 90,
                            right: 90,
                            child: CustomPaint(
                              size: const Size(double.infinity, 24),
                              painter: _TimelineVinePainter(),
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: data.milestones
                                .map((m) =>
                                    Expanded(child: _milestoneItem(m)))
                                .toList(),
                          ),
                        ],
                      )
                    else
                      Wrap(
                        spacing: 20,
                        runSpacing: 22,
                        alignment: WrapAlignment.center,
                        children: data.milestones
                            .map((m) => SizedBox(
                                  width: 210,
                                  child: _milestoneItem(m),
                                ))
                            .toList(),
                      ),
                  ],
                ),
              ),
            ),

            // 5. BOTTOM VISIT CARD + CLOSING QUOTE CARD
            PageContainer(
              padding: const EdgeInsets.only(
                  left: 28, right: 28, bottom: 40),
              child: isDesktop
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 56,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 224),
                              child: _visitPhotoCard(page, settings),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 44,
                            child: _closingQuoteCard(page),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        SizedBox(
                          height: 220,
                          child: _visitPhotoCard(page, settings),
                        ),
                        const SizedBox(height: 16),
                        _closingQuoteCard(page),
                      ],
                    ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _heroLeft(PageSectionModel page, bool isDesktop) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EyebrowLabel(text: page.eyebrow),
            const SizedBox(height: 14),
            EditorialHeadline(
              regular: page.headlineRegular,
              accent: page.headlineAccent,
              fontSize: isDesktop ? 52 : 36,
              showSwoosh: true,
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Text(
                page.subtitle,
                style: AppTheme.sans(
                  size: 14,
                  color: AppColors.textBody,
                  height: 1.58,
                ),
              ),
            ),
            const SizedBox(height: 22),
            FeatureHighlightsStrip(items: page.highlights),
            const SizedBox(height: 22),
            Wrap(
              spacing: 16,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ForestPillButton(
                  label: page.extra('primary_cta'),
                  onPressed: () => onNavigate('book_table'),
                ),
                TextButton(
                  onPressed: () => onNavigate('menu'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        page.extra('secondary_cta'),
                        style: AppTheme.sans(
                          size: 13.5,
                          weight: FontWeight.w600,
                          color: AppColors.forest,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded,
                          size: 15, color: AppColors.forest),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        if (isDesktop)
          const Positioned(
            right: 8,
            bottom: -10,
            child: BotanicalSprig(size: 72, opacity: 0.45),
          ),
      ],
    );
  }

  Widget _heroRight(
      PageSectionModel page, SiteSettingsModel settings, bool isDesktop) {
    final totalHeight = isDesktop ? 495.0 : 420.0;
    return SizedBox(
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            left: isDesktop ? 56 : 0,
            right: isDesktop ? 36 : 0,
            child: Align(
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 475),
                child: SizedBox(
                  width: double.infinity,
                  height: totalHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: AppNetworkImage(
                      url: page.heroImageUrl,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, 0.20),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (page.secondaryImageUrl != null && isDesktop)
            Positioned(
              left: 0,
              bottom: -14,
              child: Container(
                width: 178,
                height: 192,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.creamBg, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: AppNetworkImage(
                  url: page.secondaryImageUrl!,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          // Floating cream quote card on right edge
          Positioned(
            right: 0,
            top: isDesktop ? 132 : 20,
            child: Container(
              width: 192,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.creamCard.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '“',
                    style: AppTheme.serif(
                      size: 28,
                      color: AppColors.terracotta,
                      height: 0.7,
                    ),
                  ),
                  Text(
                    page.badgeTitle ?? '',
                    style: AppTheme.serif(
                      size: 15,
                      style: FontStyle.italic,
                      color: AppColors.forest,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    page.badgeSubtitle ?? '',
                    style: AppTheme.sans(
                      size: 9.5,
                      weight: FontWeight.w600,
                      color: AppColors.textMuted,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _philosophyPhotos(List<PhilosophyItemModel> items) {
    return SizedBox(
      height: 230,
      child: Row(
        children: List.generate(items.length, (i) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: i == 0 ? 0 : 6,
                right: i == items.length - 1 ? 0 : 6,
              ),
              child: AppNetworkImage(
                url: items[i].imageUrl,
                height: 230,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _philosophyContent(
      PageSectionModel page, List<PhilosophyItemModel> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(
          text: page.extra('philosophy_eyebrow'),
          showTrailingLine: false,
        ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: AppTheme.serif(size: 30, color: AppColors.forest),
            children: [
              TextSpan(text: '${page.extra('philosophy_title_regular')} '),
              TextSpan(
                text: page.extra('philosophy_title_accent'),
                style: AppTheme.serif(
                  size: 30,
                  style: FontStyle.italic,
                  color: AppColors.terracotta,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          page.extra('philosophy_body'),
          style: AppTheme.sans(
            size: 13.5,
            color: AppColors.textBody,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: items.map((item) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: AppColors.creamPill,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        item.stepNumber,
                        style: AppTheme.serif(
                          size: 14,
                          weight: FontWeight.w600,
                          color: AppColors.terracotta,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      textAlign: TextAlign.center,
                      style: AppTheme.sans(
                        size: 13,
                        weight: FontWeight.w700,
                        color: AppColors.forest,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.subtitle,
                      textAlign: TextAlign.center,
                      style: AppTheme.sans(
                        size: 11.5,
                        color: AppColors.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _differenceIntro(PageSectionModel page) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          page.extra('difference_eyebrow'),
          style: AppTheme.sans(
            size: 11,
            weight: FontWeight.w600,
            color: AppColors.creamPill.withValues(alpha: 0.78),
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: AppTheme.serif(size: 28, color: AppColors.creamCard),
            children: [
              TextSpan(text: '${page.extra('difference_title_regular')} '),
              TextSpan(
                text: page.extra('difference_title_accent'),
                style: AppTheme.serif(
                  size: 28,
                  style: FontStyle.italic,
                  color: const Color(0xFFD68253),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          page.extra('difference_subtitle'),
          style: AppTheme.sans(
            size: 12.5,
            color: AppColors.creamCard.withValues(alpha: 0.78),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _differenceCard(AboutDifferenceModel item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.forestMid.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.creamCard.withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        children: [
          Icon(
            mapCafeIcon(item.iconName),
            color: AppColors.creamPill,
            size: 24,
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: AppTheme.sans(
              size: 13,
              weight: FontWeight.w600,
              color: AppColors.creamCard,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.subtitle.replaceAll(r'\n', '\n'),
            textAlign: TextAlign.center,
            style: AppTheme.sans(
              size: 11,
              color: AppColors.creamCard.withValues(alpha: 0.72),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _milestoneItem(JourneyMilestoneModel m) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.creamCard,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.forest.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              mapCafeIcon(m.iconName),
              color: AppColors.terracotta,
              size: 20,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            m.yearLabel,
            style: AppTheme.serif(
              size: 18,
              weight: FontWeight.w600,
              color: AppColors.forest,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            m.title,
            textAlign: TextAlign.center,
            style: AppTheme.sans(
              size: 13,
              weight: FontWeight.w600,
              color: AppColors.forest,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            m.description,
            textAlign: TextAlign.center,
            style: AppTheme.sans(
              size: 11.5,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _visitPhotoCard(PageSectionModel page, SiteSettingsModel settings) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(url: page.extra('visit_card_image_url')),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.forest.withValues(alpha: 0.92),
                  AppColors.forest.withValues(alpha: 0.30),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
          Positioned(
            left: 22,
            bottom: 20,
            top: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  page.extra('visit_card_eyebrow'),
                  style: AppTheme.sans(
                    size: 10.5,
                    weight: FontWeight.w600,
                    color: AppColors.creamPill,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  page.extra('visit_card_title'),
                  style: AppTheme.serif(size: 24, color: AppColors.creamCard),
                ),
                const SizedBox(height: 4),
                Text(
                  '${settings.openingHoursLabel}  •  ${settings.openingHoursTime}',
                  style: AppTheme.sans(
                    size: 12,
                    color: AppColors.creamCard.withValues(alpha: 0.84),
                  ),
                ),
                const SizedBox(height: 14),
                ForestPillButton(
                  label: page.extra('visit_card_cta'),
                  light: true,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  onPressed: () async {
                    final uri = Uri.tryParse(settings.mapsUrl);
                    if (uri != null) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _closingQuoteCard(PageSectionModel page) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.creamSoft.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: 4,
            bottom: 0,
            child: BotanicalSprig(size: 64, opacity: 0.45),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '“',
                    style: AppTheme.serif(
                      size: 40,
                      color: AppColors.terracotta,
                      height: 0.85,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      page.extra('closing_quote'),
                      style: AppTheme.serif(
                        size: 20,
                        style: FontStyle.italic,
                        color: AppColors.forest,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(left: 26),
                child: Row(
                  children: [
                    Container(
                      width: 18,
                      height: 1,
                      color: AppColors.terracotta.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      page.extra('closing_quote_author'),
                      style: AppTheme.sans(
                        size: 11,
                        weight: FontWeight.w600,
                        color: AppColors.textMuted,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimelineVinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.terracotta.withValues(alpha: 0.45)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double x = 0;
    while (x < size.width) {
      final y = size.height * 0.5 +
          (x / size.width * 3.14159 * 2).remainder(6.28) * 0.0;
      canvas.drawLine(Offset(x, y), Offset(x + dashWidth, y), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
