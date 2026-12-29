import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cafe_models.dart';

class CafeRepository {
  CafeRepository([SupabaseClient? client])
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Loads every piece of UI content directly from Supabase tables in parallel.
  /// Nothing is hardcoded in the client.
  Future<AppDataBundle> loadAll() async {
    final results = await Future.wait<dynamic>([
      _client.from('site_settings').select().eq('slug', 'default').single(),
      _client.from('page_sections').select(),
      _client.from('about_philosophy_items').select().order('sort_order'),
      _client.from('about_differences').select().order('sort_order'),
      _client.from('journey_milestones').select().order('sort_order'),
      _client.from('menu_categories').select().order('sort_order'),
      _client.from('menu_items').select().order('sort_order'),
      _client.from('gallery_categories').select().order('sort_order'),
      _client.from('gallery_items').select().order('sort_order'),
      _client.from('offers').select().order('sort_order'),
      _client.from('events').select().order('sort_order'),
      _client.from('reviews').select().order('id', ascending: true),
      _client.from('review_likes').select('review_id'),
      _client.from('reservation_options').select().order('sort_order'),
    ]);

    final settings =
        SiteSettingsModel.fromJson(results[0] as Map<String, dynamic>);

    final pagesMap = <String, PageSectionModel>{};
    for (final row in (results[1] as List).cast<Map<String, dynamic>>()) {
      final page = PageSectionModel.fromJson(row);
      pagesMap[page.pageSlug] = page;
    }

    final likeCounts = <int, int>{};
    for (final row in (results[12] as List).cast<Map<String, dynamic>>()) {
      final rid = (row['review_id'] as num).toInt();
      likeCounts[rid] = (likeCounts[rid] ?? 0) + 1;
    }

    final reviews = (results[11] as List)
        .cast<Map<String, dynamic>>()
        .map((r) => ReviewModel.fromJson(
              r,
              likesCount: likeCounts[(r['id'] as num).toInt()] ?? 0,
            ))
        .toList();

    return AppDataBundle(
      settings: settings,
      pages: pagesMap,
      philosophyItems: (results[2] as List)
          .cast<Map<String, dynamic>>()
          .map(PhilosophyItemModel.fromJson)
          .toList(),
      differences: (results[3] as List)
          .cast<Map<String, dynamic>>()
          .map(AboutDifferenceModel.fromJson)
          .toList(),
      milestones: (results[4] as List)
          .cast<Map<String, dynamic>>()
          .map(JourneyMilestoneModel.fromJson)
          .toList(),
      menuCategories: (results[5] as List)
          .cast<Map<String, dynamic>>()
          .map(MenuCategoryModel.fromJson)
          .toList(),
      menuItems: (results[6] as List)
          .cast<Map<String, dynamic>>()
          .map(MenuItemModel.fromJson)
          .toList(),
      galleryCategories: (results[7] as List)
          .cast<Map<String, dynamic>>()
          .map(GalleryCategoryModel.fromJson)
          .toList(),
      galleryItems: (results[8] as List)
          .cast<Map<String, dynamic>>()
          .map(GalleryItemModel.fromJson)
          .toList(),
      offers: (results[9] as List)
          .cast<Map<String, dynamic>>()
          .map(OfferModel.fromJson)
          .toList(),
      events: (results[10] as List)
          .cast<Map<String, dynamic>>()
          .map(EventCardModel.fromJson)
          .toList(),
      reviews: reviews,
      reservationOptions: (results[13] as List)
          .cast<Map<String, dynamic>>()
          .map(ReservationOptionModel.fromJson)
          .toList(),
    );
  }

  Future<void> submitReservation({
    required DateTime reservationDate,
    required String timeSlot,
    required int guestsCount,
    required String seatingPreference,
    required String guestName,
    required String phoneNumber,
    String? occasion,
    required bool quietCorner,
  }) async {
    final dateIso =
        '${reservationDate.year.toString().padLeft(4, '0')}-${reservationDate.month.toString().padLeft(2, '0')}-${reservationDate.day.toString().padLeft(2, '0')}';
    await _client.from('table_reservations').insert({
      'reservation_date': dateIso,
      'time_slot': timeSlot,
      'guests_count': guestsCount,
      'seating_preference': seatingPreference,
      'guest_name': guestName.trim(),
      'phone_number': phoneNumber.trim(),
      'occasion': occasion?.trim().isEmpty == true ? null : occasion?.trim(),
      'quiet_corner': quietCorner,
    });
  }

