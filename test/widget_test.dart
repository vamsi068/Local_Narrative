import 'package:flutter_test/flutter_test.dart';
import 'package:local_narrative/core/supabase_config.dart';
import 'package:local_narrative/models/cafe_models.dart';
import 'package:local_narrative/services/cafe_repository.dart';

void main() {
  test('SupabaseConfig uses provided project URL and publishable key', () {
    expect(SupabaseConfig.projectUrl, 'https://imgbfimjsjbyuayzomfh.supabase.co');
    expect(SupabaseConfig.dataApiUrl,
        'https://imgbfimjsjbyuayzomfh.supabase.co/rest/v1/');
    expect(SupabaseConfig.publishableKey,
        'sb_publishable_jIZLM8HXmgXIUSKIJtbWcQ_GbRlMS25');
  });

  test('CartController calculates totals and NARRATIVE20 promo discount', () {
    final cart = CartController();
    cart.addItem(
      id: 'menu_1',
      name: 'Signature Cold Brew',
      price: 180,
      imageUrl: 'https://example.com/brew.jpg',
    );
    cart.addItem(
      id: 'menu_2',
      name: 'Butter Croissant',
      price: 140,
      imageUrl: 'https://example.com/croissant.jpg',
    );

    expect(cart.totalCount, 2);
    expect(cart.subtotal, 320);

    cart.applyPromo('NARRATIVE20');
    expect(cart.discount, 64);
    expect(cart.total, 256);
  });

  test('MenuItemModel deserializes Supabase JSON cleanly', () {
    final model = MenuItemModel.fromJson({
      'id': 1,
      'category_slug': 'cold-brews',
      'name': 'Signature Cold Brew',
      'description': 'Slow-steeped, smooth & bold.',
      'price': 180,
      'rating': 4.9,
      'badge_text': 'Bestseller',
      'image_url': 'https://example.com/coldbrew.jpg',
      'is_veg': true,
      'is_featured': true,
    });

    expect(model.name, 'Signature Cold Brew');
    expect(model.price, 180.0);
    expect(model.rating, 4.9);
    expect(model.isVeg, isTrue);
  });
}
