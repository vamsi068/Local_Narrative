import 'package:material_ui/material_ui.dart';
import '../models/cafe_models.dart';
import '../services/cafe_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({
    super.key,
    required this.data,
    required this.cart,
    required this.onNavigate,
    this.searchFocusNode,
  });

  final AppDataBundle data;
  final CartController cart;
  final ValueChanged<String> onNavigate;
  final FocusNode? searchFocusNode;

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String _selectedCategory = 'all';
  String _searchQuery = '';
  bool _vegOnly = false;
  bool _showAllItems = false;

  List<MenuItemModel> get _filteredItems {
    final items = widget.data.menuItems.where((item) {
      if (_selectedCategory != 'all' &&
          item.categorySlug != _selectedCategory) {
        return false;
      }
      if (_vegOnly && !item.isVeg) return false;
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        return item.name.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q) ||
            (item.badgeText?.toLowerCase().contains(q) ?? false);
      }
      return true;
    }).toList();

    // Under "All" without search, show the exact 8 featured cards unless user taps "View Full Menu"
    if (_selectedCategory == 'all' &&
        _searchQuery.trim().isEmpty &&
        !_showAllItems) {
      final featured = items.where((e) => e.isFeatured).toList();
      if (featured.isNotEmpty) return featured;
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.data.pages['menu']!;
    final settings = widget.data.settings;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1020;
    final isTablet = width >= 660;
    final items = _filteredItems;

    return Stack(
      children: [
        const Positioned(left: 0, top: 0, child: PalmShadowWatermark()),
        Column(
          children: [
            // 1. HERO SPLIT
            Padding(
              padding: EdgeInsets.only(top: isDesktop ? 26 : 16, bottom: 24),
              child: PageContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 52, child: _heroLeft(page, isDesktop)),
                          const SizedBox(width: 28),
                          Expanded(
                              flex: 48,
                              child: _heroRight(page, settings, isDesktop)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _heroLeft(page, isDesktop),
                          const SizedBox(height: 24),
                          _heroRight(page, settings, isDesktop),
                        ],
                      ),
              ),
            ),

            // 2. CATEGORY PILLS + SEARCH + VEG TOGGLE BAR
            PageContainer(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 6),
              child: isDesktop
                  ? Row(
                      children: [
                        Expanded(child: _categoryStrip()),
                        const SizedBox(width: 14),
                        SizedBox(width: 190, child: _searchBox(page)),
                        const SizedBox(width: 8),
                        _vegToggle(page),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _categoryStrip(),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _searchBox(page)),
                            const SizedBox(width: 8),
                            _vegToggle(page),
                          ],
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 18),

            // 3. 4-COLUMN MENU ITEMS GRID
            PageContainer(
              child: items.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      decoration: BoxDecoration(
                        color: AppColors.creamCard,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.search_off_rounded,
                              size: 38, color: AppColors.terracotta),
                          const SizedBox(height: 10),
                          Text(
                            'No matching menu items found.',
                            style: AppTheme.serif(size: 20),
                          ),
                        ],
                      ),
                    )
                  : _menuGrid(
                      items,
                      settings.currencySymbol,
                      columns: isDesktop ? 4 : (isTablet ? 2 : 1),
                    ),
            ),

            const SizedBox(height: 22),

            // 4. BOTTOM PROMO BANNER + DINE IN INFO CARD
            PageContainer(
              padding: const EdgeInsets.only(
                  left: 28, right: 28, bottom: 36),
              child: isDesktop
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 70,
                            child: _comboBanner(page),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            flex: 30,
                            child: _infoCard(page, settings),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        _comboBanner(page),
                        const SizedBox(height: 16),
                        _infoCard(page, settings),
                      ],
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
        const SizedBox(height: 12),
        EditorialHeadline(
          regular: page.headlineRegular,
          accent: page.headlineAccent,
          fontSize: isDesktop ? 62 : 44,
          showSwoosh: false,
          showSprig: true,
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            page.subtitle,
            style: AppTheme.sans(
                size: 14.5, color: AppColors.textBody, height: 1.55),
          ),
        ),
        const SizedBox(height: 20),
        FeatureHighlightsStrip(items: page.highlights),
      ],
    );
  }

  Widget _heroRight(
      PageSectionModel page, SiteSettingsModel settings, bool isDesktop) {
    return SizedBox(
      height: isDesktop ? 268 : 230,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            left: isDesktop ? 44 : 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(url: page.heroImageUrl),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.10),
                          Colors.black.withValues(alpha: 0.22),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    left: 86,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.creamCard.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: LocalNarrativeLogo(
                        line1: settings.brandNameLine1,
                        line2: settings.brandNameLine2,
                        scale: 0.85,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Overlapping circular latte photo on left edge
          if (page.secondaryImageUrl != null && isDesktop)
            Positioned(
              left: 0,
              bottom: 18,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 144,
                    height: 144,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.creamBg, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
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
                    right: -4,
                    bottom: 6,
                    child: TerracottaLeafBadge(size: 36),
                  ),
                ],
              ),
            ),
          // Bottom floating rating pill
          Positioned(
            left: isDesktop ? 140 : 16,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.creamCard.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded,
                      color: AppColors.starColor, size: 15),
                  const SizedBox(width: 5),
                  Text(
                    page.badgeTitle ?? settings.googleRating.toStringAsFixed(1),
                    style: AppTheme.sans(
                      size: 12.5,
                      weight: FontWeight.w700,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    page.badgeSubtitle ?? '',
                    style: AppTheme.sans(size: 12, color: AppColors.textBody),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryStrip() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: widget.data.menuCategories.map((cat) {
          final active = cat.slug == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: active ? AppColors.forest : AppColors.creamCard,
              shape: StadiumBorder(
                side: BorderSide(
                  color: active ? AppColors.forest : AppColors.border,
                ),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => setState(() => _selectedCategory = cat.slug),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        mapCafeIcon(cat.iconName),
                        size: 15,
                        color: active
                            ? AppColors.creamPill
                            : AppColors.terracotta,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        cat.name,
                        style: AppTheme.sans(
                          size: 12.5,
                          weight: active ? FontWeight.w600 : FontWeight.w500,
                          color: active ? Colors.white : AppColors.forest,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _searchBox(PageSectionModel page) {
    return SizedBox(
      height: 38,
      child: TextField(
        focusNode: widget.searchFocusNode,
        onChanged: (v) => setState(() => _searchQuery = v),
        style: AppTheme.sans(size: 12.5, color: AppColors.forest),
        decoration: InputDecoration(
          hintText: page.extra('search_placeholder'),
          hintStyle: AppTheme.sans(size: 12, color: AppColors.textMuted),
          filled: true,
          fillColor: AppColors.creamCard,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
          suffixIcon: const Icon(Icons.search_rounded,
              size: 17, color: AppColors.forest),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
    );
  }

  Widget _vegToggle(PageSectionModel page) {
    return Material(
      color: _vegOnly ? AppColors.forest : AppColors.creamCard,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => setState(() => _vegOnly = !_vegOnly),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: _vegOnly ? AppColors.forest : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.tune_rounded,
                size: 14,
                color: _vegOnly ? Colors.white : AppColors.openGreen,
              ),
              const SizedBox(width: 5),
              Text(
                page.extra('veg_filter_label'),
                style: AppTheme.sans(
                  size: 12.5,
                  weight: FontWeight.w600,
                  color: _vegOnly ? Colors.white : AppColors.forest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuGrid(List<MenuItemModel> items, String currency,
      {required int columns}) {
    final rows = <Widget>[];
    for (int i = 0; i < items.length; i += columns) {
      final slice = items.skip(i).take(columns).toList();
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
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
                  child: _menuCard(slice[idx], currency),
                ),
              );
            }),
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _menuCard(MenuItemModel item, String currency) {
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
                aspectRatio: 16 / 10,
                child: AppNetworkImage(
                  url: item.imageUrl,
                  alignment: const Alignment(0, -0.22),
                ),
              ),
              if (item.badgeText != null && item.badgeText!.isNotEmpty)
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
                      item.badgeText!,
                      style: AppTheme.sans(
                        size: 11,
                        weight: FontWeight.w600,
                        color: AppColors.forest,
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
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.serif(
                    size: 18,
                    weight: FontWeight.w600,
                    color: AppColors.forest,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    RatingStars(rating: item.rating, size: 12.5, spacing: 1),
                    const SizedBox(width: 5),
                    Text(
                      '(${item.rating.toStringAsFixed(1)})',
                      style: AppTheme.sans(
                          size: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.sans(
                    size: 11.8,
                    color: AppColors.textMuted,
                    height: 1.38,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$currency${item.price.toStringAsFixed(0)}',
                      style: AppTheme.sans(
                        size: 17,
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
                          widget.cart.addItem(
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

  Widget _comboBanner(PageSectionModel page) {
    return Container(
      constraints: const BoxConstraints(minHeight: 184),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 390,
            child: AppNetworkImage(
              url: page.extra('combo_image_url'),
              alignment: const Alignment(0.15, 0),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.forest,
                    AppColors.forest,
                    AppColors.forest.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.48, 0.78],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  page.extra('combo_eyebrow'),
                  style: AppTheme.sans(
                    size: 10.5,
                    weight: FontWeight.w600,
                    color: AppColors.creamPill.withValues(alpha: 0.8),
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 5),
                RichText(
                  text: TextSpan(
                    style: AppTheme.serif(size: 28, color: AppColors.creamCard),
                    children: [
                      TextSpan(text: '${page.extra('combo_title_regular')} '),
                      TextSpan(
                        text: page.extra('combo_title_accent'),
                        style: AppTheme.serif(
                          size: 28,
                          style: FontStyle.italic,
                          color: const Color(0xFFD68253),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  page.extra('combo_subtitle'),
                  style: AppTheme.sans(
                    size: 12.5,
                    color: AppColors.creamCard.withValues(alpha: 0.82),
                  ),
                ),
                const SizedBox(height: 12),
                ForestPillButton(
                  label: page.extra('combo_cta'),
                  light: true,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  onPressed: () => widget.onNavigate('offers'),
                ),
              ],
            ),
          ),
          // Floating cream price pill on bottom-right of combo photo
          Positioned(
            right: 18,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.creamCard,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                page.extra('combo_price_badge'),
                style: AppTheme.serif(
                  size: 19,
                  weight: FontWeight.w700,
                  color: AppColors.forest,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(PageSectionModel page, SiteSettingsModel settings) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.creamSoft.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -6,
            bottom: -6,
            child: BotanicalSprig(size: 56, opacity: 0.45),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.coffee_rounded,
                  size: 32, color: AppColors.terracotta),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      page.extra('info_card_services'),
                      style: AppTheme.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: AppColors.forest,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      settings.openingHoursLabel,
                      style: AppTheme.sans(
                          size: 12.5,
                          weight: FontWeight.w600,
                          color: AppColors.forest),
                    ),
                    Text(
                      settings.openingHoursTime,
                      style: AppTheme.sans(
                          size: 12, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 12),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _selectedCategory = 'all';
                          _showAllItems = true;
                        }),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              page.extra('info_card_cta'),
                              style: AppTheme.sans(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: AppColors.forest,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(Icons.arrow_forward_rounded,
                                size: 14, color: AppColors.forest),
                          ],
                        ),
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
