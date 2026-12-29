import 'package:material_ui/material_ui.dart';
import '../models/cafe_models.dart';
import '../services/cafe_repository.dart';
import '../theme/app_theme.dart';
import 'botanical_widgets.dart';

Future<void> showCartModal({
  required BuildContext context,
  required CartController cart,
  required SiteSettingsModel settings,
  required CafeRepository repository,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _CartDialog(
      cart: cart,
      settings: settings,
      repository: repository,
    ),
  );
}

class _CartDialog extends StatefulWidget {
  const _CartDialog({
    required this.cart,
    required this.settings,
    required this.repository,
  });

  final CartController cart;
  final SiteSettingsModel settings;
  final CafeRepository repository;

  @override
  State<_CartDialog> createState() => _CartDialogState();
}

class _CartDialogState extends State<_CartDialog> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _promoCtrl = TextEditingController();
  String _orderType = 'Dine In';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.cart.appliedPromoCode != null) {
      _promoCtrl.text = widget.cart.appliedPromoCode!;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_nameCtrl.text.trim().length < 2 || _phoneCtrl.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter your name and phone number.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await widget.repository.submitOrder(
        customerName: _nameCtrl.text,
        phoneNumber: _phoneCtrl.text,
        orderType: _orderType,
        promoCode: widget.cart.appliedPromoCode,
        subtotal: widget.cart.subtotal,
        discount: widget.cart.discount,
        total: widget.cart.total,
        items: widget.cart.items,
      );
      widget.cart.clear();
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.forest,
          content: Text('Order placed! Your fresh brew is being prepared.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not place order: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sym = widget.settings.currencySymbol;
    return ListenableBuilder(
      listenable: widget.cart,
      builder: (context, _) {
        final items = widget.cart.items;
        return Dialog(
          backgroundColor: AppColors.creamCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480, maxHeight: 680),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Your Order Bag', style: AppTheme.serif(size: 24)),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded,
                            color: AppColors.forest),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.borderLight),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(Icons.local_cafe_outlined,
                                size: 42, color: AppColors.terracotta),
                            const SizedBox(height: 12),
                            Text(
                              'Your bag is empty. Add coffee, bakes, or combos from the menu.',
                              textAlign: TextAlign.center,
                              style: AppTheme.sans(
                                  size: 14, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...items.map((item) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    children: [
                                      AppNetworkImage(
                                        url: item.imageUrl,
                                        width: 52,
                                        height: 52,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.name,
                                              style: AppTheme.sans(
                                                size: 14,
                                                weight: FontWeight.w600,
                                                color: AppColors.forest,
                                              ),
                                            ),
                                            Text(
                                              '$sym${item.price.toStringAsFixed(0)} each',
                                              style: AppTheme.sans(
                                                size: 12,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            onPressed: () => widget.cart
                                                .decrementItem(item.id),
                                            icon: const Icon(
                                                Icons.remove_circle_outline,
                                                size: 20,
                                                color: AppColors.forest),
                                          ),
                                          Text(
                                            '${item.quantity}',
                                            style: AppTheme.sans(
                                              weight: FontWeight.w700,
                                              color: AppColors.forest,
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () =>
                                                widget.cart.addItem(
                                              id: item.id,
                                              name: item.name,
                                              price: item.price,
                                              imageUrl: item.imageUrl,
                                            ),
                                            icon: const Icon(
                                                Icons.add_circle_rounded,
                                                size: 20,
                                                color: AppColors.forest),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                )),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _promoCtrl,
                                    decoration: const InputDecoration(
                                      hintText: 'Promo code (e.g. NARRATIVE20)',
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: () =>
                                      widget.cart.applyPromo(_promoCtrl.text),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.forest,
                                    side: const BorderSide(
                                        color: AppColors.border),
                                  ),
                                  child: const Text('Apply'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              children: ['Dine In', 'Takeaway'].map((type) {
                                final selected = _orderType == type;
                                return ChoiceChip(
                                  label: Text(type),
                                  selected: selected,
                                  selectedColor: AppColors.forest,
                                  labelStyle: AppTheme.sans(
                                    size: 12.5,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.forest,
                                  ),
                                  onSelected: (_) =>
                                      setState(() => _orderType = type),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Your Name',
                                hintText: 'e.g. Aarav Sharma',
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _phoneCtrl,
                              decoration: InputDecoration(
                                labelText: 'Phone Number',
                                hintText: widget.settings.phonePrimary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.creamSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  _summaryRow('Subtotal',
                                      '$sym${widget.cart.subtotal.toStringAsFixed(0)}'),
                                  if (widget.cart.discount > 0) ...[
                                    const SizedBox(height: 4),
                                    _summaryRow(
                                      'Discount (${widget.cart.appliedPromoCode})',
                                      '-$sym${widget.cart.discount.toStringAsFixed(0)}',
                                      highlight: true,
                                    ),
                                  ],
                                  const Divider(height: 16),
                                  _summaryRow(
                                    'Total',
                                    '$sym${widget.cart.total.toStringAsFixed(0)}',
                                    bold: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            ForestPillButton(
                              label: 'Confirm Order',
                              fullWidth: true,
                              loading: _submitting,
                              onPressed: _placeOrder,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _summaryRow(String label, String val,
      {bool bold = false, bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTheme.sans(
            size: bold ? 15 : 13,
            weight: bold ? FontWeight.w700 : FontWeight.w500,
            color: highlight ? AppColors.terracotta : AppColors.forest,
          ),
        ),
        Text(
          val,
          style: AppTheme.sans(
            size: bold ? 16 : 13.5,
            weight: bold ? FontWeight.w700 : FontWeight.w600,
            color: highlight ? AppColors.terracotta : AppColors.forest,
          ),
        ),
      ],
    );
  }
}
