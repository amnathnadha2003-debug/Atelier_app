import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class AtelierAppBar extends StatelessWidget {
  final bool showBack;
  final int cartCount;

  const AtelierAppBar({
    super.key,
    this.showBack = false,
    this.cartCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.backgroundWhite,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Left: back arrow OR hamburger that opens the Scaffold drawer
          GestureDetector(
            onTap: () {
              if (showBack) {
                Navigator.maybePop(context);
              } else {
                Scaffold.of(context).openDrawer();
              }
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              child: Icon(
                showBack ? Icons.arrow_back_ios_new : Icons.menu,
                size: showBack ? 18 : 22,
                color: AppTheme.textDark,
              ),
            ),
          ),
          const Spacer(),
          // Centre: brand name taps home
          GestureDetector(
            onTap: () => Navigator.pushNamedAndRemoveUntil(
                context, '/home', (route) => false),
            child: Text(
              'A T E L I E R',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 5,
                color: AppTheme.textDark,
              ),
            ),
          ),
          const Spacer(),
          // Right: shopping bag → always goes to /cart
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/cart'),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.borderLight),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.shopping_bag_outlined,
                      size: 20, color: AppTheme.textDark),
                ),
                if (cartCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                          color: AppTheme.primaryGreen,
                          shape: BoxShape.circle),
                      child: Center(
                        child: Text('$cartCount',
                            style: GoogleFonts.jost(
                                fontSize: 9,
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
