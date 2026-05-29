import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/network_image_widget.dart';
import '../widgets/app_bar_widget.dart';
import '../services/product_service.dart';
import '../models/product_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategory = 0;
  final ProductService _productService = ProductService();
  final Map<String, Stream<List<ProductModel>>> _streamCache = {};

  final List<String> _categories = ['WOMEN', 'MEN', 'KIDS'];
  final List<String> _sectionTitles = [
    "The Women's Edit",
    "The Men's Edit",
    "The Kids' Edit",
  ];
  final List<int> _sectionCounts = [10, 8, 5];

  // Full-width banner images per category (landscape, high quality)
  final List<String> _bannerImages = [
    'https://images.unsplash.com/photo-1469334031218-e382a71b716b?w=800&q=80',
    'https://images.unsplash.com/photo-1489980557514-251d61e3eeb6?w=800&q=80',
    'https://images.unsplash.com/photo-1503944168849-8bf86875bbd8?w=800&q=80',
  ];

  // Promo card image (the small square card on the left — fashion woman)
  final String _promoImage =
      'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=400&q=80';

  String get _userName {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'User';
    final name = user.displayName ?? '';
    return name.isNotEmpty ? name.split(' ').first : 'User';
  }

  @override
  void initState() {
    super.initState();
    for (final cat in _categories) {
      _streamCache[cat] = _productService.getProducts(gender: cat);
    }
    _productService.seedProducts();
  }

  void _onCategoryTap(int i) {
    if (i == _selectedCategory) return;
    setState(() => _selectedCategory = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      drawer: _buildDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            const AtelierAppBar(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGreetingSection(),
                    _buildPromoCard(),
                    _buildCategoryChips(),
                    _buildFeaturedHeader(),
                    _buildProductList(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
            AtelierBottomNavBar(
              currentIndex: 0,
              onTap: (i) {
                if (i == 1) Navigator.pushNamed(context, '/collection');
                if (i == 2) Navigator.pushNamed(context, '/cart');
                if (i == 3) Navigator.pushNamed(context, '/profile');
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Drawer ───────────────────────────────────────────────────────────────────

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppTheme.backgroundWhite,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Text(
                'A T E L I E R',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 6,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ),
            const Divider(color: AppTheme.borderLight),
            _drawerItem(Icons.home_outlined, 'Home', () {
              Navigator.pop(context);
            }),
            _drawerItem(Icons.search_outlined, 'Collection', () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/collection');
            }),
            _drawerItem(Icons.shopping_bag_outlined, 'My Cart', () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/cart');
            }),
            _drawerItem(Icons.receipt_long_outlined, 'My Orders', () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/profile/orders');
            }),
            _drawerItem(Icons.person_outline, 'Profile', () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/profile');
            }),
            const Spacer(),
            const Divider(color: AppTheme.borderLight),
            _drawerItem(Icons.logout, 'Sign Out', () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, '/', (r) => false);
              }
            }, color: Colors.red),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, VoidCallback onTap,
      {Color? color}) {
    return ListTile(
      leading:
          Icon(icon, size: 20, color: color ?? AppTheme.textMedium),
      title: Text(
        label,
        style: GoogleFonts.jost(
          fontSize: 14,
          color: color ?? AppTheme.textDark,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
    );
  }

  // ── Greeting: "CURATED JUST FOR YOU / Hello, User" ───────────────────────────

  Widget _buildGreetingSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CURATED JUST FOR YOU',
            style: GoogleFonts.jost(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 2.5,
              color: AppTheme.textLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Hello, $_userName',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  // ── Promo card: small square card left + sale badge ──────────────────────────
  // Matches the screenshot: a card ~200px wide on the left with a green overlay
  // text "LIMITED EDITION RELEASE / MEGA / SALE" and a red circle "UP TO 50% OFF"
  // with a "SHOP COLLECTION" button, and empty space to the right.

  Widget _buildPromoCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 210,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Promo card ──────────────────────────────────────────────────
            Stack(
              children: [
                // Base image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 200,
                    height: 210,
                    child: NetworkImageWidget(
                      imageUrl: _promoImage,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                // Dark green gradient overlay
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 200,
                    height: 210,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.primaryGreen.withValues(alpha: 0.82),
                          AppTheme.primaryGreen.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                ),
                // Text content
                Positioned(
                  top: 16,
                  left: 16,
                  right: 48,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LIMITED EDITION RELEASE',
                        style: GoogleFonts.jost(
                          fontSize: 8,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.5,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'MEGA\nSALE',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 38,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 0.95,
                        ),
                      ),
                    ],
                  ),
                ),
                // "SHOP COLLECTION" button at bottom
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: GestureDetector(
                    onTap: () =>
                        Navigator.pushNamed(context, '/collection'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'SHOP COLLECTION',
                        style: GoogleFonts.jost(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ),
                ),
                // Red circle "UP TO 50% OFF" — overlapping top-right edge
                Positioned(
                  top: 60,
                  right: -14,
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE63946),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'UP TO',
                            style: GoogleFonts.jost(
                              fontSize: 6.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            '50%',
                            style: GoogleFonts.jost(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            'OFF',
                            style: GoogleFonts.jost(
                              fontSize: 6.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Right side is empty space (as in screenshot)
            const Spacer(),
          ],
        ),
      ),
    );
  }

  // ── Category chips: WOMEN (filled) | MEN | KIDS ──────────────────────────────

  Widget _buildCategoryChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: List.generate(_categories.length, (i) {
          final isSelected = i == _selectedCategory;
          return GestureDetector(
            onTap: () => _onCategoryTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(
                  horizontal: 22, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primaryGreen
                    : AppTheme.backgroundWhite,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primaryGreen
                      : AppTheme.borderLight,
                  width: 1,
                ),
              ),
              child: Text(
                _categories[i],
                style: GoogleFonts.jost(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: isSelected ? Colors.white : AppTheme.textMedium,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── Featured header: "5 PIECES / The Women's Edit   VIEW ALL" ────────────────

  Widget _buildFeaturedHeader() {
    final gender = _categories[_selectedCategory];
    final count = _sectionCounts[_selectedCategory];
    final title = _sectionTitles[_selectedCategory];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count PIECES',
            style: GoogleFonts.jost(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 2,
              color: AppTheme.textLight,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  '/collection',
                  arguments: {'gender': gender},
                ),
                child: Text(
                  'VIEW ALL',
                  style: GoogleFonts.jost(
                    fontSize: 10,
                    letterSpacing: 2,
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Horizontal product list ───────────────────────────────────────────────────

  Widget _buildProductList() {
    final gender = _categories[_selectedCategory];
    final stream = _streamCache[gender]!;

    return StreamBuilder<List<ProductModel>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 280,
            child: Center(
              child: CircularProgressIndicator(
                  color: AppTheme.primaryGreen, strokeWidth: 2),
            ),
          );
        }
        if (snap.hasError) {
          return SizedBox(
            height: 280,
            child: Center(
              child: Text('Failed to load products',
                  style:
                      GoogleFonts.jost(color: AppTheme.textLight)),
            ),
          );
        }
        final products = snap.data ?? [];
        if (products.isEmpty) {
          return SizedBox(
            height: 280,
            child: Center(
              child: Text('No products found',
                  style:
                      GoogleFonts.jost(color: AppTheme.textLight)),
            ),
          );
        }
        // Full-width card — first product spans full width like in screenshot
        return Column(
          children: [
            // First product: full-width tall card
            _buildFullWidthCard(products[0]),
            if (products.length > 1) ...[
              const SizedBox(height: 12),
              // Rest: horizontal scrollable list
              SizedBox(
                height: 260,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: products.length - 1,
                  itemBuilder: (context, i) =>
                      _buildProductCard(products[i + 1]),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // Full-width card (first product, like the screenshot bottom banner)
  Widget _buildFullWidthCard(ProductModel product) {
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, '/product', arguments: product),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xFFF0EFE9),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetworkImageWidget(
                imageUrl: product.image,
                fit: BoxFit.cover,
              ),
              // Gradient overlay at bottom
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.5),
                    ],
                    stops: const [0.45, 1.0],
                  ),
                ),
              ),
              // Gender badge top-left
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    product.gender,
                    style: GoogleFonts.jost(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              // Favourite heart top-right
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.favorite_border,
                      size: 17, color: AppTheme.textMedium),
                ),
              ),
              // Product info at bottom
              Positioned(
                bottom: 14,
                left: 14,
                right: 14,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.category,
                            style: GoogleFonts.jost(
                              fontSize: 9,
                              letterSpacing: 1.5,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      product.formattedPrice,
                      style: GoogleFonts.jost(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Small card for horizontal list
  Widget _buildProductCard(ProductModel product) {
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, '/product', arguments: product),
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  width: 160,
                  height: 190,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      color: const Color(0xFFF0EFE9),
                      child: NetworkImageWidget(
                        imageUrl: product.image,
                        fit: BoxFit.cover,
                        width: 160,
                        height: 190,
                      ),
                    ),
                  ),
                ),
                if (product.badge.isNotEmpty)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        product.badge,
                        style: GoogleFonts.jost(
                          fontSize: 7,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              product.formattedPrice,
              style: GoogleFonts.jost(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
