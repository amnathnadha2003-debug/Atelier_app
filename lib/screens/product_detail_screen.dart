import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';
import '../services/cart_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/network_image_widget.dart';
import '../widgets/app_bar_widget.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedColorIndex = 0;
  int _selectedSizeIndex = 1;
  int _quantity = 1;
  bool _careExpanded = false;
  bool _shippingExpanded = false;
  bool _isFavorited = false;
  int _mainImageIndex = 0;

  // Related products loaded from Firestore
  List<ProductModel> _relatedProducts = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadRelated();
  }

  Future<void> _loadRelated() async {
    final product = ModalRoute.of(context)?.settings.arguments as ProductModel?;
    if (product == null) return;
    final all = await ProductService.getByGender(product.gender);
    setState(() {
      _relatedProducts =
          all.where((p) => p.id != product.id).take(4).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Receive the ProductModel passed from home/collection screen
    final product =
        ModalRoute.of(context)?.settings.arguments as ProductModel?;

    if (product == null) {
      return const Scaffold(
        body: Center(child: Text('Product not found.')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            const AtelierAppBar(showBack: true),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImageSection(product),
                    _buildProductInfo(product),
                    _buildColorSelector(product),
                    _buildSizeSelector(product),
                    _buildQuantityRow(),
                    _buildActionButtons(context, product),
                    _buildExpandable(
                      'COMPOSITION & CARE',
                      _careExpanded,
                      'Shell: 100% Virgin Wool. Lining: 100% Silk.\nDry clean only. Do not bleach. Iron on low heat.',
                      () => setState(() => _careExpanded = !_careExpanded),
                    ),
                    _buildExpandable(
                      'SHIPPING & RETURNS',
                      _shippingExpanded,
                      'Free standard delivery on orders above LKR 5,000.\nExpress delivery available. Returns accepted within 30 days.',
                      () => setState(
                          () => _shippingExpanded = !_shippingExpanded),
                    ),
                    if (_relatedProducts.isNotEmpty)
                      _buildCompleteLook(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            AtelierBottomNavBar(
              currentIndex: 0,
              onTap: (i) {
                if (i == 0) Navigator.pushReplacementNamed(context, '/home');
                if (i == 2) Navigator.pushNamed(context, '/cart');
                if (i == 3) Navigator.pushNamed(context, '/profile');
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Image section — uses the product's single imageUrl ─────────────
  Widget _buildImageSection(ProductModel product) {
    // We only have one image per product; thumbnails show the same image
    // tinted differently to simulate multiple angles
    final images = [product.imageUrl, product.imageUrl, product.imageUrl];

    return Column(
      children: [
        Stack(
          children: [
            AtelierImage(url: images[_mainImageIndex], height: 420),
            Positioned(
              top: 14, right: 14,
              child: GestureDetector(
                onTap: () => setState(() => _isFavorited = !_isFavorited),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isFavorited ? Icons.favorite : Icons.favorite_border,
                    size: 18,
                    color: _isFavorited ? AppTheme.saleRed : AppTheme.textDark,
                  ),
                ),
              ),
            ),
            if (product.badge.isNotEmpty)
              Positioned(
                bottom: 14, left: 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  color: product.badge == 'NEW'
                      ? AppTheme.primaryGreen
                      : const Color(0xFFB45309),
                  child: Text(product.badge,
                      style: GoogleFonts.jost(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: Colors.white)),
                ),
              ),
          ],
        ),
        // Thumbnail row
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: List.generate(images.length, (i) {
              final isActive = _mainImageIndex == i;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => setState(() => _mainImageIndex = i),
                  child: Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isActive
                            ? AppTheme.primaryGreen
                            : AppTheme.borderLight,
                        width: isActive ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: AtelierImage(
                      url: images[i],
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  // ── Product info — name, price, description from Firestore ─────────
  Widget _buildProductInfo(ProductModel product) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(product.category,
                  style: GoogleFonts.jost(
                      fontSize: 10,
                      letterSpacing: 2,
                      color: AppTheme.textLight)),
              const Spacer(),
              Row(
                children: List.generate(
                    5,
                    (i) => Icon(i < 4 ? Icons.star : Icons.star_border,
                        size: 14, color: AppTheme.primaryGreen)),
              ),
              const SizedBox(width: 4),
              Text('(128)',
                  style: GoogleFonts.jost(
                      fontSize: 11, color: AppTheme.textLight)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            style: GoogleFonts.cormorantGaramond(
                fontSize: 30,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
                height: 1.15),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(product.formattedPrice,
                  style: GoogleFonts.jost(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark)),
              if (product.hasSale) ...[
                const SizedBox(width: 10),
                Text(product.formattedOriginalPrice!,
                    style: GoogleFonts.jost(
                        fontSize: 14,
                        color: AppTheme.textLight,
                        decoration: TextDecoration.lineThrough)),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  color: AppTheme.saleRed,
                  child: Text('SALE',
                      style: GoogleFonts.jost(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.5)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            product.description,
            style: GoogleFonts.jost(
                fontSize: 13, color: AppTheme.textMedium, height: 1.7),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ── Color selector — built from product.colors list ────────────────
  Widget _buildColorSelector(ProductModel product) {
    // Map color name strings to Color values for swatches
    final swatchMap = <String, Color>{
      'Black': const Color(0xFF1A1A1A),
      'White': const Color(0xFFF5F5F0),
      'Ivory': const Color(0xFFF8F4EC),
      'Sage': const Color(0xFF8FAF88),
      'Terracotta': const Color(0xFFB8693A),
      'Midnight': const Color(0xFF2C3E50),
      'Champagne': const Color(0xFFE8D5A3),
      'Blush': const Color(0xFFE8B4B0),
      'Camel': const Color(0xFFC19A6B),
      'Navy': const Color(0xFF1B2A4A),
      'Ecru': const Color(0xFFF0EAD6),
      'Stone': const Color(0xFF9E9689),
      'Charcoal': const Color(0xFF36454F),
      'Sand': const Color(0xFFD4C5A9),
      'Oatmeal': const Color(0xFFE8DFD0),
      'Forest': const Color(0xFF3A5A40),
      'Khaki': const Color(0xFF8B7355),
      'Indigo': const Color(0xFF3D4C8A),
      'Pink': const Color(0xFFEFA8B0),
      'Lavender': const Color(0xFFB8A9C9),
      'Sky Blue': const Color(0xFF87CEEB),
      'Mint': const Color(0xFF98D8C8),
      'Teal': const Color(0xFF008080),
      'Dusty Rose': const Color(0xFFDCA0A0),
      'Pale Yellow': const Color(0xFFF5E6A3),
      'Dusty Blue': const Color(0xFF6A8EAE),
      'Light Wash': const Color(0xFFADC4D8),
      'Mid-Grey': const Color(0xFF7A7A7A),
      'Pale Pink': const Color(0xFFF4C2C2),
      'Blue': const Color(0xFF4A90D9),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('COLOR:',
                  style: GoogleFonts.jost(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: AppTheme.textMedium)),
              const SizedBox(width: 8),
              Text(product.colors[_selectedColorIndex],
                  style: GoogleFonts.jost(
                      fontSize: 11, color: AppTheme.textDark)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(product.colors.length, (i) {
              final colorName = product.colors[i];
              final swatch =
                  swatchMap[colorName] ?? const Color(0xFFCCCCCC);
              final isSelected = _selectedColorIndex == i;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedColorIndex = i),
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: swatch,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.primaryGreen
                            : Colors.transparent,
                        width: 2.5,
                      ),
                      boxShadow: isSelected
                          ? [
                              const BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 6,
                                  spreadRadius: 1)
                            ]
                          : [],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Size selector — built from product.sizes list ──────────────────
  Widget _buildSizeSelector(ProductModel product) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SELECT SIZE',
                  style: GoogleFonts.jost(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: AppTheme.textMedium)),
              Text('SIZE GUIDE',
                  style: GoogleFonts.jost(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: AppTheme.textMedium,
                      decoration: TextDecoration.underline)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(product.sizes.length, (i) {
              final isSelected = _selectedSizeIndex == i;
              return GestureDetector(
                onTap: () => setState(() => _selectedSizeIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 52, height: 46,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryGreen
                        : AppTheme.backgroundWhite,
                    border: Border.all(
                        color: isSelected
                            ? AppTheme.primaryGreen
                            : AppTheme.borderLight),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      product.sizes[i],
                      style: GoogleFonts.jost(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color:
                            isSelected ? Colors.white : AppTheme.textDark,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Row(
        children: [
          Text('QUANTITY',
              style: GoogleFonts.jost(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: AppTheme.textMedium)),
          const SizedBox(width: 20),
          _qtyBtn(Icons.remove,
              () { if (_quantity > 1) setState(() => _quantity--); }),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              _quantity.toString().padLeft(2, '0'),
              style: GoogleFonts.jost(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark),
            ),
          ),
          _qtyBtn(Icons.add, () => setState(() => _quantity++)),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
            border: Border.all(color: AppTheme.borderLight),
            borderRadius: BorderRadius.circular(4)),
        child: Icon(icon, size: 16, color: AppTheme.textDark),
      ),
    );
  }

  // ── Action buttons ─────────────────────────────────────────────────
  Widget _buildActionButtons(BuildContext context, ProductModel product) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () async {
                final selectedSize = product.sizes.isNotEmpty
                    ? product.sizes[_selectedSizeIndex]
                    : '';
                final selectedColor = product.colors.isNotEmpty
                    ? product.colors[_selectedColorIndex]
                    : '';
                try {
                  await CartService().addToCart(
                    product:  product,
                    size:     selectedSize,
                    color:    selectedColor,
                    quantity: _quantity,
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          '${product.name} added to cart!',
                          style: GoogleFonts.jost(fontSize: 13)),
                      backgroundColor: AppTheme.primaryGreen,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      action: SnackBarAction(
                        label: 'VIEW CART',
                        textColor: Colors.white,
                        onPressed: () =>
                            Navigator.pushNamed(context, '/cart'),
                      ),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to add to cart',
                          style: GoogleFonts.jost(fontSize: 13)),
                      backgroundColor: AppTheme.saleRed,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: const Text('ADD TO CART'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, '/checkout'),
              child: const Text('BUY NOW'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandable(
      String title, bool expanded, String content, VoidCallback onTap) {
    return Column(
      children: [
        const Divider(color: AppTheme.borderLight, height: 1),
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: GoogleFonts.jost(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: AppTheme.textDark)),
                Icon(
                    expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppTheme.textMedium,
                    size: 20),
              ],
            ),
          ),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(content,
                style: GoogleFonts.jost(
                    fontSize: 13,
                    color: AppTheme.textMedium,
                    height: 1.7)),
          ),
      ],
    );
  }

  Widget _buildCompleteLook() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: AppTheme.borderLight, height: 1),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('You may also like',
                  style: GoogleFonts.cormorantGaramond(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark)),
              Text('VIEW ALL',
                  style: GoogleFonts.jost(
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMedium,
                      decoration: TextDecoration.underline)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 260,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _relatedProducts.length,
            itemBuilder: (context, i) {
              final p = _relatedProducts[i];
              return GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/product',
                    arguments: p),
                child: Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                      color: AppTheme.backgroundWhite,
                      borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AtelierImage(
                        url: p.imageUrl,
                        height: 180,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.category,
                                style: GoogleFonts.jost(
                                    fontSize: 9,
                                    letterSpacing: 1.5,
                                    color: AppTheme.textLight)),
                            const SizedBox(height: 2),
                            Text(p.name,
                                style: GoogleFonts.cormorantGaramond(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textDark),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text(p.formattedPrice,
                                style: GoogleFonts.jost(
                                    fontSize: 12,
                                    color: AppTheme.textDark)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}