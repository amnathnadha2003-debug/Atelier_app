import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/network_image_widget.dart';
import '../widgets/app_bar_widget.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  int _selectedCategory = 0;
  final List<String> _categories = ['ALL', 'WOMEN', 'MEN', 'KIDS'];
  final ProductService _productService = ProductService();

  // FIX 1: Guard — route args are read only once, not on every dependency change
  bool _argsLoaded = false;

  // FIX 2: Cache one stream per category key so switching tabs never
  // recreates a stream — prevents flicker and redundant Firestore reads.
  late final Map<String, Stream<List<ProductModel>>> _streamCache;

  @override
  void initState() {
    super.initState();
    // FIX 2: Build all streams once at init time
    _streamCache = {
      'ALL': _productService.getProducts(),
      'WOMEN': _productService.getProducts(gender: 'WOMEN'),
      'MEN': _productService.getProducts(gender: 'MEN'),
      'KIDS': _productService.getProducts(gender: 'KIDS'),
    };
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // FIX 1: Only read route args once — subsequent dependency changes
    // (keyboard open, MediaQuery update, etc.) must NOT reset the user's
    // manually selected tab back to the original arg value.
    if (!_argsLoaded) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args['gender'] != null) {
        final gender = args['gender'] as String;
        final idx = _categories.indexOf(gender);
        if (idx >= 0) {
          // Use setState only if index actually differs to avoid extra rebuild
          if (idx != _selectedCategory) {
            setState(() => _selectedCategory = idx);
          }
        }
      }
      _argsLoaded = true;
    }
  }

  // FIX 3: Centralised tab-switch method with early-return guard
  void _onCategoryTap(int i) {
    if (i == _selectedCategory) return; // same tab — no rebuild needed
    setState(() => _selectedCategory = i);
  }

  // Returns the correct cached stream for the active category
  Stream<List<ProductModel>> get _activeStream =>
      _streamCache[_categories[_selectedCategory]]!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            const AtelierAppBar(),
            _buildCategoryTabs(),
            Expanded(
              child: StreamBuilder<List<ProductModel>>(
                // FIX 2: Use cached stream — not a new instance each build
                stream: _activeStream,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: AppTheme.primaryGreen, strokeWidth: 2),
                    );
                  }
                  if (snap.hasError) {
                    return _buildErrorState();
                  }
                  final products = snap.data ?? [];
                  if (products.isEmpty) {
                    // FIX 6: Empty state has an icon + action button
                    return _buildEmptyState();
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      // FIX 7: 0.58 gives enough vertical room for 2-line
                      // product names on narrow screens without overflow
                      childAspectRatio: 0.58,
                    ),
                    itemCount: products.length,
                    itemBuilder: (_, i) => _buildProductCard(products[i]),
                  );
                },
              ),
            ),
            AtelierBottomNavBar(
              currentIndex: 1,
              onTap: (i) {
                // FIX 5: Use pushNamed consistently for all tabs so the back
                // stack is preserved and Android back button works correctly.
                if (i == 0) Navigator.pushNamed(context, '/home');
                if (i == 2) Navigator.pushNamed(context, '/cart');
                if (i == 3) Navigator.pushNamed(context, '/profile');
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Category tabs ────────────────────────────────────────────────────────────

  Widget _buildCategoryTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: List.generate(_categories.length, (i) {
          final isSelected = i == _selectedCategory;
          return GestureDetector(
            // FIX 3: Uses guarded method — no spurious rebuild on same tab
            onTap: () => _onCategoryTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 18),
              padding: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected
                        ? AppTheme.primaryGreen
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
              ),
              child: Text(
                _categories[i],
                style: GoogleFonts.jost(
                  fontSize: 12,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                  letterSpacing: 1.5,
                  color: isSelected
                      ? AppTheme.primaryGreen
                      : AppTheme.textLight,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── Empty / error states ─────────────────────────────────────────────────────

  // FIX 6: Proper empty state with icon and navigation action
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: AppTheme.textLight.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 20),
            Text(
              'No products found',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: AppTheme.textMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try another category or check back later.',
              textAlign: TextAlign.center,
              style: GoogleFonts.jost(
                  fontSize: 13, color: AppTheme.textLight),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => _onCategoryTap(0), // reset to ALL
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.primaryGreen),
                foregroundColor: AppTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                'VIEW ALL',
                style: GoogleFonts.jost(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off_outlined,
              size: 48, color: AppTheme.textLight.withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(
            'Failed to load products',
            style:
                GoogleFonts.jost(fontSize: 14, color: AppTheme.textMedium),
          ),
          const SizedBox(height: 8),
          Text(
            'Check your connection and try again.',
            style:
                GoogleFonts.jost(fontSize: 12, color: AppTheme.textLight),
          ),
        ],
      ),
    );
  }

  // ── Product card ─────────────────────────────────────────────────────────────

  Widget _buildProductCard(ProductModel product) {
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, '/product', arguments: product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                // FIX 4: SizedBox.expand wraps the Container so the Stack
                // always has a fully-sized, explicitly constrained child —
                // prevents "RenderBox was not laid out" on some Flutter versions.
                SizedBox.expand(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xFFF0EFE9),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AtelierImage(
                        url: product.image,
                        fit: BoxFit.cover,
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
          ),
          const SizedBox(height: 8),
          Text(
            product.category,
            style: GoogleFonts.jost(
                fontSize: 8,
                letterSpacing: 1.5,
                color: AppTheme.textLight),
          ),
          const SizedBox(height: 2),
          Text(
            product.name,
            maxLines: 2,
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
    );
  }
}