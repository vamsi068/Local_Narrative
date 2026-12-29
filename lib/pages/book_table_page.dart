import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../models/cafe_models.dart';
import '../services/cafe_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

class BookTablePage extends StatefulWidget {
  const BookTablePage({
    super.key,
    required this.data,
    required this.repository,
  });

  final AppDataBundle data;
  final CafeRepository repository;

  @override
  State<BookTablePage> createState() => _BookTablePageState();
}

class _BookTablePageState extends State<BookTablePage> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  late String _selectedTime;
  late String _selectedSeating;
  String? _selectedOccasion;
  int _guests = 2;
  bool _quietCorner = true;
  bool _submitting = false;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final slots = widget.data.optionsOf('time_slot');
    final seatings = widget.data.optionsOf('seating');
    _selectedTime = slots.where((e) => e.isDefault).firstOrNull?.label ??
        (slots.firstOrNull?.label ?? '');
    _selectedSeating = seatings.where((e) => e.isDefault).firstOrNull?.label ??
        (seatings.firstOrNull?.label ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.forest,
              onPrimary: Colors.white,
              surface: AppColors.creamCard,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submitReservation() async {
    if (_nameCtrl.text.trim().length < 2 || _phoneCtrl.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter your name and phone number.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await widget.repository.submitReservation(
        reservationDate: _selectedDate,
        timeSlot: _selectedTime,
        guestsCount: _guests,
        seatingPreference: _selectedSeating,
        guestName: _nameCtrl.text,
        phoneNumber: _phoneCtrl.text,
        occasion: _selectedOccasion,
        quietCorner: _quietCorner,
      );
      final formattedDate = DateFormat('EEE, d MMM yyyy').format(_selectedDate);
      final guestName = _nameCtrl.text.trim();
      _nameCtrl.clear();
      _phoneCtrl.clear();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.creamCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.openGreen, size: 26),
              const SizedBox(width: 10),
              Text('Table Reserved!', style: AppTheme.serif(size: 24)),
            ],
          ),
          content: Text(
            'Thank you, $guestName! Your table for $_guests ${_guests == 1 ? "Guest" : "Guests"} '
            'in $_selectedSeating is confirmed for $formattedDate at $_selectedTime.',
            style: AppTheme.sans(size: 14, color: AppColors.textBody),
          ),
          actions: [
            ForestPillButton(
              label: 'Done',
              showArrow: false,
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not confirm reservation: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.data.pages['book_table']!;
    final settings = widget.data.settings;
    final slots = widget.data.optionsOf('time_slot');
    final seatings = widget.data.optionsOf('seating');
    final occasions = widget.data.optionsOf('occasion');
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 980;

    return Stack(
      children: [
        const Positioned(left: 0, top: 0, child: PalmShadowWatermark()),
        Padding(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 26 : 16),
          child: PageContainer(
            child: isDesktop
                ? IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 48,
                          child: _leftColumn(
                              page, slots, seatings, occasions, isDesktop),
                        ),
                        const SizedBox(width: 34),
                        Expanded(
                          flex: 52,
                          child: _rightPhotoColumn(page, settings),
                        ),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _leftColumn(
                          page, slots, seatings, occasions, isDesktop),
                      const SizedBox(height: 26),
                      SizedBox(
                        height: 460,
                        child: _rightPhotoColumn(page, settings),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _leftColumn(
    PageSectionModel page,
    List<ReservationOptionModel> slots,
    List<ReservationOptionModel> seatings,
    List<ReservationOptionModel> occasions,
    bool isDesktop,
  ) {
    final formattedDate = DateFormat('EEE, d MMM yyyy').format(_selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(text: page.eyebrow),
        const SizedBox(height: 12),
        EditorialHeadline(
          regular: page.headlineRegular,
          accent: page.headlineAccent,
          fontSize: isDesktop ? 56 : 40,
          showSwoosh: true,
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(
            page.subtitle,
            style: AppTheme.sans(
                size: 14.5, color: AppColors.textBody, height: 1.55),
          ),
        ),
        const SizedBox(height: 18),
        FeatureHighlightsStrip(items: page.highlights),
        const SizedBox(height: 22),

        // RESERVATION FORM CARD
        Container(
          padding: const EdgeInsets.all(22),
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
              // Date & Time Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldTitle(page.extra('date_label')),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.creamBg.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  formattedDate,
                                  style: AppTheme.sans(
                                    size: 13.5,
                                    weight: FontWeight.w500,
                                    color: AppColors.forest,
                                  ),
                                ),
                                const Icon(Icons.calendar_today_outlined,
                                    size: 16, color: AppColors.forest),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldTitle(page.extra('time_label')),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.creamBg.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedTime,
                                style: AppTheme.sans(
                                  size: 13.5,
                                  weight: FontWeight.w500,
                                  color: AppColors.forest,
                                ),
                              ),
                              const Icon(Icons.schedule_outlined,
                                  size: 16, color: AppColors.forest),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Time slot pills (from Supabase reservation_options)
              Wrap(
                spacing: 6,
                runSpacing: 8,
                children: slots.map((slot) {
                  final active = slot.label == _selectedTime;
                  return Material(
                    color: active ? AppColors.forest : AppColors.creamCard,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => setState(() => _selectedTime = slot.label),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color:
                                active ? AppColors.forest : AppColors.border,
                          ),
                        ),
                        child: Text(
                          slot.label,
                          style: AppTheme.sans(
                            size: 11.5,
                            weight: active ? FontWeight.w600 : FontWeight.w500,
                            color: active ? Colors.white : AppColors.textBody,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Number of Guests + Seating Preference
              Wrap(
                spacing: 14,
                runSpacing: 14,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  SizedBox(
                    width: 175,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldTitle(page.extra('guests_label')),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.creamBg.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () => setState(() =>
                                    _guests = (_guests - 1).clamp(1, 30)),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: const BoxDecoration(
                                    color: AppColors.creamSoft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.remove_rounded,
                                      size: 16, color: AppColors.forest),
                                ),
                              ),
                              Text(
                                '$_guests ${_guests == 1 ? 'Guest' : 'Guests'}',
                                style: AppTheme.sans(
                                  size: 13.5,
                                  weight: FontWeight.w600,
                                  color: AppColors.forest,
                                ),
                              ),
                              InkWell(
                                onTap: () => setState(() =>
                                    _guests = (_guests + 1).clamp(1, 30)),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: const BoxDecoration(
                                    color: AppColors.forest,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.add_rounded,
                                      size: 16, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldTitle(page.extra('seating_label')),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: AppColors.creamBg.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: seatings.map((seat) {
                            final active = seat.label == _selectedSeating;
                            return InkWell(
                              onTap: () => setState(
                                  () => _selectedSeating = seat.label),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 11, vertical: 8),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.forest
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (seat.iconName != null) ...[
                                      Icon(
                                        mapCafeIcon(seat.iconName!),
                                        size: 13,
                                        color: active
                                            ? AppColors.creamPill
                                            : AppColors.forest,
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                    Text(
                                      seat.label,
                                      style: AppTheme.sans(
                                        size: 12,
                                        weight: active
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: active
                                            ? Colors.white
                                            : AppColors.forest,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Name + Phone
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldTitle(page.extra('name_label')),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _nameCtrl,
                          decoration: InputDecoration(
                            hintText: page.extra('name_placeholder'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldTitle(page.extra('phone_label')),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            hintText: page.extra('phone_placeholder'),
                            suffixIcon: const Icon(
                              Icons.phone_android_outlined,
                              size: 17,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Occasion dropdown
              _fieldTitle(page.extra('occasion_label')),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _selectedOccasion,
                hint: Text(
                  page.extra('occasion_placeholder'),
                  style: AppTheme.sans(
                      size: 13.5, color: AppColors.textMuted),
                ),
                items: occasions
                    .map((o) => DropdownMenuItem(
                          value: o.label,
                          child: Text(o.label),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedOccasion = v),
              ),
              const SizedBox(height: 12),

              // Quiet corner checkbox
              InkWell(
                onTap: () => setState(() => _quietCorner = !_quietCorner),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: Checkbox(
                        value: _quietCorner,
                        activeColor: AppColors.forest,
                        onChanged: (v) =>
                            setState(() => _quietCorner = v ?? false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        page.extra('quiet_corner_label'),
                        style: AppTheme.sans(
                            size: 12.5, color: AppColors.textBody),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Full-width Confirm Reservation CTA
              ForestPillButton(
                label: page.extra('submit_label'),
                fullWidth: true,
                loading: _submitting,
                padding: const EdgeInsets.symmetric(vertical: 15),
                onPressed: _submitReservation,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.verified_user_outlined,
                      size: 15, color: AppColors.forest),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      page.extra('cancellation_note'),
                      style: AppTheme.sans(
                          size: 12, color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fieldTitle(String text) {
    return Text(
      text,
      style: AppTheme.sans(
        size: 12.5,
        weight: FontWeight.w600,
        color: AppColors.forest,
      ),
    );
  }

  Widget _rightPhotoColumn(PageSectionModel page, SiteSettingsModel settings) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(url: page.heroImageUrl),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.35),
                ],
                stops: const [0.65, 1.0],
              ),
            ),
          ),
          // Top-left floating cream brand card ("The Green Courtyard")
          Positioned(
            left: 20,
            top: 20,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.creamCard.withValues(alpha: 0.94),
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
                  LocalNarrativeLogo(
                    line1: settings.brandNameLine1,
                    line2: settings.brandNameLine2,
                    scale: 0.9,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    page.badgeTitle ?? '',
                    style: AppTheme.serif(size: 18, color: AppColors.forest),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    page.badgeSubtitle ?? '',
                    style:
                        AppTheme.sans(size: 11.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
          // Bottom floating rating & address card
          Positioned(
            left: 20,
            right: 20,
            bottom: 58,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.creamCard.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (page.secondaryImageUrl != null) ...[
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 82,
                          height: 82,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.creamBg, width: 3),
                          ),
                          child: ClipOval(
                            child: AppNetworkImage(
                                url: page.secondaryImageUrl!),
                          ),
                        ),
                        const Positioned(
                          right: -4,
                          bottom: -4,
                          child: TerracottaLeafBadge(size: 26),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const RatingStars(size: 15),
                        const SizedBox(height: 5),
                        Text(
                          page.extra('rating_title'),
                          style: AppTheme.serif(
                              size: 17, color: AppColors.forest),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${settings.googleRating.toStringAsFixed(1)} ★  •  ${settings.reviewsCountLabel}',
                          style: AppTheme.sans(
                              size: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 58,
                    color: AppColors.divider,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _addressPinRow(settings.addressLine),
                        const SizedBox(height: 6),
                        _addressPinRow(settings.addressTitle),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom-right poetic caption + leaf sprig
          Positioned(
            right: 22,
            bottom: 14,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  page.extra('photo_caption').replaceAll(r'\n', '\n'),
                  textAlign: TextAlign.right,
                  style: AppTheme.serif(
                    size: 13,
                    style: FontStyle.italic,
                    color: AppColors.creamCard.withValues(alpha: 0.92),
                    height: 1.3,
                  ),
                ),
                const SizedBox(width: 8),
                const BotanicalSprig(
                  size: 26,
                  color: AppColors.creamCard,
                  opacity: 0.75,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressPinRow(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.location_on_outlined,
              size: 14, color: AppColors.terracotta),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.sans(
                size: 11.5, color: AppColors.textBody, height: 1.35),
          ),
        ),
      ],
    );
  }
}
