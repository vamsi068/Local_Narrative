import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/cafe_models.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.data,
    required this.onNavigate,
  });

  final AppDataBundle data;
  final ValueChanged<String> onNavigate;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  String _selectedCat = 'all';

  List<GalleryItemModel> get _filtered {
    if (_selectedCat == 'all') return widget.data.galleryItems;
    return widget.data.galleryItems
        .where((e) => e.categorySlug == _selectedCat)
        .toList();
  }

  void _openLightbox(GalleryItemModel item) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: AppNetworkImage(url: item.imageUrl),
                ),
                Positioned(
                  right: 14,
                  top: 14,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.forestDark.withValues(alpha: 0.92),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: AppTheme.serif(
                              size: 26, color: AppColors.creamCard),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.subtitle,
                          style: AppTheme.sans(
                            size: 13.5,
                            color: AppColors.creamCard.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.data.pages['gallery']!;
    final settings = widget.data.settings;
    final items = _filtered;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 980;

    final featuredLeft = items
            .where((e) => e.layoutSlot == 'featured_left')
            .firstOrNull ??
        items.firstOrNull;
    final rightItems = featuredLeft == null
        ? <GalleryItemModel>[]
        : items.where((e) => e.id != featuredLeft.id).toList();
    final topRow = rightItems.take(3).toList();
    final bottomRow = rightItems.skip(3).take(3).toList();

    return Stack(
      children: [
        const Positioned(left: 0, top: 0, child: PalmShadowWatermark()),
        Column(
          children: [
            // BENTO GALLERY LAYOUT
            Padding(
              padding: EdgeInsets.only(top: isDesktop ? 26 : 16, bottom: 22),
              child: PageContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // LEFT COLUMN: Title + Filters + Featured Courtyard Card
                          Expanded(
                            flex: 38,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _headerAndFilters(page, isDesktop),
                                const SizedBox(height: 18),
                                if (featuredLeft != null)
                                  SizedBox(
                                    height: 368,
                                    child: _photoCard(featuredLeft,
                                        titleSize: 23),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          // RIGHT COLUMN: 3 Tall Portrait Cards + 3 Bottom Cards
                          Expanded(
                            flex: 62,
                            child: Column(
                              children: [
                                if (topRow.isNotEmpty)
                                  SizedBox(
                                    height: 356,
                                    child: Row(
                                      children: List.generate(topRow.length,
                                          (i) {
                                        return Expanded(
                                          child: Padding(
                                            padding: EdgeInsets.only(
                                              left: i == 0 ? 0 : 7,
                                              right: i == topRow.length - 1
                                                  ? 0
                                                  : 7,
                                            ),
                                            child: _photoCard(topRow[i]),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                if (bottomRow.isNotEmpty) ...[
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    height: 274,
                                    child: Row(
                                      children: List.generate(bottomRow.length,
                                          (i) {
                                        return Expanded(
                                          child: Padding(
                                            padding: EdgeInsets.only(
                                              left: i == 0 ? 0 : 7,
                                              right: i == bottomRow.length - 1
                                                  ? 0
                                                  : 7,
                                            ),
                                            child: _photoCard(bottomRow[i]),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _headerAndFilters(page, isDesktop),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: items
                                .map((item) => SizedBox(
                                      width: width >= 660
                                          ? (width - 70) / 2
                                          : double.infinity,
                                      height: 260,
                                      child: _photoCard(item),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
              ),
            ),

            // DARK FOREST GREEN VISIT US BANNER
            PageContainer(
              padding: const EdgeInsets.only(left: 28, right: 28, bottom: 28),
              child: _visitExperienceBanner(page, settings, isDesktop),
            ),
          ],
        ),
      ],
    );
  }

  Widget _headerAndFilters(PageSectionModel page, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(text: page.eyebrow),
        const SizedBox(height: 10),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  page.headlineRegular.split('\n').first,
                  style: AppTheme.serif(
                    size: isDesktop ? 28 : 22,
                    color: AppColors.forest,
                    height: 1.0,
                  ),
                ),
                Text(
                  page.headlineRegular.contains('\n')
                      ? page.headlineRegular.split('\n').last
                      : '',
                  style: AppTheme.serif(
                    size: isDesktop ? 64 : 46,
                    color: AppColors.forest,
                    height: 1.02,
                  ),
                ),
                Row(
                  children: [
                    const TerracottaSwoosh(width: 120, height: 14),
                    const SizedBox(width: 6),
                    Text(
                      page.headlineAccent,
                      style: AppTheme.serif(
                        size: isDesktop ? 36 : 28,
                        style: FontStyle.italic,
                        color: AppColors.terracotta,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (isDesktop)
              const Positioned(
                right: 12,
                top: 12,
                child: BotanicalSprig(size: 62, opacity: 0.55),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          page.subtitle,
          style: AppTheme.sans(
            size: 13.5,
            color: AppColors.textBody,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ...widget.data.galleryCategories.map((cat) {
              final active = cat.slug == _selectedCat;
              return Material(
                color: active ? AppColors.forest : AppColors.creamCard,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: active ? AppColors.forest : AppColors.border,
                  ),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => setState(() => _selectedCat = cat.slug),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                    child: Text(
                      active && cat.slug == 'all' ? '${cat.name} •' : cat.name,
                      style: AppTheme.sans(
                        size: 12,
                        weight: active ? FontWeight.w600 : FontWeight.w500,
                        color: active ? Colors.white : AppColors.forest,
                      ),
                    ),
                  ),
                ),
              );
            }),
            InkWell(
              onTap: () => setState(() => _selectedCat = 'all'),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                  color: AppColors.creamCard,
                ),
                child: const Icon(Icons.arrow_forward_rounded,
                    size: 14, color: AppColors.forest),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _photoCard(GalleryItemModel item, {double titleSize = 20}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _openLightbox(item),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(url: item.imageUrl),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.15),
                      AppColors.forestDark.withValues(alpha: 0.90),
                    ],
                    stops: const [0.45, 0.68, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 14,
                bottom: 14,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.title,
                            style: AppTheme.serif(
                              size: titleSize,
                              color: AppColors.creamCard,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.sans(
                              size: 11.8,
                              color:
                                  AppColors.creamCard.withValues(alpha: 0.82),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.creamCard,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: AppColors.forest,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _visitExperienceBanner(
      PageSectionModel page, SiteSettingsModel settings, bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 36 : 22,
        vertical: 26,
      ),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -16,
            child: BotanicalSprig(
              size: 110,
              color: AppColors.creamCard,
              opacity: 0.08,
            ),
          ),
          isDesktop
              ? Row(
                  children: [
                    Expanded(child: _bannerText(page, settings)),
                    const SizedBox(width: 24),
                    _bannerActions(page, settings),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bannerText(page, settings),
                    const SizedBox(height: 18),
                    _bannerActions(page, settings),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _bannerText(PageSectionModel page, SiteSettingsModel settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(
          text: page.extra('cta_eyebrow'),
          color: AppColors.creamPill.withValues(alpha: 0.78),
        ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: AppTheme.serif(size: 32, color: AppColors.creamCard),
            children: [
              TextSpan(text: '${page.extra('cta_title_prefix')} '),
              TextSpan(
                text: '${page.extra('cta_title_accent')} ',
                style: AppTheme.serif(
                  size: 32,
                  style: FontStyle.italic,
                  color: const Color(0xFFD68253),
                ),
              ),
              TextSpan(text: page.extra('cta_title_suffix')),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${settings.openingHoursLabel}  •  ${settings.openingHoursTime}   |   ${settings.shortAddress}',
          style: AppTheme.sans(
            size: 12.5,
            color: AppColors.creamCard.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }

  Widget _bannerActions(PageSectionModel page, SiteSettingsModel settings) {
    return Wrap(
      spacing: 16,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ForestPillButton(
          label: page.extra('cta_button'),
          light: true,
          onPressed: () => widget.onNavigate('book_table'),
        ),
        InkWell(
          onTap: () async {
            final uri = Uri.tryParse(settings.instagramUrl);
            if (uri != null) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.camera_alt_outlined,
                  size: 16, color: AppColors.creamCard.withValues(alpha: 0.8)),
              const SizedBox(width: 8),
              Icon(Icons.facebook_outlined,
                  size: 16, color: AppColors.creamCard.withValues(alpha: 0.8)),
              const SizedBox(width: 8),
              Text(
                settings.instagramHandle,
                style: AppTheme.sans(
                  size: 12.5,
                  color: AppColors.creamCard.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
