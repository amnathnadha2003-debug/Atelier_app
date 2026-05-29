import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bar_widget.dart';

class LoyaltyScreen extends StatelessWidget {
  const LoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const int points = 2450;
    const int nextTier = 5000;
    final double progress = points / nextTier;

    final List<Map<String, dynamic>> history = [
      {'desc': 'Oslo Linen Wrap Dress purchase', 'pts': '+850', 'date': '12 Apr 2026', 'earn': true},
      {'desc': 'Navy Tailored Overcoat purchase', 'pts': '+2490', 'date': '28 Mar 2026', 'earn': true},
      {'desc': 'Redeemed for discount voucher', 'pts': '-500', 'date': '01 Mar 2026', 'earn': false},
      {'desc': 'Cashmere Sweater purchase', 'pts': '+1250', 'date': '14 Feb 2026', 'earn': true},
      {'desc': 'Refer a friend bonus', 'pts': '+200', 'date': '10 Jan 2026', 'earn': true},
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(child: Column(children: [
        const AtelierAppBar(showBack: true),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Loyalty Points', style: GoogleFonts.cormorantGaramond(
                fontSize: 28, fontWeight: FontWeight.w600, color: AppTheme.primaryGreen)),
            const SizedBox(height: 4),
            Text('Earn points on every purchase', style: GoogleFonts.jost(
                fontSize: 13, color: AppTheme.textMedium)),
            const SizedBox(height: 24),

            // Points card
            Container(
              width: double.infinity, padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [AppTheme.primaryGreen, Color(0xFF2D6A4F)]),
                  borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('YOUR BALANCE', style: GoogleFonts.jost(
                    fontSize: 10, letterSpacing: 2, color: Colors.white.withOpacity(0.7))),
                const SizedBox(height: 8),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('$points', style: GoogleFonts.cormorantGaramond(
                      fontSize: 52, fontWeight: FontWeight.w700, color: Colors.white, height: 1)),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('PTS', style: GoogleFonts.jost(
                        fontSize: 14, fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.8))),
                  ),
                ]),
                const SizedBox(height: 20),
                Text('GOLD MEMBER → PLATINUM MEMBER',
                    style: GoogleFonts.jost(fontSize: 9, letterSpacing: 1.5,
                        color: Colors.white.withOpacity(0.7))),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(height: 6),
                Text('${nextTier - points} points to Platinum',
                    style: GoogleFonts.jost(fontSize: 11, color: Colors.white.withOpacity(0.8))),
              ]),
            ),

            const SizedBox(height: 20),
            // Tier benefits
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: AppTheme.backgroundWhite, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderLight)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('GOLD MEMBER BENEFITS', style: GoogleFonts.jost(
                    fontSize: 11, fontWeight: FontWeight.w700,
                    letterSpacing: 1.5, color: AppTheme.textDark)),
                const SizedBox(height: 14),
                _benefit(Icons.local_shipping_outlined, 'Free standard delivery on all orders'),
                _benefit(Icons.card_giftcard_outlined, 'Birthday gift on every anniversary'),
                _benefit(Icons.access_time, 'Early access to new collections'),
                _benefit(Icons.discount_outlined, 'Exclusive members-only discounts'),
              ]),
            ),

            const SizedBox(height: 20),
            Text('Points History', style: GoogleFonts.cormorantGaramond(
                fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                  color: AppTheme.backgroundWhite, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderLight)),
              child: Column(
                children: history.asMap().entries.map((e) {
                  final i = e.key; final h = e.value;
                  return Column(children: [
                    if (i > 0) const Divider(height: 1, color: AppTheme.borderLight),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                              color: (h['earn'] as bool)
                                  ? AppTheme.primaryGreen.withOpacity(0.1)
                                  : AppTheme.saleRed.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8)),
                          child: Icon(
                              (h['earn'] as bool) ? Icons.add : Icons.remove,
                              size: 18,
                              color: (h['earn'] as bool) ? AppTheme.primaryGreen : AppTheme.saleRed),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(h['desc'] as String, style: GoogleFonts.jost(
                              fontSize: 13, color: AppTheme.textDark)),
                          Text(h['date'] as String, style: GoogleFonts.jost(
                              fontSize: 11, color: AppTheme.textLight)),
                        ])),
                        Text(h['pts'] as String, style: GoogleFonts.jost(
                            fontSize: 15, fontWeight: FontWeight.w700,
                            color: (h['earn'] as bool) ? AppTheme.primaryGreen : AppTheme.saleRed)),
                      ]),
                    ),
                  ]);
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
          ]),
        )),
      ])),
    );
  }

  Widget _benefit(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(icon, size: 18, color: AppTheme.primaryGreen),
        const SizedBox(width: 10),
        Text(text, style: GoogleFonts.jost(fontSize: 13, color: AppTheme.textMedium)),
      ]),
    );
  }
}
