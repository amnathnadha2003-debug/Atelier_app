import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bar_widget.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});
  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  int _selectedCard = 0;
  final List<Map<String, dynamic>> _cards = [
    {'type':'VISA','last4':'4582','expiry':'09/27','holder':'ARUNA STERLING','color':const Color(0xFF1A237E)},
    {'type':'MASTERCARD','last4':'9341','expiry':'03/26','holder':'ARUNA STERLING','color':const Color(0xFF4A148C)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(child: Column(children: [
        const AtelierAppBar(showBack: true),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Payment Methods', style: GoogleFonts.cormorantGaramond(
                fontSize: 28, fontWeight: FontWeight.w600, color: AppTheme.primaryGreen)),
            Text('Manage your saved payment methods', style: GoogleFonts.jost(
                fontSize: 13, color: AppTheme.textMedium)),
            const SizedBox(height: 24),

            ...List.generate(_cards.length, (i) {
              final c = _cards[i];
              final isSel = _selected(i);
              return GestureDetector(
                onTap: () => setState(() => _selectedCard = i),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  height: 180,
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                          colors: [(c['color'] as Color), (c['color'] as Color).withOpacity(0.7)]),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: isSel ? Colors.white : Colors.transparent, width: 2),
                      boxShadow: [BoxShadow(color: (c['color'] as Color).withOpacity(0.4),
                          blurRadius: 16, offset: const Offset(0, 6))]),
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text(c['type'] as String, style: GoogleFonts.jost(
                            fontSize: 16, fontWeight: FontWeight.w800,
                            letterSpacing: 2, color: Colors.white)),
                        if (isSel) Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20)),
                          child: Text('DEFAULT', style: GoogleFonts.jost(
                              fontSize: 9, fontWeight: FontWeight.w700,
                              color: Colors.white, letterSpacing: 1)),
                        ),
                      ]),
                      Text('•••• •••• •••• ${c['last4']}',
                          style: GoogleFonts.jost(fontSize: 20, letterSpacing: 4,
                              fontWeight: FontWeight.w300, color: Colors.white)),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('CARD HOLDER', style: GoogleFonts.jost(
                              fontSize: 9, color: Colors.white.withOpacity(0.6))),
                          Text(c['holder'] as String, style: GoogleFonts.jost(
                              fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
                        ]),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('EXPIRES', style: GoogleFonts.jost(
                              fontSize: 9, color: Colors.white.withOpacity(0.6))),
                          Text(c['expiry'] as String, style: GoogleFonts.jost(
                              fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
                        ]),
                      ]),
                    ]),
                  ),
                ),
              );
            }),

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity, height: 52,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add, size: 18),
                label: const Text('ADD PAYMENT METHOD'),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.2))),
              child: Row(children: [
                const Icon(Icons.shield_outlined, color: AppTheme.primaryGreen, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text('All payment data is encrypted and stored securely.',
                    style: GoogleFonts.jost(fontSize: 12, color: AppTheme.textMedium))),
              ]),
            ),
          ]),
        )),
      ])),
    );
  }

  bool _selected(int i) => _selectedCard == i;
}
