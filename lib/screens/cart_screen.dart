import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/network_image_widget.dart'; // exports AtelierImage
import '../widgets/app_bar_widget.dart';
import '../models/cart_item_model.dart';
import '../services/cart_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService _cartService = CartService();
  final _promoController = TextEditingController();
  bool _promoApplied = false;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  String _fmt(int price) {
    return 'LKR ${price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            const AtelierAppBar(showBack: true),
            Expanded(
              child: StreamBuilder<List<CartItemModel>>(
                stream: _cartService.getCartItems(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: AppTheme.primaryGreen, strokeWidth: 2),
                    );
                  }

                  final items = snap.data ?? [];

                  if (items.isEmpty) return _buildEmptyCart();

                  final subtotal =
                      items.fold(0, (s, i) => s + i.price * i.quantity);
                  final discount =
                      _promoApplied ? (subtotal * 0.1).toInt() : 0;
                  const delivery = 350;
                  final total = subtotal - discount + delivery;

                  return Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            // Header
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'MY CART (${items.length})',
                                  style: GoogleFonts.jost(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 2,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _cartService.clearCart(),
                                  child: Text(
                                    'CLEAR ALL',
                                    style: GoogleFonts.jost(
                                      fontSize: 10,
                                      letterSpacing: 1.5,
                                      color: AppTheme.textLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Cart items
                            ...items.map((item) => _buildCartItem(item)),

                            const SizedBox(height: 20),

                            // Promo code
                            _buildPromoSection(),

                            const SizedBox(height: 20),

                            // Order summary
                            _buildOrderSummary(
                                subtotal, discount, delivery, total),
                          ],
                        ),
                      ),

                      // Checkout bar
                      _buildCheckoutBar(total, items),
                    ],
                  );
                },
              ),
            ),
            AtelierBottomNavBar(
              currentIndex: 2,
              onTap: (i) {
                if (i == 0) Navigator.pushReplacementNamed(context, '/home');
                if (i == 1) Navigator.pushNamed(context, '/collection');
                if (i == 3) Navigator.pushNamed(context, '/profile');
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────
  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined,
              size: 64, color: AppTheme.textLight.withOpacity(0.4)),
          const SizedBox(height: 20),
          Text('Your cart is empty',
              style: GoogleFonts.cormorantGaramond(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textMedium)),
          const SizedBox(height: 8),
          Text('Add pieces you love to get started',
              style:
                  GoogleFonts.jost(fontSize: 13, color: AppTheme.textLight)),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: () =>
                Navigator.pushReplacementNamed(context, '/home'),
            child: Text('CONTINUE SHOPPING',
                style: GoogleFonts.jost(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5)),
          ),
        ],
      ),
    );
  }

  // ── Single cart item row ───────────────────────────────────────────
  Widget _buildCartItem(CartItemModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          // FIX 1: AtelierImage (not NetworkImageWidget), url: (not imageUrl:)
          // FIX 2: borderRadius goes directly on AtelierImage, no need for
          //        a wrapping ClipRRect — AtelierImage handles it internally
          AtelierImage(
            url: item.image,
            width: 80,
            height: 96,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.category,
                    style: GoogleFonts.jost(
                        fontSize: 9,
                        letterSpacing: 1.5,
                        color: AppTheme.textLight)),
                const SizedBox(height: 2),
                Text(item.name,
                    style: GoogleFonts.cormorantGaramond(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textDark),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('${item.color} · ${item.size}',
                    style: GoogleFonts.jost(
                        fontSize: 11, color: AppTheme.textLight)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Quantity controls
                    Row(
                      children: [
                        _qtyBtn(Icons.remove, () {
                          _cartService.updateQuantity(
                              item.id, item.quantity - 1);
                        }),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 10),
                          child: Text('${item.quantity}',
                              style: GoogleFonts.jost(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textDark)),
                        ),
                        _qtyBtn(Icons.add, () {
                          _cartService.updateQuantity(
                              item.id, item.quantity + 1);
                        }),
                      ],
                    ),
                    Text(
                      item.formattedTotal,
                      style: GoogleFonts.jost(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryGreen),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Remove ×
          GestureDetector(
            onTap: () => _cartService.removeFromCart(item.id),
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Icon(Icons.close, size: 16, color: AppTheme.textLight),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.borderLight),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 12, color: AppTheme.textDark),
      ),
    );
  }

  // ── Promo code field ───────────────────────────────────────────────
  Widget _buildPromoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _promoController,
              enabled: !_promoApplied,
              decoration: InputDecoration(
                hintText: _promoApplied
                    ? 'ATELIER10 applied ✓'
                    : 'Promo code (ATELIER10)',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              style: GoogleFonts.jost(fontSize: 13),
            ),
          ),
          GestureDetector(
            onTap: _promoApplied
                ? null
                : () {
                    final code =
                        _promoController.text.trim().toUpperCase();
                    if (code == 'ATELIER10') {
                      setState(() => _promoApplied = true);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('10% discount applied!',
                            style: GoogleFonts.jost(fontSize: 13)),
                        backgroundColor: AppTheme.primaryGreen,
                        behavior: SnackBarBehavior.floating,
                      ));
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Invalid promo code',
                            style: GoogleFonts.jost(fontSize: 13)),
                        backgroundColor: Colors.red.shade700,
                        behavior: SnackBarBehavior.floating,
                      ));
                    }
                  },
            child: Text(
              _promoApplied ? 'APPLIED' : 'APPLY',
              style: GoogleFonts.jost(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: _promoApplied
                    ? AppTheme.textLight
                    : AppTheme.primaryGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Price breakdown ────────────────────────────────────────────────
  Widget _buildOrderSummary(
      int subtotal, int discount, int delivery, int total) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal', _fmt(subtotal)),
          if (_promoApplied) ...[
            const SizedBox(height: 8),
            _summaryRow('Discount (10%)', '- ${_fmt(discount)}',
                color: AppTheme.primaryGreen),
          ],
          const SizedBox(height: 8),
          _summaryRow('Delivery', _fmt(delivery)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppTheme.borderLight),
          ),
          _summaryRow('Total', _fmt(total), isBold: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.jost(
                fontSize: 13,
                color: AppTheme.textMedium,
                fontWeight:
                    isBold ? FontWeight.w600 : FontWeight.w400)),
        Text(value,
            style: GoogleFonts.jost(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: color ??
                    (isBold ? AppTheme.textDark : AppTheme.textMedium))),
      ],
    );
  }

  // ── Bottom checkout bar ────────────────────────────────────────────
  Widget _buildCheckoutBar(int total, List<CartItemModel> items) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        border:
            Border(top: BorderSide(color: AppTheme.borderLight)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamed(
            context,
            '/checkout',
            arguments: {'items': items, 'total': total},
          ),
          child: Text(
            'PROCEED TO CHECKOUT  ·  ${_fmt(total)}',
            style: GoogleFonts.jost(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5),
          ),
        ),
      ),
    );
  }
}