import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bar_widget.dart';
import '../../widgets/network_image_widget.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});
  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final List<Map<String, dynamic>> _items = [
    {'category':'MODERN MINIMALIST','name':'Oslo Linen Wrap Dress','price':'LKR 8,500','image':'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=400&q=80'},
    {'category':'OUTERWEAR','name':'Classic Camel Wool Coat','price':'LKR 45,000','image':'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=400&q=80'},
    {'category':'KNITWEAR','name':'Pure Cashmere Sweater','price':'LKR 12,500','image':'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=400&q=80'},
    {'category':'TAILORED','name':'Structured Linen Blazer','price':'LKR 22,000','image':'https://images.unsplash.com/photo-1532453288672-3a27e9be9efd?w=400&q=80'},
    {'category':'HERITAGE','name':'Navy Tailored Overcoat','price':'LKR 24,900','image':'https://images.unsplash.com/photo-1617137968427-85924c800a22?w=400&q=80'},
    {'category':'SIGNATURE','name':'Architectural Silk Midi','price':'LKR 18,500','image':'https://images.unsplash.com/photo-1496747611176-843222e1e57c?w=400&q=80'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(child: Column(children: [
        const AtelierAppBar(showBack: true),
        Expanded(child: SingleChildScrollView(child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Wishlist', style: GoogleFonts.cormorantGaramond(
                    fontSize: 28, fontWeight: FontWeight.w600, color: AppTheme.primaryGreen)),
                Text('${_items.length} saved items', style: GoogleFonts.jost(
                    fontSize: 13, color: AppTheme.textMedium)),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 12,
                  crossAxisSpacing: 8, childAspectRatio: 0.62),
              itemCount: _items.length,
              itemBuilder: (context, i) {
                final p = _items[i];
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Stack(children: [
                    AtelierImage(url: p['image']!, borderRadius: BorderRadius.circular(8)),
                    Positioned(top: 8, right: 8,
                      child: GestureDetector(
                        onTap: () => setState(() => _items.removeAt(i)),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.92), shape: BoxShape.circle),
                          child: const Icon(Icons.favorite, size: 14, color: AppTheme.saleRed),
                        ),
                      ),
                    ),
                  ])),
                  const SizedBox(height: 6),
                  Text(p['category']!, style: GoogleFonts.jost(
                      fontSize: 9, letterSpacing: 1.5, color: AppTheme.textLight)),
                  const SizedBox(height: 2),
                  Text(p['name']!, style: GoogleFonts.cormorantGaramond(
                      fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textDark),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(p['price']!, style: GoogleFonts.jost(
                      fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textDark)),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity, height: 34,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 34),
                          padding: EdgeInsets.zero),
                      child: Text('ADD TO CART', style: GoogleFonts.jost(
                          fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1)),
                    ),
                  ),
                ]);
              },
            ),
          ),
          const SizedBox(height: 24),
        ]))),
      ])),
    );
  }
}
