import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/cafe_models.dart';
import '../services/cafe_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({
    super.key,
    required this.data,
    required this.repository,
    required this.onReviewAdded,
    required this.onReviewLiked,
  });

  final AppDataBundle data;
  final CafeRepository repository;
  final ValueChanged<ReviewModel> onReviewAdded;
  final ValueChanged<int> onReviewLiked;

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  final Set<int> _likedIds = {};

  Future<void> _handleLike(ReviewModel review) async {
    if (_likedIds.contains(review.id)) return;
    setState(() => _likedIds.add(review.id));
    widget.onReviewLiked(review.id);
    try {
      await widget.repository.likeReview(review.id);
    } catch (_) {
      // Keep UI responsive
    }
  }

  Future<void> _openWriteReviewDialog() async {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final commentCtrl = TextEditingController();
    int rating = 5;
    String tag = 'Ambience';
    bool submitting = false;
    final tags = ['Ambience', 'Coffee', 'Food', 'Seating', 'Service', 'Vibe'];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Dialog(
            backgroundColor: AppColors.creamCard,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Share Your Story',
                              style: AppTheme.serif(size: 24)),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(Icons.close_rounded,
                                color: AppColors.forest),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Your Rating',
                          style: AppTheme.sans(
                              size: 13,
                              weight: FontWeight.w600,
                              color: AppColors.forest)),
                      const SizedBox(height: 6),
                      Row(
                        children: List.generate(5, (i) {
                          final starVal = i + 1;
                          return IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 34),
                            onPressed: () =>
                                setModalState(() => rating = starVal),
                            icon: Icon(
                              starVal <= rating
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: AppColors.starColor,
                              size: 30,
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Your Name',
                          hintText: 'e.g. Aarav Sharma',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: roleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Who are you? (Optional)',
                          hintText: 'e.g. Regular Guest, Designer, Student',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text('What stood out?',
                          style: AppTheme.sans(
                              size: 13,
                              weight: FontWeight.w600,
                              color: AppColors.forest)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: tags.map((t) {
                          final active = t == tag;
                          return ChoiceChip(
                            label: Text(t),
                            selected: active,
                            selectedColor: AppColors.forest,
                            labelStyle: AppTheme.sans(
                              size: 12,
                              color: active ? Colors.white : AppColors.forest,
                            ),
                            onSelected: (_) => setModalState(() => tag = t),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: commentCtrl,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Your Experience',
                          hintText:
                              'Tell us about your coffee, food, or courtyard evening...',
                        ),
                      ),
                      const SizedBox(height: 18),
                      ForestPillButton(
                        label: 'Publish Review',
                        fullWidth: true,
                        loading: submitting,
                        onPressed: () async {
                          if (nameCtrl.text.trim().length < 2 ||
                              commentCtrl.text.trim().length < 5) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Please enter your name and a short review.'),
                              ),
                            );
                            return;
                          }
                          setModalState(() => submitting = true);
                          try {
                            final created =
                                await widget.repository.submitReview(
                              guestName: nameCtrl.text,
                              guestRole: roleCtrl.text,
                              rating: rating,
                              comment: commentCtrl.text,
                              tagLabel: tag,
                            );
                            widget.onReviewAdded(created);
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: AppColors.forest,
                                content: Text(
                                    'Thank you! Your review is now live.'),
                              ),
                            );
                          } catch (e) {
                            setModalState(() => submitting = false);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('Could not submit review: $e')),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.data.pages['reviews']!;
    final settings = widget.data.settings;
    final reviews = widget.data.reviews;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 980;
    final isTablet = width >= 680;

    return Stack(
      children: [
        const Positioned(left: 0, top: 0, child: PalmShadowWatermark()),
        Column(
          children: [
            // HERO SPLIT SECTION
            Padding(
              padding: EdgeInsets.only(top: isDesktop ? 28 : 18, bottom: 26),
              child: PageContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 52, child: _heroLeft(page, isDesktop)),
                          const SizedBox(width: 36),
                          Expanded(
                              flex: 48,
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

            // MAIN GRID: OVERALL RATING SIDEBAR + 3x2 REVIEW CARDS
            PageContainer(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 248,
                          child: _overallRatingCard(page, settings),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: _reviewsGrid(reviews, crossAxisCount: 3),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _overallRatingCard(page, settings),
                        const SizedBox(height: 20),
                        _reviewsGrid(reviews,
                            crossAxisCount: isTablet ? 2 : 1),
                      ],
                    ),
            ),

            const SizedBox(height: 24),

            // BOTTOM CTA BANNER
            PageContainer(
              padding: const EdgeInsets.only(
                  left: 28, right: 28, top: 4, bottom: 36),
              child: _bottomCtaBanner(page, settings, isDesktop),
            ),
          ],
        ),
      ],
    );
  }

  Widget _heroLeft(PageSectionModel page, bool isDesktop) {
    final avatars = page.extraStringList('social_avatars');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(
          text: page.eyebrow,
          showLeadingDash: true,
          showTrailingLine: true,
        ),
        const SizedBox(height: 16),
        EditorialHeadline(
          regular: page.headlineRegular,
          accent: page.headlineAccent,
          fontSize: isDesktop ? 50 : 36,
          showSwoosh: true,
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            page.subtitle,
            style: AppTheme.sans(
                size: 14.5, color: AppColors.textBody, height: 1.55),
          ),
        ),
        const SizedBox(height: 22),
        FeatureHighlightsStrip(items: page.highlights),
        const SizedBox(height: 22),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 14,
          runSpacing: 10,
          children: [
            if (avatars.isNotEmpty)
              SizedBox(
                width: (avatars.length * 24.0) + 18,
                height: 38,
                child: Stack(
                  children: List.generate(avatars.length, (i) {
                    return Positioned(
                      left: i * 24.0,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.creamBg, width: 2),
                        ),
                        child: ClipOval(
                          child: AppNetworkImage(
                            url: avatars[i],
                            width: 36,
                            height: 36,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RatingStars(size: 15),
                const SizedBox(height: 3),
                Text(
                  page.extra('social_proof_title'),
                  style: AppTheme.sans(
                    size: 12.5,
                    weight: FontWeight.w600,
                    color: AppColors.forest,
                  ),
                ),
                Text(
                  page.extra('social_proof_subtitle'),
                  style: AppTheme.sans(size: 11.5, color: AppColors.textMuted),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _heroRight(
      PageSectionModel page, SiteSettingsModel settings, bool isDesktop) {
    return SizedBox(
      height: isDesktop ? 420 : 340,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(
                    url: page.heroImageUrl,
                    alignment: const Alignment(0, -0.22),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.06),
                          Colors.black.withValues(alpha: 0.22),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Floating Google Rating glass card (bottom-left)
          Positioned(
            left: 18,
            bottom: 18,
            child: Container(
              width: 220,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.creamCard.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  const Positioned(
                    right: 0,
                    top: 0,
                    child: BotanicalSprig(size: 32, opacity: 0.45),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const RatingStars(size: 16),
                      const SizedBox(height: 6),
                      Text(
                        settings.googleRating.toStringAsFixed(1),
                        style: AppTheme.serif(
                          size: 42,
                          weight: FontWeight.w500,
                          color: AppColors.forest,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        page.badgeTitle ?? '',
                        style: AppTheme.sans(
                          size: 13,
                          weight: FontWeight.w600,
                          color: AppColors.forest,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        page.badgeSubtitle ?? '',
                        style: AppTheme.sans(
                          size: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Overlapping circular latte photo badge (bottom-right)
          if (page.secondaryImageUrl != null)
            Positioned(
              right: 16,
              bottom: -14,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 118,
                    height: 118,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.creamBg, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: AppNetworkImage(url: page.secondaryImageUrl!),
                    ),
                  ),
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: TerracottaLeafBadge(size: 32),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _overallRatingCard(
      PageSectionModel page, SiteSettingsModel settings) {
    final bars = (page.extraData['rating_bars'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.forest.withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -8,
            child: BotanicalSprig(
              size: 76,
              color: AppColors.creamCard,
              opacity: 0.12,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                page.extra('overall_label'),
                style: AppTheme.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  color: AppColors.creamCard.withValues(alpha: 0.78),
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                settings.googleRating.toStringAsFixed(1),
                style: AppTheme.serif(
                  size: 54,
                  color: AppColors.creamPill,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              const RatingStars(size: 16),
              const SizedBox(height: 6),
              Text(
                page.extra('overall_based_on'),
                style: AppTheme.sans(
                  size: 12,
                  color: AppColors.creamCard.withValues(alpha: 0.78),
                ),
              ),
              const SizedBox(height: 18),
              ...bars.map((b) {
                final stars = (b['stars'] as num? ?? 5).toInt();
                final pct = (b['percent'] as num? ?? 0.5).toDouble();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text(
                          '$stars ★',
                          style: AppTheme.sans(
                            size: 11.5,
                            color: AppColors.creamCard.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct.clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor:
                                AppColors.creamCard.withValues(alpha: 0.14),
                            valueColor: AlwaysStoppedAnimation(
                              stars == 5
                                  ? AppColors.terracotta
                                  : AppColors.creamPill,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 18),
              Divider(color: AppColors.creamCard.withValues(alpha: 0.14)),
              const SizedBox(height: 14),
              Text(
                page.extra('sidebar_quote'),
                style: AppTheme.serif(
                  size: 14.5,
                  color: AppColors.creamCard.withValues(alpha: 0.92),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                page.extra('sidebar_quote_author'),
                style: AppTheme.sans(
                  size: 11.5,
                  color: AppColors.creamCard.withValues(alpha: 0.70),
                ),
              ),
              const SizedBox(height: 18),
              ForestPillButton(
                label: page.extra('write_review_cta'),
                outlined: true,
                light: true,
                fullWidth: true,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                onPressed: _openWriteReviewDialog,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reviewsGrid(List<ReviewModel> reviews,
      {required int crossAxisCount}) {
    final rows = <Widget>[];
    for (int i = 0; i < reviews.length; i += crossAxisCount) {
      final slice = reviews.skip(i).take(crossAxisCount).toList();
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(crossAxisCount, (colIdx) {
              if (colIdx >= slice.length) {
                return const Expanded(child: SizedBox());
              }
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: colIdx == 0 ? 0 : 8,
                    right: colIdx == crossAxisCount - 1 ? 0 : 8,
                    bottom: 16,
                  ),
                  child: _reviewCard(slice[colIdx]),
                ),
              );
            }),
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _reviewCard(ReviewModel review) {
    final liked = _likedIds.contains(review.id);
    final roleLine = review.visitLabel.isNotEmpty
        ? '${review.guestRole} • ${review.visitLabel}'
        : review.guestRole;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.forest.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top header: Avatar + Name + Google G badge
          Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: hexToColor(review.avatarBgHex),
                child: Text(
                  review.initials,
                  style: AppTheme.sans(
                    size: 13,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.guestName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.sans(
                        size: 13.5,
                        weight: FontWeight.w700,
                        color: AppColors.forest,
                      ),
                    ),
                    Text(
                      roleLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.sans(
                        size: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const _GoogleBadge(),
            ],
          ),
          const SizedBox(height: 12),
          // Stars + Comment + Side Photo
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RatingStars(rating: review.rating.toDouble(), size: 13.5),
                      const SizedBox(height: 8),
                      Text(
                        review.comment,
                        style: AppTheme.sans(
                          size: 12,
                          color: AppColors.textBody,
                          height: 1.48,
                        ),
                      ),
                    ],
                  ),
                ),
                if (review.photoUrl != null && review.photoUrl!.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  AppNetworkImage(
                    url: review.photoUrl!,
                    width: 84,
                    height: 84,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Bottom row: Posted ago + Tag pill with heart
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                review.postedAgoLabel,
                style: AppTheme.sans(size: 11, color: AppColors.textMuted),
              ),
              InkWell(
                onTap: () => _handleLike(review),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: liked ? AppColors.terracottaSoft : AppColors.creamBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: liked
                          ? AppColors.terracotta.withValues(alpha: 0.4)
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        review.tagLabel,
                        style: AppTheme.sans(
                          size: 11,
                          weight: FontWeight.w500,
                          color: AppColors.forest,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        liked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 13,
                        color: AppColors.terracotta,
                      ),
                      if (review.likesCount > 0) ...[
                        const SizedBox(width: 3),
                        Text(
                          '${review.likesCount}',
                          style: AppTheme.sans(
                            size: 10.5,
                            weight: FontWeight.w600,
                            color: AppColors.terracotta,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bottomCtaBanner(
      PageSectionModel page, SiteSettingsModel settings, bool isDesktop) {
    final bannerImg = page.extra('banner_image_url');
    return Container(
      decoration: BoxDecoration(
        color: AppColors.creamSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: isDesktop
          ? ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 126),
              child: Stack(
                children: [
                  if (bannerImg.isNotEmpty)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 640,
                      child: AppNetworkImage(
                        url: bannerImg,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.15),
                      ),
                    ),
                  // Seamless full-banner gradient (no center split seam!)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.05),
                            AppColors.forest.withValues(alpha: 0.88),
                            AppColors.forest.withValues(alpha: 0.78),
                            AppColors.creamSoft,
                            AppColors.creamSoft,
                          ],
                          stops: const [0.0, 0.21, 0.39, 0.54, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 52,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 215, right: 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  page.extra('banner_title'),
                                  style: AppTheme.serif(
                                    size: 23,
                                    color: AppColors.creamCard,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  page.extra('banner_subtitle'),
                                  style: AppTheme.sans(
                                    size: 12.5,
                                    color: AppColors.creamCard
                                        .withValues(alpha: 0.88),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 48,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                RichText(
                                  textAlign: TextAlign.center,
                                  text: TextSpan(
                                    style: AppTheme.serif(
                                      size: 22,
                                      color: AppColors.forest,
                                    ),
                                    children: [
                                      TextSpan(
                                        text:
                                            '${page.extra('banner_right_regular')} ',
                                      ),
                                      TextSpan(
                                        text: page.extra('banner_right_accent'),
                                        style: AppTheme.serif(
                                          size: 22,
                                          style: FontStyle.italic,
                                          color: AppColors.terracotta,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 12,
                                  runSpacing: 8,
                                  children: [
                                    ForestPillButton(
                                      label: page.extra('banner_primary_cta'),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 18, vertical: 10),
                                      onPressed: _openWriteReviewDialog,
                                    ),
                                    ForestPillButton(
                                      label: page.extra('banner_secondary_cta'),
                                      outlined: true,
                                      showArrow: false,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 18, vertical: 10),
                                      onPressed: () async {
                                        final uri = Uri.tryParse(
                                            settings.googleReviewUrl);
                                        if (uri != null) {
                                          await launchUrl(
                                            uri,
                                            mode:
                                                LaunchMode.externalApplication,
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Text(
                    page.extra('banner_title'),
                    textAlign: TextAlign.center,
                    style: AppTheme.serif(size: 24, color: AppColors.forest),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    page.extra('banner_subtitle'),
                    textAlign: TextAlign.center,
                    style: AppTheme.sans(size: 13, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      ForestPillButton(
                        label: page.extra('banner_primary_cta'),
                        onPressed: _openWriteReviewDialog,
                      ),
                      ForestPillButton(
                        label: page.extra('banner_secondary_cta'),
                        outlined: true,
                        showArrow: false,
                        onPressed: () async {
                          final uri = Uri.tryParse(settings.googleReviewUrl);
                          if (uri != null) {
                            await launchUrl(uri,
                                mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _GoogleBadge extends StatelessWidget {
  const _GoogleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      child: Text(
        'G',
        style: AppTheme.sans(
          size: 17,
          weight: FontWeight.w800,
          color: const Color(0xFF4285F4),
        ),
      ),
    );
  }
}
