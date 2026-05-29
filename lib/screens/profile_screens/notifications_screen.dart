import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bar_widget.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _orders = true, _promos = true, _newArrivals = false, _restocks = true, _email = true;

  final List<Map<String, dynamic>> _notifs = [
    {'icon': Icons.local_shipping_outlined, 'color': Color(0xFF2D6A4F),
      'title': 'Your order is on its way!', 'body': 'Order #ATL-20356 has been shipped.',
      'time': '2 hours ago', 'read': false},
    {'icon': Icons.discount_outlined, 'color': Color(0xFFB45309),
      'title': 'Members-only sale: 30% off', 'body': 'Exclusive offer for Gold Members this weekend.',
      'time': '1 day ago', 'read': false},
    {'icon': Icons.star_border, 'color': AppTheme.primaryGreen,
      'title': 'New collection arrived', 'body': "The Men's Heritage Edit is now live.",
      'time': '3 days ago', 'read': true},
    {'icon': Icons.check_circle_outline, 'color': Color(0xFF2D6A4F),
      'title': 'Order delivered', 'body': 'Order #ATL-20481 has been delivered.',
      'time': '5 days ago', 'read': true},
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
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Text('Notifications', style: GoogleFonts.cormorantGaramond(
                  fontSize: 28, fontWeight: FontWeight.w600, color: AppTheme.primaryGreen)),
            ),

            // Notification Feed
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: _notifs.asMap().entries.map((e) {
                final i = e.key; final n = e.value;
                final isRead = n['read'] as bool;
                return GestureDetector(
                  onTap: () => setState(() => _notifs[i]['read'] = true),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: isRead ? AppTheme.backgroundWhite
                            : AppTheme.primaryGreen.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: isRead ? AppTheme.borderLight
                                : AppTheme.primaryGreen.withOpacity(0.25))),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                            color: (n['color'] as Color).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10)),
                        child: Icon(n['icon'] as IconData, size: 20, color: n['color'] as Color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(n['title'] as String, style: GoogleFonts.jost(
                              fontSize: 13, fontWeight: isRead ? FontWeight.w400 : FontWeight.w700,
                              color: AppTheme.textDark))),
                          if (!isRead)
                            Container(width: 8, height: 8,
                                decoration: const BoxDecoration(
                                    color: AppTheme.primaryGreen, shape: BoxShape.circle)),
                        ]),
                        const SizedBox(height: 3),
                        Text(n['body'] as String, style: GoogleFonts.jost(
                            fontSize: 12, color: AppTheme.textMedium)),
                        const SizedBox(height: 4),
                        Text(n['time'] as String, style: GoogleFonts.jost(
                            fontSize: 10, color: AppTheme.textLight)),
                      ])),
                    ]),
                  ),
                );
              }).toList()),
            ),

            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Notification Preferences', style: GoogleFonts.cormorantGaramond(
                  fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
            ),
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: AppTheme.backgroundWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderLight)),
              child: Column(children: [
                _toggle('Order Updates', 'Shipping & delivery notifications', _orders,
                    (v) => setState(() => _orders = v)),
                const Divider(height: 1, color: AppTheme.borderLight),
                _toggle('Promotions & Offers', 'Sales, discounts & exclusive offers', _promos,
                    (v) => setState(() => _promos = v)),
                const Divider(height: 1, color: AppTheme.borderLight),
                _toggle('New Arrivals', 'First to know about new collections', _newArrivals,
                    (v) => setState(() => _newArrivals = v)),
                const Divider(height: 1, color: AppTheme.borderLight),
                _toggle('Restocks', 'When saved items are back in stock', _restocks,
                    (v) => setState(() => _restocks = v)),
                const Divider(height: 1, color: AppTheme.borderLight),
                _toggle('Email Newsletters', 'The Atelier Journal & style edits', _email,
                    (v) => setState(() => _email = v)),
              ]),
            ),
            const SizedBox(height: 30),
          ]),
        )),
      ])),
    );
  }

  Widget _toggle(String title, String sub, bool val, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: GoogleFonts.jost(fontSize: 14, color: AppTheme.textDark)),
          Text(sub, style: GoogleFonts.jost(fontSize: 11, color: AppTheme.textLight)),
        ])),
        Switch(
          value: val, onChanged: onChanged,
          activeColor: AppTheme.primaryGreen,
        ),
      ]),
    );
  }
}
