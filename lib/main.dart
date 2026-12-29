import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/supabase_config.dart';
import 'models/cafe_models.dart';
import 'pages/about_page.dart';
import 'pages/book_table_page.dart';
import 'pages/contact_page.dart';
import 'pages/gallery_page.dart';
import 'pages/home_page.dart';
import 'pages/menu_page.dart';
import 'pages/offers_page.dart';
import 'pages/reviews_page.dart';
import 'services/cafe_repository.dart';
import 'theme/app_theme.dart';
import 'widgets/botanical_widgets.dart';
import 'widgets/cafe_shell.dart';
import 'widgets/cart_modal.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.projectUrl,
    publishableKey: SupabaseConfig.publishableKey,
  );

  runApp(const LocalNarrativeApp());
}

class LocalNarrativeApp extends StatelessWidget {
  const LocalNarrativeApp({super.key, this.repository});

  final CafeRepository? repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Local Narrative Café',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: CafeRootShell(repository: repository ?? CafeRepository()),
    );
  }
}

class CafeRootShell extends StatefulWidget {
  const CafeRootShell({super.key, required this.repository});

  final CafeRepository repository;

  @override
  State<CafeRootShell> createState() => _CafeRootShellState();
}

class _CafeRootShellState extends State<CafeRootShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scrollController = ScrollController();
  final _menuSearchFocus = FocusNode();
  final _cart = CartController();

  AppDataBundle? _data;
  Object? _error;
  bool _loading = true;
  String _activeSlug = 'about';
  String? _contactPrefillSubject;

  @override
  void initState() {
    super.initState();
    _loadFromSupabase();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _menuSearchFocus.dispose();
    _cart.dispose();
    super.dispose();
  }

  Future<void> _loadFromSupabase() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bundle = await widget.repository.loadAll();
      if (!mounted) return;
      setState(() {
        _data = bundle;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _navigateTo(String slug, {String? contactSubject}) {
    if (slug != _activeSlug || contactSubject != _contactPrefillSubject) {
      setState(() {
        _activeSlug = slug;
        _contactPrefillSubject = contactSubject;
      });
    }
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _handleReviewAdded(ReviewModel review) {
    final current = _data;
    if (current == null) return;
    setState(() {
      _data = current.copyWith(reviews: [review, ...current.reviews]);
    });
  }

  void _handleReviewLiked(int reviewId) {
    final current = _data;
    if (current == null) return;
    setState(() {
      _data = current.copyWith(
        reviews: current.reviews
            .map((r) =>
                r.id == reviewId ? r.copyWith(likesCount: r.likesCount + 1) : r)
            .toList(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.creamBg,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LocalNarrativeLogo(
                line1: 'LOCAL',
                line2: 'NARRATIVE',
                scale: 1.7,
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: 140,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const LinearProgressIndicator(
                    minHeight: 2.5,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation(AppColors.terracotta),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null || _data == null) {
      return Scaffold(
        backgroundColor: AppColors.creamBg,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.creamCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.storage_rounded,
                      size: 42, color: AppColors.terracotta),
                  const SizedBox(height: 14),
                  Text(
                    'Supabase Database Not Ready',
                    textAlign: TextAlign.center,
                    style: AppTheme.serif(size: 26, color: AppColors.forest),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Run supabase/local_narrative_schema.sql in your Supabase SQL Editor for project imgbfimjsjbyuayzomfh, then tap Retry.',
                    textAlign: TextAlign.center,
                    style: AppTheme.sans(size: 13.5, color: AppColors.textBody),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.creamBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '$_error',
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTheme.sans(size: 11.5, color: AppColors.textMuted),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ForestPillButton(
                    label: 'Retry Connection',
                    onPressed: _loadFromSupabase,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final bundle = _data!;
    final settings = bundle.settings;

    return ListenableBuilder(
      listenable: _cart,
      builder: (context, _) {
        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.creamBg,
          endDrawer: _buildDrawer(settings),
          body: Column(
            children: [
              CafeTopNavBar(
                settings: settings,
                activeSlug: _activeSlug,
                onNavigate: (slug) => _navigateTo(slug),
                cartCount: _cart.totalCount,
                onOpenCart: () => showCartModal(
                  context: context,
                  cart: _cart,
                  settings: settings,
                  repository: widget.repository,
                ),
                onOpenDrawer: () => _scaffoldKey.currentState?.openEndDrawer(),
                onSearchTap: () => _menuSearchFocus.requestFocus(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  child: Column(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 380),
                        reverseDuration: const Duration(milliseconds: 200),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              ...previousChildren,
                              ?currentChild,
                            ],
                          );
                        },
                        transitionBuilder: (child, animation) {
                          final slide = Tween<Offset>(
                            begin: const Offset(0, 0.015),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ));
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: slide,
                              child: child,
                            ),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey('$_activeSlug:${_contactPrefillSubject ?? ''}'),
                          child: _buildActivePage(bundle),
                        ),
                      ),
                      CafeFullFooter(
                        settings: bundle.settings,
                        repository: widget.repository,
                        onNavigate: (slug) => _navigateTo(slug),
                        showValueStrip: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActivePage(AppDataBundle bundle) {
    switch (_activeSlug) {
      case 'home':
        return HomePage(
          data: bundle,
          cart: _cart,
          onNavigate: (slug) => _navigateTo(slug),
        );
      case 'about':
        return AboutPage(
          data: bundle,
          onNavigate: (slug) => _navigateTo(slug),
        );
      case 'menu':
        return MenuPage(
          data: bundle,
          cart: _cart,
          searchFocusNode: _menuSearchFocus,
          onNavigate: (slug) => _navigateTo(slug),
        );
      case 'gallery':
        return GalleryPage(
          data: bundle,
          onNavigate: (slug) => _navigateTo(slug),
        );
      case 'offers':
        return OffersPage(
          data: bundle,
          cart: _cart,
          onNavigate: (slug) => _navigateTo(slug),
          onBookEvent: () => _navigateTo(
            'contact',
            contactSubject: 'Private Events & Gatherings',
          ),
        );
      case 'reviews':
        return ReviewsPage(
          data: bundle,
          repository: widget.repository,
          onReviewAdded: _handleReviewAdded,
          onReviewLiked: _handleReviewLiked,
        );
      case 'contact':
        return ContactPage(
          key: ValueKey('contact_${_contactPrefillSubject ?? ''}'),
          data: bundle,
          repository: widget.repository,
          initialSubject: _contactPrefillSubject,
        );
      case 'book_table':
        return BookTablePage(
          data: bundle,
          repository: widget.repository,
        );
      default:
        return AboutPage(
          data: bundle,
          onNavigate: (slug) => _navigateTo(slug),
        );
    }
  }

  Widget _buildDrawer(SiteSettingsModel settings) {
    return Drawer(
      backgroundColor: AppColors.creamBg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LocalNarrativeLogo(
                    line1: settings.brandNameLine1,
                    line2: settings.brandNameLine2,
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.forest),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(color: AppColors.border),
              const SizedBox(height: 8),
              ...settings.navItems.map((item) {
                final active = item.slug == _activeSlug;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    item.label,
                    style: AppTheme.serif(
                      size: 20,
                      color: active ? AppColors.terracotta : AppColors.forest,
                      style: active ? FontStyle.italic : FontStyle.normal,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    _navigateTo(item.slug);
                  },
                );
              }),
              const Spacer(),
              ForestPillButton(
                label: settings.ctaButtonLabel,
                fullWidth: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  _navigateTo('book_table');
                },
              ),
              const SizedBox(height: 12),
              Text(
                '${settings.openingHoursLabel} • ${settings.openingHoursTime}',
                style: AppTheme.sans(size: 12, color: AppColors.textMuted),
              ),
              Text(
                settings.phonePrimary,
                style: AppTheme.sans(
                  size: 12.5,
                  weight: FontWeight.w600,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
