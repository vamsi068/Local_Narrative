import 'package:material_ui/material_ui.dart';
import '../models/cafe_models.dart';
import '../services/cafe_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

/// Dynamic Home landing view composed strictly from Supabase data across tables
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.data,
    required this.cart,
    required this.onNavigate,
  });

  final AppDataBundle data;
  final CartController cart;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final page = data.pages['home']!;
    final settings = data.settings;
    final featuredMenu = data.menuItems.where((m) => m.isFeatured).take(4).toList();
    final featuredGallery = data.galleryItems.take(4).toList();
    final featuredReviews = data.reviews.take(3).toList();
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 980;

    return Stack(
      children: [
        const Positioned(left: 0, top: 0, child: PalmShadowWatermark()),
        Column(
          children: [
            // HERO
            Padding(
              padding: EdgeInsets.only(top: isDesktop ? 32 : 18, bottom: 36),
              child: PageContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 50, child: _heroLeft(page, isDesktop)),
                          const SizedBox(width: 36),
                          Expanded(
                              flex: 50,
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

            // FEATURED MENU PREVIEW
            Container(
              width: double.infinity,
              color: AppColors.creamCard.withValues(alpha: 0.65),
              padding: const EdgeInsets.symmetric(vertical: 38),
              child: PageContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(
                      eyebrow: page.extra('menu_section_eyebrow'),
                      title: page.extra('menu_section_title'),
                      cta: page.extra('menu_section_cta'),
                      onTap: () => onNavigate('menu'),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: featuredMenu.map((item) {
                        final cardW = isDesktop
                            ? (1184 - 48) / 4
                            : (width >= 660 ? (width - 72) / 2 : double.infinity);
                        return SizedBox(
                          width: cardW,
                          child: _miniMenuCard(
                              context, item, settings.currencySymbol),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // FEATURED GALLERY STRIP
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 38),
              child: PageContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(
                      eyebrow: page.extra('gallery_section_eyebrow'),
                      title: page.extra('gallery_section_title'),
                      cta: page.extra('gallery_section_cta'),
                      onTap: () => onNavigate('gallery'),
                    ),
                    const SizedBox(height: 20),
                    isDesktop
                        ? SizedBox(
                            height: 250,
                            child: Row(
                              children: List.generate(featuredGallery.length,
                                  (i) {
                                final g = featuredGallery[i];
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      left: i == 0 ? 0 : 8,
                                      right: i == featuredGallery.length - 1
                                          ? 0
                                          : 8,
                                    ),
                                    child: _miniGalleryCard(g),
                                  ),
                                );
                              }),
                            ),
                          )
                        : Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: featuredGallery
                                .map((g) => SizedBox(
                                      width: width >= 660
                                          ? (width - 70) / 2
                                          : double.infinity,
                                      height: 220,
                                      child: _miniGalleryCard(g),
                                    ))
                                .toList(),
                          ),
                  ],
                ),
              ),
            ),

            // FEATURED REVIEWS PREVIEW
            Container(
              width: double.infinity,
              color: AppColors.creamSoft.withValues(alpha: 0.6),
              padding: const EdgeInsets.symmetric(vertical: 38),
              child: PageContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(
                      eyebrow: page.extra('reviews_section_eyebrow'),
                      title: page.extra('reviews_section_title'),
                      cta: page.extra('reviews_section_cta'),
                      onTap: () => onNavigate('reviews'),
                    ),
                    const SizedBox(height: 20),
                    isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: featuredReviews
                                .map((r) => Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8),
                                        child: _miniReviewCard(r),
                                      ),
                                    ))
                                .toList(),
                          )
                        : Column(
                            children: featuredReviews
                                .map((r) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 14),
                                      child: _miniReviewCard(r),
                                    ))
                                .toList(),
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _heroLeft(PageSectionModel page, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(text: page.eyebrow),
        const SizedBox(height: 16),
        EditorialHeadline(
          regular: page.headlineRegular,
          accent: page.headlineAccent,
          fontSize: isDesktop ? 54 : 38,
          showSwoosh: true,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            page.subtitle,
            style: AppTheme.sans(
                size: 14.5, color: AppColors.textBody, height: 1.58),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 14,
          runSpacing: 10,
          children: [
            ForestPillButton(
              label: page.extra('primary_cta'),
              onPressed: () => onNavigate('book_table'),
            ),
            ForestPillButton(
              label: page.extra('secondary_cta'),
              outlined: true,
              onPressed: () => onNavigate('menu'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        FeatureHighlightsStrip(items: page.highlights),
      ],
    );
  }

  Widget _heroRight(
      PageSectionModel page, SiteSettingsModel settings, bool isDesktop) {
    return SizedBox(
      height: isDesktop ? 390 : 300,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: AppNetworkImage(
              url: page.heroImageUrl,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 18,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.creamCard.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const RatingStars(size: 15),
                  const SizedBox(height: 5),
                  Text(
                    '${page.badgeTitle ?? settings.googleRating} ★',
                    style: AppTheme.serif(size: 28, color: AppColors.forest),
                  ),
                  Text(
                    page.badgeSubtitle ?? '',
                    style:
                        AppTheme.sans(size: 11.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
          if (page.secondaryImageUrl != null)
            Positioned(
              right: 16,
              bottom: -14,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.creamBg, width: 4),
                    ),
                    child: ClipOval(
                      child: AppNetworkImage(url: page.secondaryImageUrl!),
                    ),
                  ),
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: TerracottaLeafBadge(size: 30),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionHeader({
    required String eyebrow,
    required String title,
    required String cta,
    required VoidCallback onTap,
  }) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 16,
      runSpacing: 10,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EyebrowLabel(text: eyebrow, showTrailingLine: false),
            const SizedBox(height: 6),
            Text(title, style: AppTheme.serif(size: 32)),
          ],
        ),
        TextButton(
          onPressed: onTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                cta,
                style: AppTheme.sans(
                  size: 13.5,
                  weight: FontWeight.w700,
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
    );
  }

  Widget _miniMenuCard(
      BuildContext context, MenuItemModel item, String currency) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: AppNetworkImage(
              url: item.imageUrl,
              alignment: const Alignment(0, -0.22),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.serif(size: 18, weight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.sans(size: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$currency${item.price.toStringAsFixed(0)}',
                      style: AppTheme.sans(
                        size: 16,
                        weight: FontWeight.w700,
                        color: AppColors.forest,
                      ),
                    ),
                    Material(
                      color: AppColors.forest,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          cart.addItem(
                            id: 'menu_${item.id}',
                            name: item.name,
                            price: item.price,
                            imageUrl: item.imageUrl,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              duration: const Duration(seconds: 1),
                              backgroundColor: AppColors.forest,
                              content: Text('${item.name} added to bag'),
                            ),
                          );
                        },
                        child: const SizedBox(
                          width: 28,
                          height: 28,
                          child: Icon(Icons.add_rounded,
                              color: Colors.white, size: 17),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniGalleryCard(GalleryItemModel item) {
    return GestureDetector(
      onTap: () => onNavigate('gallery'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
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
                    AppColors.forestDark.withValues(alpha: 0.88),
                  ],
                  stops: const [0.5, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: AppTheme.serif(size: 19, color: AppColors.creamCard),
                  ),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.sans(
                      size: 11.5,
                      color: AppColors.creamCard.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniReviewCard(ReviewModel review) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: hexToColor(review.avatarBgHex),
                child: Text(
                  review.initials,
                  style: AppTheme.sans(
                      size: 12, weight: FontWeight.w700, color: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.guestName,
                      style: AppTheme.sans(
                        size: 13.5,
                        weight: FontWeight.w700,
                        color: AppColors.forest,
                      ),
                    ),
                    Text(
                      review.guestRole,
                      style: AppTheme.sans(
                          size: 11.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              RatingStars(rating: review.rating.toDouble(), size: 13),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.comment,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.sans(
                size: 12.5, color: AppColors.textBody, height: 1.5),
          ),
        ],
      ),
    );
  }
}
