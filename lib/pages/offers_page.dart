import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/cafe_models.dart';
import '../services/cafe_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

class OffersPage extends StatelessWidget {
  const OffersPage({
    super.key,
    required this.data,
    required this.cart,
    required this.onNavigate,
    required this.onBookEvent,
  });

  final AppDataBundle data;
  final CartController cart;
  final ValueChanged<String> onNavigate;
  final VoidCallback onBookEvent;

  @override
  Widget build(BuildContext context) {
    final page = data.pages['offers']!;
    final settings = data.settings;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1000;
    final isTablet = width >= 660;

    return Stack(
      children: [
        const Positioned(left: 0, top: 0, child: PalmShadowWatermark()),
        Column(
          children: [
            // 1. HERO SPLIT
            Padding(
              padding: EdgeInsets.only(top: isDesktop ? 26 : 16, bottom: 26),
              child: PageContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                              flex: 48, child: _heroLeft(page, isDesktop)),
                          const SizedBox(width: 30),
                          Expanded(
                              flex: 52,
                              child: _heroRight(context, page, isDesktop)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _heroLeft(page, isDesktop),
                          const SizedBox(height: 24),
                          _heroRight(context, page, isDesktop),
                        ],
                      ),
              ),
            ),

            // 2. CAFÉ OFFERS & COMBOS HEADER
            PageContainer(
              padding: const EdgeInsets.only(
                  left: 28, right: 28, top: 8, bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EyebrowLabel(
                          text: page.extra('combos_eyebrow'),
                          showTrailingLine: false,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                page.extra('combos_title'),
                                style: AppTheme.serif(
                                  size: isDesktop ? 36 : 28,
                                  color: AppColors.forest,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const BotanicalSprig(size: 32, opacity: 0.55),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isDesktop)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: 260,
                          child: Text(
                            page.extra('combos_subtitle'),
                            textAlign: TextAlign.right,
                            style: AppTheme.sans(
                                size: 12.5,
                                color: AppColors.textMuted,
                                height: 1.4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => onNavigate('menu'),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  page.extra('combos_cta'),
                                  style: AppTheme.sans(
                                    size: 13,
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
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // 3. 4-COLUMN OFFERS GRID
            PageContainer(
              child: _offersGrid(
                context,
                data.offers,
                settings.currencySymbol,
                columns: isDesktop ? 4 : (isTablet ? 2 : 1),
              ),
            ),

            const SizedBox(height: 22),

            // 4. 3-COLUMN EVENTS ROW
            PageContainer(
              padding: const EdgeInsets.only(left: 28, right: 28, bottom: 32),
              child: isDesktop
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: List.generate(data.events.length, (i) {
                          return Expanded(
                            flex: i == 1 ? 36 : 32,
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: i == 0 ? 0 : 8,
                                right: i == data.events.length - 1 ? 0 : 8,
                              ),
                              child: _eventCard(data.events[i], settings),
                            ),
                          );
                        }),
                      ),
                    )
                  : Column(
                      children: data.events
                          .map((ev) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _eventCard(ev, settings),
                              ))
                          .toList(),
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
            const SizedBox(height: 12),
            EditorialHeadline(
              regular: page.headlineRegular,
              accent: page.headlineAccent,
              suffix: page.headlineSuffix,
              fontSize: isDesktop ? 52 : 36,
              showSwoosh: false,
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Text(
                page.subtitle,
                style: AppTheme.sans(
                  size: 14,
                  color: AppColors.textBody,
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                ForestPillButton(
                  label: page.extra('primary_cta'),
                  onPressed: () => onNavigate('menu'),
                ),
                ForestPillButton(
                  label: page.extra('secondary_cta'),
                  outlined: true,
                  showArrow: false,
                  onPressed: onBookEvent,
                ),
              ],
            ),
            const SizedBox(height: 22),
            FeatureHighlightsStrip(items: page.highlights),
          ],
        ),
        if (isDesktop)
          const Positioned(
            right: 8,
            top: 96,
            child: BotanicalSprig(size: 74, opacity: 0.42),
          ),
      ],
    );
  }

  Widget _heroRight(
      BuildContext context, PageSectionModel page, bool isDesktop) {
    final promoCode = page.extra('promo_code');
    return SizedBox(
      height: isDesktop ? 356 : 290,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: AppNetworkImage(
              url: page.heroImageUrl,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          // Top-right "New Offers / Every Friday" floating pill
          if (page.badgeTitle != null)
            Positioned(
              right: 16,
              top: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.creamCard.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.starColor, size: 18),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          page.badgeTitle!,
                          style: AppTheme.sans(
                            size: 12.5,
                            weight: FontWeight.w700,
                            color: AppColors.forest,
                          ),
                        ),
                        Text(
                          page.badgeSubtitle ?? '',
                          style: AppTheme.sans(
                              size: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          // Bottom-left floating promo coupon card ("Flat 20% Off on Combos" + Copy)
          Positioned(
            left: 16,
            bottom: 16,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 266,
                  padding: const EdgeInsets.fromLTRB(18, 20, 16, 16),
                  decoration: BoxDecoration(
                    color: AppColors.creamCard.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 44),
                        child: Text(
                          page.extra('promo_eyebrow'),
                          style: AppTheme.sans(
                            size: 12,
                            weight: FontWeight.w600,
                            color: AppColors.terracotta,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        page.extra('promo_title'),
                        style: AppTheme.serif(
                          size: 20,
                          weight: FontWeight.w600,
                          color: AppColors.forest,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '${page.extra('promo_code_prefix')} ',
                            style: AppTheme.sans(
                                size: 12, color: AppColors.textMuted),
                          ),
                          Text(
                            promoCode,
                            style: AppTheme.sans(
                              size: 12.5,
                              weight: FontWeight.w700,
                              color: AppColors.forest,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const Spacer(),
                          OutlinedButton(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: promoCode));
                              cart.applyPromo(promoCode);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: AppColors.forest,
                                  content: Text(
                                      'Promo code $promoCode copied & applied to your bag!'),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.forest,
                              side: const BorderSide(color: AppColors.border),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              minimumSize: const Size(0, 28),
                            ),
                            child: Text(
                              page.extra('promo_copy_label'),
                              style: AppTheme.sans(
                                size: 11.5,
                                weight: FontWeight.w600,
                                color: AppColors.forest,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 12,
                  top: -16,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.terracotta,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.creamCard, width: 2),
                    ),
                    child: const Icon(Icons.card_giftcard_outlined,
                        color: Colors.white, size: 22),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _offersGrid(BuildContext context, List<OfferModel> offers,
      String currency,
      {required int columns}) {
    final rows = <Widget>[];
    for (int i = 0; i < offers.length; i += columns) {
      final slice = offers.skip(i).take(columns).toList();
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(columns, (idx) {
              if (idx >= slice.length) {
                return const Expanded(child: SizedBox());
              }
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: idx == 0 ? 0 : 8,
                    right: idx == columns - 1 ? 0 : 8,
                  ),
                  child: _offerCard(context, slice[idx], currency),
                ),
              );
            }),
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _offerCard(BuildContext context, OfferModel offer, String currency) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.forest.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9.5,
                child: AppNetworkImage(url: offer.imageUrl),
              ),
              Positioned(
                left: 10,
                top: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.creamCard.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    offer.badgeText,
                    style: AppTheme.sans(
                      size: 10,
                      weight: FontWeight.w700,
                      color: AppColors.forest,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.serif(
                    size: 18,
                    weight: FontWeight.w600,
                    color: AppColors.forest,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  offer.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.sans(
                    size: 12,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (offer.originalPrice != null)
                            Text(
                              '$currency${offer.originalPrice!.toStringAsFixed(0)}',
                              style: AppTheme.sans(
                                size: 13,
                                color: AppColors.textMuted,
                              ).copyWith(
                                  decoration: TextDecoration.lineThrough),
                            ),
                          Text(
                            offer.offerPrice != null
                                ? '$currency${offer.offerPrice!.toStringAsFixed(0)}'
                                : (offer.priceLabel ?? ''),
                            style: AppTheme.sans(
                              size: 18,
                              weight: FontWeight.w700,
                              color: AppColors.forest,
                            ),
                          ),
                          if (offer.savingsBadge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.terracotta,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                offer.savingsBadge!,
                                style: AppTheme.sans(
                                  size: 10.5,
                                  weight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          if (offer.footnoteText != null)
                            Text(
                              offer.footnoteText!,
                              style: AppTheme.sans(
                                  size: 11, color: AppColors.textMuted),
                            ),
                        ],
                      ),
                    ),
                    Material(
                      color: AppColors.forest,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          if (offer.offerPrice != null) {
                            cart.addItem(
                              id: 'offer_${offer.id}',
                              name: offer.title,
                              price: offer.offerPrice!,
                              imageUrl: offer.imageUrl,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                duration: const Duration(seconds: 1),
                                backgroundColor: AppColors.forest,
                                content: Text('${offer.title} added to bag!'),
                              ),
                            );
                          } else if (offer.promoCode != null) {
                            cart.applyPromo(offer.promoCode!);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppColors.forest,
                                content: Text(
                                    '${offer.title} (${offer.promoCode}) applied to your bag!'),
                              ),
                            );
                          }
                        },
                        child: const SizedBox(
                          width: 30,
                          height: 30,
                          child: Icon(Icons.add_rounded,
                              color: Colors.white, size: 18),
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

  Widget _eventCard(EventCardModel ev, SiteSettingsModel settings) {
    if (ev.cardStyle == 'photo_dark') {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 284),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              if (ev.imageUrl != null)
                Positioned.fill(child: AppNetworkImage(url: ev.imageUrl!)),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.2),
                        Colors.black.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      ev.eyebrow,
                      style: AppTheme.sans(
                        size: 10.5,
                        weight: FontWeight.w600,
                        color: AppColors.creamPill,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      ev.title,
                      style:
                          AppTheme.serif(size: 25, color: AppColors.creamCard),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      ev.description,
                      style: AppTheme.sans(
                        size: 12,
                        color: AppColors.creamCard.withValues(alpha: 0.85),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (ev.schedulePill != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.creamCard,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              ev.schedulePill!,
                              style: AppTheme.sans(
                                size: 11.5,
                                weight: FontWeight.w600,
                                color: AppColors.forest,
                              ),
                            ),
                          ),
                        InkWell(
                          onTap: onBookEvent,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: AppColors.creamCard,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_forward_rounded,
                                size: 16, color: AppColors.forest),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (ev.cardStyle == 'celebrate_light') {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 284),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              if (ev.imageUrl != null)
                Positioned.fill(child: AppNetworkImage(url: ev.imageUrl!)),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.creamCard.withValues(alpha: 0.96),
                        AppColors.creamCard.withValues(alpha: 0.88),
                        AppColors.creamCard.withValues(alpha: 0.14),
                      ],
                      stops: const [0.0, 0.56, 1.0],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.creamSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            ev.eyebrow,
                            style: AppTheme.sans(
                              size: 10,
                              weight: FontWeight.w700,
                              color: AppColors.forest,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ev.title,
                          style:
                              AppTheme.serif(size: 22, color: AppColors.forest),
                        ),
                        const SizedBox(height: 5),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 270),
                          child: Text(
                            ev.description,
                            style: AppTheme.sans(
                                size: 11.8,
                                color: AppColors.textBody,
                                height: 1.4),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...ev.highlights.map((h) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.check_box_outlined,
                                      size: 13, color: AppColors.terracotta),
                                  const SizedBox(width: 6),
                                  Text(
                                    h,
                                    style: AppTheme.sans(
                                        size: 11.5, color: AppColors.forest),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (ev.ctaLabel != null)
                      ForestPillButton(
                        label: ev.ctaLabel!,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 9),
                        onPressed: onBookEvent,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // forest_solid ("Your Story, Our Space.")
    return Container(
      constraints: const BoxConstraints(minHeight: 284),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -10,
            child: BotanicalSprig(
              size: 80,
              color: AppColors.creamCard,
              opacity: 0.14,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ev.eyebrow,
                    style: AppTheme.sans(
                      size: 10.5,
                      weight: FontWeight.w600,
                      color: AppColors.creamPill.withValues(alpha: 0.8),
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ev.title,
                    style:
                        AppTheme.serif(size: 24, color: AppColors.creamCard),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ev.description,
                    style: AppTheme.sans(
                      size: 11.8,
                      color: AppColors.creamCard.withValues(alpha: 0.82),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _darkInfoLine(
                      Icons.location_on_outlined, settings.shortAddress),
                  const SizedBox(height: 5),
                  _darkInfoLine(Icons.schedule_outlined,
                      '${settings.openingHoursLabel} • ${settings.openingHoursTime}'),
                  const SizedBox(height: 5),
                  _darkInfoLine(Icons.phone_outlined, settings.phonePrimary),
                ],
              ),
              const SizedBox(height: 16),
              if (ev.ctaLabel != null)
                ForestPillButton(
                  label: ev.ctaLabel!,
                  light: true,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  onPressed: onBookEvent,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _darkInfoLine(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 13, color: AppColors.creamPill),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.sans(
              size: 11.2,
              color: AppColors.creamCard.withValues(alpha: 0.88),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