  Future<void> submitContactMessage({
    required String name,
    required String phone,
    required String email,
    required String subject,
    required String message,
    required bool agreedToContact,
  }) async {
    await _client.from('contact_messages').insert({
      'name': name.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'subject': subject.trim(),
      'message': message.trim(),
      'agreed_to_contact': agreedToContact,
    });
  }

  Future<void> subscribeNewsletter(String email) async {
    await _client.from('newsletter_subscribers').insert({
      'email': email.trim().toLowerCase(),
    });
  }

  Future<ReviewModel> submitReview({
    required String guestName,
    required String guestRole,
    required int rating,
    required String comment,
    required String tagLabel,
    String? photoUrl,
  }) async {
    final cleanName = guestName.trim();
    final parts = cleanName.split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : cleanName.substring(0, cleanName.length >= 2 ? 2 : 1).toUpperCase();

    final inserted = await _client
        .from('reviews')
        .insert({
          'guest_name': cleanName,
          'initials': initials,
          'avatar_bg_hex': '#2B513A',
          'guest_role':
              guestRole.trim().isEmpty ? 'Café Guest' : guestRole.trim(),
          'visit_label': 'Visited recently',
          'rating': rating,
          'comment': comment.trim().startsWith('“')
              ? comment.trim()
              : '“${comment.trim()}”',
          'posted_ago_label': 'Just now',
          'tag_label': tagLabel,
          'photo_url': photoUrl,
          'source': 'google',
          'is_approved': true,
        })
        .select()
        .single();

    return ReviewModel.fromJson(inserted);
  }

  Future<void> likeReview(int reviewId) async {
    await _client.from('review_likes').insert({'review_id': reviewId});
  }

  Future<void> submitOrder({
    required String customerName,
    required String phoneNumber,
    required String orderType,
    String? promoCode,
    required double subtotal,
    required double discount,
    required double total,
    required List<CartItem> items,
  }) async {
    await _client.from('orders').insert({
      'customer_name': customerName.trim(),
      'phone_number': phoneNumber.trim(),
      'order_type': orderType,
      'promo_code': promoCode?.trim().isEmpty == true ? null : promoCode?.trim(),
      'subtotal': subtotal,
      'discount': discount,
      'total': total,
      'items': items.map((e) => e.toJson()).toList(),
    });
  }
}

class CartController extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  String? _appliedPromoCode;

  List<CartItem> get items => _items.values.toList();

  int get totalCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.values
      .fold(0.0, (sum, item) => sum + (item.price * item.quantity));

  String? get appliedPromoCode => _appliedPromoCode;

  double get discount {
    if (_appliedPromoCode?.toUpperCase() == 'NARRATIVE20') {
      return subtotal * 0.20;
    }
    if (_appliedPromoCode?.toUpperCase() == 'HAPPY25') {
      return subtotal * 0.25;
    }
    return 0;
  }

  double get total => (subtotal - discount).clamp(0, double.infinity);

  void addItem({
    required String id,
    required String name,
    required double price,
    required String imageUrl,
  }) {
    if (_items.containsKey(id)) {
      final existing = _items[id]!;
      _items[id] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      _items[id] = CartItem(
        id: id,
        name: name,
        price: price,
        imageUrl: imageUrl,
        quantity: 1,
      );
    }
    notifyListeners();
  }

  void decrementItem(String id) {
    final existing = _items[id];
    if (existing == null) return;
    if (existing.quantity <= 1) {
      _items.remove(id);
    } else {
      _items[id] = existing.copyWith(quantity: existing.quantity - 1);
    }
    notifyListeners();
  }

  void applyPromo(String code) {
    _appliedPromoCode = code.trim().toUpperCase();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _appliedPromoCode = null;
    notifyListeners();
  }
}
