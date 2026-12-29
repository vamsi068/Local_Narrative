import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/cafe_models.dart';
import '../services/cafe_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';
import '../widgets/live_map_view.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({
    super.key,
    required this.data,
    required this.repository,
    this.initialSubject,
  });

  final AppDataBundle data;
  final CafeRepository repository;
  final String? initialSubject;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  late String _selectedSubject;
  bool _agreed = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final subjects = widget.data.optionsOf('contact_subject');
    if (widget.initialSubject != null &&
        subjects.any((s) => s.label == widget.initialSubject)) {
      _selectedSubject = widget.initialSubject!;
    } else {
      final def = subjects.where((s) => s.isDefault).firstOrNull;
      _selectedSubject = def?.label ?? (subjects.firstOrNull?.label ?? '');
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().length < 2 ||
        !_emailCtrl.text.contains('@') ||
        _messageCtrl.text.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill in your name, email, and message.')),
      );
      return;
    }
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please agree to be contacted about your enquiry.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await widget.repository.submitContactMessage(
        name: _nameCtrl.text,
        phone: _phoneCtrl.text,
        email: _emailCtrl.text,
        subject: _selectedSubject,
        message: _messageCtrl.text,
        agreedToContact: _agreed,
      );
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _emailCtrl.clear();
      _messageCtrl.clear();
      setState(() => _agreed = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.forest,
          content: Text(
              'Message received! Our café team will get back to you within 24 hours.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send message: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openMaps(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.data.pages['contact']!;
    final settings = widget.data.settings;
    final subjects = widget.data.optionsOf('contact_subject');
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 980;

    return Stack(
      children: [
        const Positioned(left: 0, top: 0, child: PalmShadowWatermark()),
        Column(
          children: [
            // HERO SPLIT
            Padding(
              padding: EdgeInsets.only(top: isDesktop ? 28 : 18, bottom: 26),
              child: PageContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 46, child: _heroLeft(page, isDesktop)),
                          const SizedBox(width: 32),
                          Expanded(
                              flex: 54, child: _heroRight(page, isDesktop)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _heroLeft(page, isDesktop),
                          const SizedBox(height: 26),
                          _heroRight(page, isDesktop),
                        ],
                      ),
              ),
            ),

            // 3-COLUMN CONTACT BODY: FORM | VISIT US | MAP
            PageContainer(
              padding: const EdgeInsets.only(
                  left: 28, right: 28, top: 8, bottom: 38),
              child: isDesktop
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                              flex: 43, child: _messageFormCard(page, subjects)),
                          const SizedBox(width: 20),
                          Expanded(
                              flex: 22, child: _visitUsCard(page, settings)),
                          const SizedBox(width: 20),
                          Expanded(flex: 35, child: _mapCard(page, settings)),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        _messageFormCard(page, subjects),
                        const SizedBox(height: 20),
                        _visitUsCard(page, settings),
                        const SizedBox(height: 20),
                        SizedBox(height: 360, child: _mapCard(page, settings)),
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
            const SizedBox(height: 16),
            EditorialHeadline(
              regular: page.headlineRegular,
              accent: page.headlineAccent,
              fontSize: isDesktop ? 54 : 38,
              showSwoosh: true,
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Text(
                page.subtitle,
                style: AppTheme.sans(
                  size: 14.5,
                  color: AppColors.textBody,
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
        if (isDesktop)
          const Positioned(
            right: 8,
            bottom: -10,
            child: BotanicalSprig(size: 86, opacity: 0.45),
          ),
      ],
    );
  }

  Widget _heroRight(PageSectionModel page, bool isDesktop) {
    return SizedBox(
      height: isDesktop ? 310 : 250,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            left: isDesktop ? 36 : 0,
            child: AppNetworkImage(
              url: page.heroImageUrl,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          // Overlapping inset thumbnail on bottom-left
          if (page.secondaryImageUrl != null && isDesktop)
            Positioned(
              left: 0,
              bottom: -16,
              child: Container(
                width: 148,
                height: 148,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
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
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          // Floating reply-time card on bottom-right
          Positioned(
            right: 18,
            bottom: 14,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.creamCard.withValues(alpha: 0.96),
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
                      const RatingStars(size: 14),
                      const SizedBox(height: 6),
                      Text(
                        page.badgeTitle ?? '',
                        style: AppTheme.serif(
                            size: 18, color: AppColors.forest),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        page.badgeSubtitle ?? '',
                        style: AppTheme.sans(
                            size: 11.5, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  right: -10,
                  bottom: -12,
                  child: TerracottaLeafBadge(size: 34),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageFormCard(
      PageSectionModel page, List<ReservationOptionModel> subjects) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.forest.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                page.extra('form_title'),
                style: AppTheme.serif(size: 26, color: AppColors.forest),
              ),
              const SizedBox(width: 8),
              const BotanicalSprig(size: 26, opacity: 0.55),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            page.extra('form_subtitle'),
            style: AppTheme.sans(size: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _labeledField(
                  label: page.extra('name_label'),
                  child: TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      hintText: page.extra('name_placeholder'),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _labeledField(
                  label: page.extra('phone_label'),
                  child: TextField(
                    controller: _phoneCtrl,
                    decoration: InputDecoration(
                      hintText: page.extra('phone_placeholder'),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _labeledField(
                  label: page.extra('email_label'),
                  child: TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: page.extra('email_placeholder'),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _labeledField(
                  label: page.extra('subject_label'),
                  child: DropdownButtonFormField<String>(
                    initialValue:
                        subjects.any((s) => s.label == _selectedSubject)
                            ? _selectedSubject
                            : (subjects.firstOrNull?.label),
                    isExpanded: true,
                    items: subjects
                        .map((s) => DropdownMenuItem(
                              value: s.label,
                              child: Text(
                                s.label,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.sans(
                                    size: 13.5, color: AppColors.forest),
                              ),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedSubject = val);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _labeledField(
            label: page.extra('message_label'),
            child: TextField(
              controller: _messageCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: page.extra('message_placeholder'),
              ),
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => setState(() => _agreed = !_agreed),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Checkbox(
                    value: _agreed,
                    activeColor: AppColors.forest,
                    side: const BorderSide(color: AppColors.border),
                    onChanged: (v) => setState(() => _agreed = v ?? false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    page.extra('consent_label'),
                    style:
                        AppTheme.sans(size: 12, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 10,
            children: [
              ForestPillButton(
                label: page.extra('submit_label'),
                loading: _submitting,
                onPressed: _submit,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.favorite_border_rounded,
                      size: 16, color: AppColors.terracotta),
                  const SizedBox(width: 6),
                  Text(
                    page.extra('response_note'),
                    style:
                        AppTheme.sans(size: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _labeledField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.sans(
            size: 11.5,
            weight: FontWeight.w500,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 5),
        child,
      ],
    );
  }

  Widget _visitUsCard(PageSectionModel page, SiteSettingsModel s) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                page.extra('visit_title'),
                style: AppTheme.serif(size: 24, color: AppColors.forest),
              ),
              const SizedBox(width: 6),
              const BotanicalSprig(size: 24, opacity: 0.55),
            ],
          ),
          const SizedBox(height: 18),
          _infoItem(
            Icons.location_on_outlined,
            page.extra('address_heading'),
            [s.addressTitle, s.addressLine],
          ),
          const SizedBox(height: 16),
          _infoItem(
            Icons.phone_outlined,
            page.extra('call_heading'),
            [
              s.phonePrimary,
              if (s.phoneSecondary.trim().isNotEmpty &&
                  s.phoneSecondary.trim() != s.phonePrimary.trim())
                s.phoneSecondary,
            ],
          ),
          const SizedBox(height: 16),
          _infoItem(
            Icons.mail_outline_rounded,
            page.extra('email_heading'),
            [s.emailPrimary, s.emailEvents],
          ),
          const SizedBox(height: 16),
          _infoItem(
            Icons.schedule_outlined,
            page.extra('hours_heading'),
            [s.openingHoursLabel, s.openingHoursTime],
            statusBadge: s.isOpenNow ? s.openStatusLabel : null,
          ),
        ],
      ),
    );
  }

  Widget _infoItem(IconData icon, String title, List<String> lines,
      {String? statusBadge}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: AppColors.terracottaSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: AppColors.terracotta),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.sans(
                  size: 13,
                  weight: FontWeight.w700,
                  color: AppColors.forest,
                ),
              ),
              const SizedBox(height: 3),
              ...lines.map((l) => Text(
                    l,
                    style: AppTheme.sans(
                        size: 12, color: AppColors.textMuted, height: 1.4),
                  )),
              if (statusBadge != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.openGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusBadge,
                      style: AppTheme.sans(
                        size: 11.5,
                        weight: FontWeight.w600,
                        color: AppColors.openGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _mapCard(PageSectionModel page, SiteSettingsModel s) {
    final mapQuery = '${s.brandFullName}, ${s.addressLine}';
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3EFE4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: LiveMapView(
              query: mapQuery,
              placeTitle: s.brandFullName,
              landmarkPrimary: s.mapLandmarkPrimary,
              landmarkSecondary: s.mapLandmarkSecondary,
            ),
          ),
          // Get Directions pill button bottom-left -> opens exact Google Maps URL from Supabase
          Positioned(
            left: 14,
            bottom: 14,
            child: ForestPillButton(
              label: page.extra('directions_cta'),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              onPressed: () => _openMaps(s.mapsUrl),
            ),
          ),
        ],
      ),
    );
  }
}
