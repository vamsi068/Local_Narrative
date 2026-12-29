class NavItemModel {
  final String slug;
  final String label;

  const NavItemModel({required this.slug, required this.label});

  factory NavItemModel.fromJson(Map<String, dynamic> json) {
    return NavItemModel(
      slug: (json['slug'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
    );
  }
}

class FeatureHighlightModel {
  final String icon;
  final String title;
  final String subtitle;

  const FeatureHighlightModel({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  factory FeatureHighlightModel.fromJson(Map<String, dynamic> json) {
    return FeatureHighlightModel(
      icon: (json['icon'] ?? 'coffee').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
    );
  }
}

class SiteSettingsModel {
  final String brandNameLine1;
  final String brandNameLine2;
  final String brandFullName;
  final String tagline;
  final String footerDescription;
  final String addressTitle;
  final String addressLine;
  final String shortAddress;
  final String phonePrimary;
  final String phoneSecondary;
  final String emailPrimary;
  final String emailEvents;
  final String openingHoursLabel;
  final String openingHoursTime;
  final String openingHoursDays;
  final bool isOpenNow;
  final String openStatusLabel;
  final double googleRating;
  final String reviewsCountLabel;
  final String googleReviewUrl;
  final String mapsUrl;
  final String mapLandmarkPrimary;
  final String mapLandmarkSecondary;
  final String instagramHandle;
  final String instagramUrl;
  final String facebookUrl;
  final String twitterUrl;
  final String youtubeUrl;
  final String copyrightText;
  final String footerNote;
  final String currencySymbol;
  final String ctaButtonLabel;
  final String newsletterTitle;
  final String newsletterSubtitle;
  final String newsletterPlaceholder;
  final String newsletterButtonLabel;
  final List<NavItemModel> navItems;
  final List<FeatureHighlightModel> valueStrip;

  const SiteSettingsModel({
    required this.brandNameLine1,
    required this.brandNameLine2,
    required this.brandFullName,
    required this.tagline,
    required this.footerDescription,
    required this.addressTitle,
    required this.addressLine,
    required this.shortAddress,
    required this.phonePrimary,
    required this.phoneSecondary,
    required this.emailPrimary,
    required this.emailEvents,
    required this.openingHoursLabel,
    required this.openingHoursTime,
    required this.openingHoursDays,
    required this.isOpenNow,
    required this.openStatusLabel,
    required this.googleRating,
    required this.reviewsCountLabel,
    required this.googleReviewUrl,
    required this.mapsUrl,
    required this.mapLandmarkPrimary,
    required this.mapLandmarkSecondary,
    required this.instagramHandle,
    required this.instagramUrl,
    required this.facebookUrl,
    required this.twitterUrl,
    required this.youtubeUrl,
    required this.copyrightText,
    required this.footerNote,
    required this.currencySymbol,
    required this.ctaButtonLabel,
    required this.newsletterTitle,
    required this.newsletterSubtitle,
    required this.newsletterPlaceholder,
    required this.newsletterButtonLabel,
    required this.navItems,
    required this.valueStrip,
  });

  factory SiteSettingsModel.fromJson(Map<String, dynamic> json) {
    final navList = (json['nav_items'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(NavItemModel.fromJson)
        .toList();
    final stripList = (json['value_strip'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(FeatureHighlightModel.fromJson)
        .toList();
    return SiteSettingsModel(
      brandNameLine1: (json['brand_name_line1'] ?? '').toString(),
      brandNameLine2: (json['brand_name_line2'] ?? '').toString(),
      brandFullName: (json['brand_full_name'] ?? '').toString(),
      tagline: (json['tagline'] ?? '').toString(),
      footerDescription: (json['footer_description'] ?? '').toString(),
      addressTitle: (json['address_title'] ?? '').toString(),
      addressLine: (json['address_line'] ?? '').toString(),
      shortAddress: (json['short_address'] ?? '').toString(),
      phonePrimary: (json['phone_primary'] ?? '').toString(),
      phoneSecondary: (json['phone_secondary'] ?? '').toString(),
      emailPrimary: (json['email_primary'] ?? '').toString(),
      emailEvents: (json['email_events'] ?? '').toString(),
      openingHoursLabel: (json['opening_hours_label'] ?? '').toString(),
      openingHoursTime: (json['opening_hours_time'] ?? '').toString(),
      openingHoursDays: (json['opening_hours_days'] ?? '').toString(),
      isOpenNow: json['is_open_now'] == true,
      openStatusLabel: (json['open_status_label'] ?? '').toString(),
      googleRating: (json['google_rating'] as num? ?? 4.8).toDouble(),
      reviewsCountLabel: (json['reviews_count_label'] ?? '').toString(),
      googleReviewUrl: (json['google_review_url'] ?? '').toString(),
      mapsUrl: (json['maps_url'] ?? '').toString(),
      mapLandmarkPrimary: (json['map_landmark_primary'] ?? '').toString(),
      mapLandmarkSecondary: (json['map_landmark_secondary'] ?? '').toString(),
      instagramHandle: (json['instagram_handle'] ?? '').toString(),
      instagramUrl: (json['instagram_url'] ?? '').toString(),
      facebookUrl: (json['facebook_url'] ?? '').toString(),
      twitterUrl: (json['twitter_url'] ?? '').toString(),
      youtubeUrl: (json['youtube_url'] ?? '').toString(),
      copyrightText: (json['copyright_text'] ?? '').toString(),
      footerNote: (json['footer_note'] ?? '').toString(),
      currencySymbol: (json['currency_symbol'] ?? '₹').toString(),
      ctaButtonLabel: (json['cta_button_label'] ?? '').toString(),
      newsletterTitle: (json['newsletter_title'] ?? '').toString(),
      newsletterSubtitle: (json['newsletter_subtitle'] ?? '').toString(),
      newsletterPlaceholder: (json['newsletter_placeholder'] ?? '').toString(),
      newsletterButtonLabel:
          (json['newsletter_button_label'] ?? '').toString(),
      navItems: navList,
      valueStrip: stripList,
    );
  }
}

class PageSectionModel {
  final String pageSlug;
  final String eyebrow;
  final String headlineRegular;
  final String headlineAccent;
  final String headlineSuffix;
  final String subtitle;
  final String heroImageUrl;
  final String? secondaryImageUrl;
  final String? badgeTitle;
  final String? badgeSubtitle;
  final Map<String, dynamic> extraData;

  const PageSectionModel({
    required this.pageSlug,
    required this.eyebrow,
    required this.headlineRegular,
    required this.headlineAccent,
    required this.headlineSuffix,
    required this.subtitle,
    required this.heroImageUrl,
    this.secondaryImageUrl,
    this.badgeTitle,
    this.badgeSubtitle,
    required this.extraData,
  });

  String extra(String key, [String fallback = '']) =>
      (extraData[key] ?? fallback).toString();

  List<FeatureHighlightModel> get highlights {
    final raw = extraData['highlights'];
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(FeatureHighlightModel.fromJson)
          .toList();
    }
    return const [];
  }

  List<String> extraStringList(String key) {
    final raw = extraData[key];
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    return const [];
  }

  factory PageSectionModel.fromJson(Map<String, dynamic> json) {
    return PageSectionModel(
      pageSlug: (json['page_slug'] ?? '').toString(),
      eyebrow: (json['eyebrow'] ?? '').toString(),
      headlineRegular: (json['headline_regular'] ?? '').toString(),
      headlineAccent: (json['headline_accent'] ?? '').toString(),
      headlineSuffix: (json['headline_suffix'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      heroImageUrl: (json['hero_image_url'] ?? '').toString(),
      secondaryImageUrl: json['secondary_image_url']?.toString(),
      badgeTitle: json['badge_title']?.toString(),
      badgeSubtitle: json['badge_subtitle']?.toString(),
      extraData: json['extra_data'] is Map<String, dynamic>
          ? json['extra_data'] as Map<String, dynamic>
          : const {},
    );
  }
}

class PhilosophyItemModel {
  final int id;
  final String stepNumber;
  final String title;
  final String subtitle;
  final String imageUrl;

  const PhilosophyItemModel({
    required this.id,
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });

  factory PhilosophyItemModel.fromJson(Map<String, dynamic> json) {
    return PhilosophyItemModel(
      id: (json['id'] as num).toInt(),
      stepNumber: (json['step_number'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
    );
  }
}

class AboutDifferenceModel {
  final int id;
  final String iconName;
  final String title;
  final String subtitle;

  const AboutDifferenceModel({
    required this.id,
    required this.iconName,
    required this.title,
    required this.subtitle,
  });

  factory AboutDifferenceModel.fromJson(Map<String, dynamic> json) {
    return AboutDifferenceModel(
      id: (json['id'] as num).toInt(),
      iconName: (json['icon_name'] ?? 'leaf').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
    );
  }
}

class JourneyMilestoneModel {
  final int id;
  final String yearLabel;
  final String title;
  final String description;
  final String iconName;

  const JourneyMilestoneModel({
    required this.id,
    required this.yearLabel,
    required this.title,
    required this.description,
    required this.iconName,
  });

  factory JourneyMilestoneModel.fromJson(Map<String, dynamic> json) {
    return JourneyMilestoneModel(
      id: (json['id'] as num).toInt(),
      yearLabel: (json['year_label'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      iconName: (json['icon_name'] ?? 'sprout').toString(),
    );
  }
}

class MenuCategoryModel {
  final int id;
  final String slug;
  final String name;
  final String iconName;

  const MenuCategoryModel({
    required this.id,
    required this.slug,
    required this.name,
    required this.iconName,
  });

  factory MenuCategoryModel.fromJson(Map<String, dynamic> json) {
    return MenuCategoryModel(
      id: (json['id'] as num).toInt(),
      slug: (json['slug'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      iconName: (json['icon_name'] ?? 'coffee').toString(),
    );
  }
}

class MenuItemModel {
  final int id;
  final String categorySlug;
  final String name;
  final String description;
  final double price;
  final double rating;
  final String? badgeText;
  final String imageUrl;
  final bool isVeg;
  final bool isFeatured;

  const MenuItemModel({
    required this.id,
    required this.categorySlug,
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    this.badgeText,
    required this.imageUrl,
    required this.isVeg,
    required this.isFeatured,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: (json['id'] as num).toInt(),
      categorySlug: (json['category_slug'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: (json['price'] as num? ?? 0).toDouble(),
      rating: (json['rating'] as num? ?? 4.8).toDouble(),
      badgeText: json['badge_text']?.toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      isVeg: json['is_veg'] != false,
      isFeatured: json['is_featured'] == true,
    );
  }
}

class GalleryCategoryModel {
  final int id;
  final String slug;
  final String name;

  const GalleryCategoryModel({
    required this.id,
    required this.slug,
    required this.name,
  });

  factory GalleryCategoryModel.fromJson(Map<String, dynamic> json) {
    return GalleryCategoryModel(
      id: (json['id'] as num).toInt(),
      slug: (json['slug'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
    );
  }
}

class GalleryItemModel {
  final int id;
  final String categorySlug;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String layoutSlot;

  const GalleryItemModel({
    required this.id,
    required this.categorySlug,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.layoutSlot,
  });

  factory GalleryItemModel.fromJson(Map<String, dynamic> json) {
    return GalleryItemModel(
      id: (json['id'] as num).toInt(),
      categorySlug: (json['category_slug'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      layoutSlot: (json['layout_slot'] ?? 'standard_bottom').toString(),
    );
  }
}

class OfferModel {
  final int id;
  final String badgeText;
  final String title;
  final String description;
  final double? originalPrice;
  final double? offerPrice;
  final String? priceLabel;
  final String? savingsBadge;
  final String? footnoteText;
  final String? promoCode;
  final String imageUrl;

  const OfferModel({
    required this.id,
    required this.badgeText,
    required this.title,
    required this.description,
    this.originalPrice,
    this.offerPrice,
    this.priceLabel,
    this.savingsBadge,
    this.footnoteText,
    this.promoCode,
    required this.imageUrl,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: (json['id'] as num).toInt(),
      badgeText: (json['badge_text'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      originalPrice: (json['original_price'] as num?)?.toDouble(),
      offerPrice: (json['offer_price'] as num?)?.toDouble(),
      priceLabel: json['price_label']?.toString(),
      savingsBadge: json['savings_badge']?.toString(),
      footnoteText: json['footnote_text']?.toString(),
      promoCode: json['promo_code']?.toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
    );
  }
}

class EventCardModel {
  final int id;
  final String cardStyle;
  final String eyebrow;
  final String title;
  final String description;
  final String? schedulePill;
  final List<String> highlights;
  final String? ctaLabel;
  final String? imageUrl;

  const EventCardModel({
    required this.id,
    required this.cardStyle,
    required this.eyebrow,
    required this.title,
    required this.description,
    this.schedulePill,
    required this.highlights,
    this.ctaLabel,
    this.imageUrl,
  });

  factory EventCardModel.fromJson(Map<String, dynamic> json) {
    final hl = (json['highlights'] as List? ?? [])
        .map((e) => e.toString())
        .toList();
    return EventCardModel(
      id: (json['id'] as num).toInt(),
      cardStyle: (json['card_style'] ?? 'photo_dark').toString(),
      eyebrow: (json['eyebrow'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      schedulePill: json['schedule_pill']?.toString(),
      highlights: hl,
      ctaLabel: json['cta_label']?.toString(),
      imageUrl: json['image_url']?.toString(),
    );
  }
}

class ReviewModel {
  final int id;
  final String guestName;
  final String initials;
  final String avatarBgHex;
  final String guestRole;
  final String visitLabel;
  final int rating;
  final String comment;
  final String postedAgoLabel;
  final String tagLabel;
  final String? photoUrl;
  final String source;
  final int likesCount;

  const ReviewModel({
    required this.id,
    required this.guestName,
    required this.initials,
    required this.avatarBgHex,
    required this.guestRole,
    required this.visitLabel,
    required this.rating,
    required this.comment,
    required this.postedAgoLabel,
    required this.tagLabel,
    this.photoUrl,
    required this.source,
    this.likesCount = 0,
  });

  ReviewModel copyWith({int? likesCount}) {
    return ReviewModel(
      id: id,
      guestName: guestName,
      initials: initials,
      avatarBgHex: avatarBgHex,
      guestRole: guestRole,
      visitLabel: visitLabel,
      rating: rating,
      comment: comment,
      postedAgoLabel: postedAgoLabel,
      tagLabel: tagLabel,
      photoUrl: photoUrl,
      source: source,
      likesCount: likesCount ?? this.likesCount,
    );
  }

  factory ReviewModel.fromJson(Map<String, dynamic> json, {int likesCount = 0}) {
    return ReviewModel(
      id: (json['id'] as num).toInt(),
      guestName: (json['guest_name'] ?? '').toString(),
      initials: (json['initials'] ?? 'LN').toString(),
      avatarBgHex: (json['avatar_bg_hex'] ?? '#C48E6A').toString(),
      guestRole: (json['guest_role'] ?? '').toString(),
      visitLabel: (json['visit_label'] ?? '').toString(),
      rating: (json['rating'] as num? ?? 5).toInt(),
      comment: (json['comment'] ?? '').toString(),
      postedAgoLabel: (json['posted_ago_label'] ?? '').toString(),
      tagLabel: (json['tag_label'] ?? '').toString(),
      photoUrl: json['photo_url']?.toString(),
      source: (json['source'] ?? 'google').toString(),
      likesCount: likesCount,
    );
  }
}

class ReservationOptionModel {
  final int id;
  final String optionType;
  final String label;
  final String? iconName;
  final bool isDefault;

  const ReservationOptionModel({
    required this.id,
    required this.optionType,
    required this.label,
    this.iconName,
    required this.isDefault,
  });

  factory ReservationOptionModel.fromJson(Map<String, dynamic> json) {
    return ReservationOptionModel(
      id: (json['id'] as num).toInt(),
      optionType: (json['option_type'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      iconName: json['icon_name']?.toString(),
      isDefault: json['is_default'] == true,
    );
  }
}

class CartItem {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final int quantity;

  const CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  CartItem copyWith({int? quantity}) => CartItem(
        id: id,
        name: name,
        price: price,
        imageUrl: imageUrl,
        quantity: quantity ?? this.quantity,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'quantity': quantity,
      };
}

class AppDataBundle {
  final SiteSettingsModel settings;
  final Map<String, PageSectionModel> pages;
  final List<PhilosophyItemModel> philosophyItems;
  final List<AboutDifferenceModel> differences;
  final List<JourneyMilestoneModel> milestones;
  final List<MenuCategoryModel> menuCategories;
  final List<MenuItemModel> menuItems;
  final List<GalleryCategoryModel> galleryCategories;
  final List<GalleryItemModel> galleryItems;
  final List<OfferModel> offers;
  final List<EventCardModel> events;
  final List<ReviewModel> reviews;
  final List<ReservationOptionModel> reservationOptions;

  const AppDataBundle({
    required this.settings,
    required this.pages,
    required this.philosophyItems,
    required this.differences,
    required this.milestones,
    required this.menuCategories,
    required this.menuItems,
    required this.galleryCategories,
    required this.galleryItems,
    required this.offers,
    required this.events,
    required this.reviews,
    required this.reservationOptions,
  });

  List<ReservationOptionModel> optionsOf(String type) =>
      reservationOptions.where((o) => o.optionType == type).toList();

  AppDataBundle copyWith({List<ReviewModel>? reviews}) {
    return AppDataBundle(
      settings: settings,
      pages: pages,
      philosophyItems: philosophyItems,
      differences: differences,
      milestones: milestones,
      menuCategories: menuCategories,
      menuItems: menuItems,
      galleryCategories: galleryCategories,
      galleryItems: galleryItems,
      offers: offers,
      events: events,
      reviews: reviews ?? this.reviews,
      reservationOptions: reservationOptions,
    );
  }
}
