import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/cafe_models.dart';
import '../services/cafe_repository.dart';
import '../theme/app_theme.dart';
import 'botanical_widgets.dart';

/// Top Navigation Header matching every screenshot pin-to-pin
class CafeTopNavBar extends StatelessWidget {
  const CafeTopNavBar({
    super.key,
    required this.settings,
    required this.activeSlug,
    required this.onNavigate,
    required this.cartCount,
    required this.onOpenCart,
    required this.onOpenDrawer,
    this.onSearchTap,
  });

  final SiteSettingsModel settings;
  final String activeSlug;
  final ValueChanged<String> onNavigate;
  final int cartCount;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenDrawer;
  final VoidCallback? onSearchTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.creamBg,
        border: Border(
          bottom: BorderSide(color: AppColors.borderLight, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: PageContainer(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 28 : 16,
            vertical: 14,
          ),
          child: Row(
            children: [
              LocalNarrativeLogo(
                line1: settings.brandNameLine1,
                line2: settings.brandNameLine2,
                scale: isDesktop ? 1.0 : 0.9,
                onTap: () => onNavigate('home'),
              ),
              if (isDesktop) ...[
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: settings.navItems.map((item) {
                    final isActive = item.slug == activeSlug;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => onNavigate(item.slug),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                                style: AppTheme.sans(
                                  size: 13.5,
                                  weight: isActive
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: isActive
                                      ? AppColors.forest
                                      : AppColors.textBody,
                                ),
                                child: Text(item.label),
                              ),
                              const SizedBox(height: 4),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                                height: 2,
                                width: isActive ? 34 : 0,
                                decoration: BoxDecoration(
                                  color: AppColors.terracotta,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const Spacer(),
              ] else
                const Spacer(),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    tooltip: 'Your Order Bag',
                    onPressed: onOpenCart,
                    icon: const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.forest,
                      size: 20,
                    ),
                  ),
                  if (cartCount > 0)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.terracotta,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$cartCount',
                          style: AppTheme.sans(
                            size: 10,
                            weight: FontWeight.w700,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 6),
              ForestPillButton(
                label: settings.ctaButtonLabel,
                onPressed: () => onNavigate('book_table'),
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 18 : 14,
                  vertical: 9,
                ),
              ),
              if (!isDesktop) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Menu',
                  onPressed: onOpenDrawer,
                  icon: const Icon(
                    Icons.menu_rounded,
                    color: AppColors.forest,
                    size: 22,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Full Dark Forest Green Footer (matching Contact screenshot) with live Supabase newsletter subscription
class CafeFullFooter extends StatefulWidget {
  const CafeFullFooter({
    super.key,
    required this.settings,
    required this.repository,
    required this.onNavigate,
    this.showValueStrip = true,
  });

  final SiteSettingsModel settings;
  final CafeRepository repository;
  final ValueChanged<String> onNavigate;
  final bool showValueStrip;

  @override
  State<CafeFullFooter> createState() => _CafeFullFooterState();
}

class _CafeFullFooterState extends State<CafeFullFooter> {
  final _emailCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _subscribe() async {
    final email = _emailCtrl.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await widget.repository.subscribeNewsletter(email);
      _emailCtrl.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.forest,
          content: Text('Thank you for subscribing to Local Narrative updates!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final already = e.toString().toLowerCase().contains('duplicate') ||
          e.toString().contains('23505');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            already
                ? 'You are already subscribed to our newsletter!'
                : 'Could not subscribe right now. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openExternal(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final isWide = MediaQuery.sizeOf(context).width >= 880;

    return Column(
      children: [
        if (widget.showValueStrip && s.valueStrip.isNotEmpty)
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.creamCard,
              border: Border(
                top: BorderSide(color: AppColors.borderLight),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: PageContainer(
              child: Center(
                child: FeatureHighlightsStrip(items: s.valueStrip),
              ),
            ),
          ),
        Container(
          width: double.infinity,
          color: AppColors.forestDark,
          padding: const EdgeInsets.only(top: 40, bottom: 20),
          child: PageContainer(
            child: Column(
              children: [
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: _brandColumn(s)),
                      const SizedBox(width: 28),
                      Expanded(flex: 2, child: _quickLinksColumn(s)),
                      const SizedBox(width: 24),
                      Expanded(flex: 2, child: _contactColumn(s)),
                      const SizedBox(width: 24),
                      Expanded(flex: 3, child: _newsletterColumn(s)),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _brandColumn(s),
                      const SizedBox(height: 28),
                      _quickLinksColumn(s),
                      const SizedBox(height: 24),
                      _contactColumn(s),
                      const SizedBox(height: 24),
                      _newsletterColumn(s),
                    ],
                  ),
                const SizedBox(height: 32),
                Divider(
                  color: AppColors.creamCard.withValues(alpha: 0.14),
                  height: 1,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      Text(
                        s.copyrightText,
                        style: AppTheme.sans(
                          size: 12,
                          color: AppColors.creamCard.withValues(alpha: 0.65),
                        ),
                      ),
                      _buildFooterCredit(s.footerNote),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooterCredit(String note) {
    final lower = note.toLowerCase();
    const prefix = 'developed by ';
    if (lower.startsWith(prefix) && note.length > prefix.length) {
      final labelPart = note.substring(0, prefix.length);
      final brandPart = note.substring(prefix.length);
      return RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: labelPart,
              style: AppTheme.sans(
                size: 12.5,
                color: AppColors.creamCard.withValues(alpha: 0.72),
              ),
            ),
            TextSpan(
              text: brandPart,
              style: AppTheme.serif(
                size: 14.5,
                weight: FontWeight.w700,
                color: const Color(0xFFE5C675),
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      );
    }
    return Text(
      note,
      style: AppTheme.sans(
        size: 12,
        color: AppColors.creamCard.withValues(alpha: 0.65),
      ),
    );
  }

  Widget _brandColumn(SiteSettingsModel s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocalNarrativeLogo(
          line1: s.brandNameLine1,
          line2: s.brandNameLine2,
          light: true,
        ),
        const SizedBox(height: 12),
        Text(
          s.footerDescription,
          style: AppTheme.sans(
            size: 12.5,
            color: AppColors.creamCard.withValues(alpha: 0.78),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _socialCircle(Icons.camera_alt_outlined, s.instagramUrl),
            const SizedBox(width: 8),
            _socialCircle(Icons.facebook_outlined, s.facebookUrl),
            const SizedBox(width: 8),
            _socialCircle(Icons.alternate_email_rounded, s.twitterUrl),
            const SizedBox(width: 8),
            _socialCircle(Icons.play_arrow_outlined, s.youtubeUrl),
          ],
        ),
      ],
    );
  }

  Widget _socialCircle(IconData icon, String url) {
    return InkWell(
      onTap: () => _openExternal(url),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.creamCard.withValues(alpha: 0.32),
          ),
        ),
        child: Icon(icon, size: 14, color: AppColors.creamCard),
      ),
    );
  }

  Widget _quickLinksColumn(SiteSettingsModel s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Links',
          style: AppTheme.serif(
            size: 16,
            color: AppColors.creamCard,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          children: s.navItems.map((item) {
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => widget.onNavigate(item.slug),
                child: Text(
                  item.label,
                  style: AppTheme.sans(
                    size: 12.5,
                    color: AppColors.creamCard.withValues(alpha: 0.8),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _contactColumn(SiteSettingsModel s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contact',
          style: AppTheme.serif(size: 16, color: AppColors.creamCard),
        ),
        const SizedBox(height: 12),
        _contactLine(Icons.location_on_outlined, s.addressLine),
        const SizedBox(height: 8),
        _contactLine(Icons.phone_outlined, s.phonePrimary),
        const SizedBox(height: 8),
        _contactLine(Icons.mail_outline_rounded, s.emailPrimary),
      ],
    );
  }

  Widget _contactLine(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.creamCard.withValues(alpha: 0.78)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTheme.sans(
              size: 12.5,
              color: AppColors.creamCard.withValues(alpha: 0.82),
            ),
          ),
        ),
      ],
    );
  }

  Widget _newsletterColumn(SiteSettingsModel s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.newsletterTitle,
          style: AppTheme.serif(size: 18, color: AppColors.creamCard),
        ),
        const SizedBox(height: 4),
        Text(
          s.newsletterSubtitle,
          style: AppTheme.sans(
            size: 12.5,
            color: AppColors.creamCard.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: AppColors.creamCard.withValues(alpha: 0.25),
            ),
            color: AppColors.forest.withValues(alpha: 0.6),
          ),
          padding: const EdgeInsets.only(left: 16, right: 4, top: 3, bottom: 3),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _emailCtrl,
                  style: AppTheme.sans(size: 13, color: AppColors.creamCard),
                  decoration: InputDecoration(
                    hintText: s.newsletterPlaceholder,
                    hintStyle: AppTheme.sans(
                      size: 12.5,
                      color: AppColors.creamCard.withValues(alpha: 0.55),
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: _submitting ? null : _subscribe,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.terracotta,
                  foregroundColor: AppColors.creamCard,
                  elevation: 0,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s.newsletterButtonLabel,
                            style: AppTheme.sans(
                              size: 12.5,
                              weight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(Icons.arrow_forward_rounded, size: 13),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Minimal inline footer bar used on Book a Table, Gallery, and Offers pages
class CafeCompactFooterBar extends StatelessWidget {
  const CafeCompactFooterBar({
    super.key,
    required this.settings,
    required this.onNavigate,
    this.onBackToTop,
  });

  final SiteSettingsModel settings;
  final ValueChanged<String> onNavigate;
  final VoidCallback? onBackToTop;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.creamBg,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: PageContainer(
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 20,
          runSpacing: 10,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${settings.brandNameLine1} ${settings.brandNameLine2}  —  ${settings.tagline}',
                  style: AppTheme.sans(
                    size: 11,
                    weight: FontWeight.w600,
                    color: AppColors.textMuted,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.eco_outlined,
                    size: 14, color: AppColors.terracotta),
              ],
            ),
            Wrap(
              spacing: 18,
              children: settings.navItems.take(5).map((n) {
                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => onNavigate(n.slug),
                    child: Text(
                      n.label,
                      style: AppTheme.sans(
                        size: 12.5,
                        color: AppColors.textBody,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            Wrap(
              spacing: 14,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '• ${settings.openingHoursLabel}  •  ${settings.openingHoursTime}',
                  style: AppTheme.sans(size: 12, color: AppColors.textBody),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.creamCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.phone_outlined,
                          size: 13, color: AppColors.forest),
                      const SizedBox(width: 6),
                      Text(
                        settings.phonePrimary,
                        style: AppTheme.sans(
                          size: 12,
                          weight: FontWeight.w500,
                          color: AppColors.forest,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onBackToTop != null)
                  TextButton(
                    onPressed: onBackToTop,
                    child: Text(
                      'Back to Top ↑',
                      style: AppTheme.sans(
                        size: 12,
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
    );
  }
}
