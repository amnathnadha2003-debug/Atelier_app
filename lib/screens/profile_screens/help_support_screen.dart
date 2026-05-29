import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bar_widget.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});
  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final List<Map<String, dynamic>> _faqs = [
    {'q':'How do I track my order?','a':'Go to My Orders in your profile and tap "Track Order" next to your shipment. You will see real-time updates.','open':false},
    {'q':'What is your return policy?','a':'We accept returns within 30 days of delivery. Items must be unworn and in original packaging. Contact our concierge to initiate a return.','open':false},
    {'q':'How do I redeem loyalty points?','a':'At checkout, you can choose to apply your loyalty points as a discount. 100 points = LKR 100 off your order.','open':false},
    {'q':'Can I change my order after placing it?','a':'Orders can be amended within 1 hour of placement. After that, please contact us directly at concierge@atelier.com.','open':false},
    {'q':'How do I find my size?','a':'Each product page has a Size Guide link. Our sizes follow EU sizing standards. When in doubt, size up for outerwear.','open':false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(child: Column(children: [
        const AtelierAppBar(showBack: true),
        Expanded(child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Help & Support', style: GoogleFonts.cormorantGaramond(
                    fontSize: 28, fontWeight: FontWeight.w600, color: AppTheme.primaryGreen)),
                Text("We're here to help", style: GoogleFonts.jost(
                    fontSize: 13, color: AppTheme.textMedium)),
              ]),
            ),

            // Contact options
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                _contactCard(Icons.chat_bubble_outline, 'Live Chat', 'Available now',
                    AppTheme.primaryGreen, () {}),
                const SizedBox(width: 12),
                _contactCard(Icons.email_outlined, 'Email Us',
                    'concierge@atelier.com', const Color(0xFF1A237E), () {}),
              ]),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text('Frequently Asked Questions', style: GoogleFonts.cormorantGaramond(
                  fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
            ),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: AppTheme.backgroundWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderLight)),
              child: Column(
                children: _faqs.asMap().entries.map((e) {
                  final i = e.key; final faq = e.value;
                  return Column(children: [
                    if (i > 0) const Divider(height: 1, color: AppTheme.borderLight),
                    GestureDetector(
                      onTap: () => setState(() => _faqs[i]['open'] = !(faq['open'] as bool)),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Text(faq['q'] as String, style: GoogleFonts.jost(
                                fontSize: 13, fontWeight: FontWeight.w600,
                                color: AppTheme.textDark))),
                            Icon(faq['open'] as bool
                                ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                color: AppTheme.textMedium, size: 20),
                          ]),
                          if (faq['open'] as bool) ...[
                            const SizedBox(height: 8),
                            Text(faq['a'] as String, style: GoogleFonts.jost(
                                fontSize: 13, color: AppTheme.textMedium, height: 1.6)),
                          ],
                        ]),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),
            // WhatsApp / Phone
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: AppTheme.primaryGreen,
                    borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('CALL OUR CONCIERGE', style: GoogleFonts.jost(
                        fontSize: 10, fontWeight: FontWeight.w700,
                        letterSpacing: 1.5, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text('+94 11 234 5678', style: GoogleFonts.cormorantGaramond(
                        fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                    Text('Mon–Sat, 9am–6pm', style: GoogleFonts.jost(
                        fontSize: 11, color: Colors.white.withOpacity(0.7))),
                  ])),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.phone_outlined, color: Colors.white, size: 22),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 30),
          ]),
        )),
      ])),
    );
  }

  Widget _contactCard(IconData icon, String title, String sub, Color color, VoidCallback onTap) {
    return Expanded(child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppTheme.backgroundWhite, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderLight)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
                color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 10),
          Text(title, style: GoogleFonts.jost(
              fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
          const SizedBox(height: 2),
          Text(sub, style: GoogleFonts.jost(fontSize: 11, color: AppTheme.textLight)),
        ]),
      ),
    ));
  }
}
