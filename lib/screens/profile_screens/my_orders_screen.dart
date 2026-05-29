import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bar_widget.dart';
import '../../widgets/network_image_widget.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Create once — not inside builder to avoid stream recreation
    final orderService = OrderService();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            const AtelierAppBar(showBack: true),
            Expanded(
              child: StreamBuilder<List<OrderModel>>(
                stream: orderService.getOrders(),
                builder: (context, snap) {

                  // ── Loading ────────────────────────────────────────────────
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: AppTheme.primaryGreen, strokeWidth: 2),
                    );
                  }

                  // ── Error ──────────────────────────────────────────────────
                  if (snap.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.wifi_off_outlined,
                                size: 52,
                                color: AppTheme.textLight.withValues(alpha: 0.4)),
                            const SizedBox(height: 16),
                            Text('Could not load orders',
                                style: GoogleFonts.cormorantGaramond(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.textMedium)),
                            const SizedBox(height: 8),
                            Text(
                              'Check your internet connection\nand try again.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.jost(
                                  fontSize: 13, color: AppTheme.textLight),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('GO BACK',
                                  style: GoogleFonts.jost(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.5)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final orders = snap.data ?? [];

                  // ── Empty state ────────────────────────────────────────────
                  if (orders.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long_outlined,
                                size: 64,
                                color: AppTheme.textLight.withValues(alpha: 0.4)),
                            const SizedBox(height: 20),
                            Text('No orders yet',
                                style: GoogleFonts.cormorantGaramond(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.textMedium)),
                            const SizedBox(height: 8),
                            Text('Your order history will appear here.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.jost(
                                    fontSize: 13, color: AppTheme.textLight)),
                            const SizedBox(height: 28),
                            ElevatedButton(
                              onPressed: () =>
                                  Navigator.pushReplacementNamed(context, '/home'),
                              child: Text('SHOP NOW',
                                  style: GoogleFonts.jost(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.5)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // ── Orders list ────────────────────────────────────────────
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: orders.length + 1, // +1 for header
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        // Header
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('My Orders',
                                  style: GoogleFonts.cormorantGaramond(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryGreen)),
                              Text(
                                '${orders.length} order${orders.length != 1 ? 's' : ''} placed',
                                style: GoogleFonts.jost(
                                    fontSize: 13,
                                    color: AppTheme.textMedium),
                              ),
                            ],
                          ),
                        );
                      }
                      return _buildOrderCard(context, orders[index - 1]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Order card ───────────────────────────────────────────────────────────────

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    final Color statusColor;
    switch (order.status) {
      case 'DELIVERED':
        statusColor = const Color(0xFF2D6A4F);
        break;
      case 'IN TRANSIT':
        statusColor = const Color(0xFFB45309);
        break;
      default:
        statusColor = const Color(0xFF1B4332); // PROCESSING
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Row(
              children: [
                Text(order.shortId,
                    style: GoogleFonts.jost(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(order.status,
                      style: GoogleFonts.jost(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: statusColor)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          const Divider(height: 1, color: AppTheme.borderLight),

          // ── Product thumbnail + info ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail — FIX: safe empty-string fallback
                AtelierImage(
                  url: order.firstItemImage ?? '',
                  width: 72,
                  height: 80,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.firstItemName ?? 'Order items',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cormorantGaramond(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.items.length} item${order.items.length > 1 ? 's' : ''}',
                        style: GoogleFonts.jost(
                            fontSize: 11, color: AppTheme.textLight),
                      ),
                      if (order.formattedDate.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(order.formattedDate,
                            style: GoogleFonts.jost(
                                fontSize: 11, color: AppTheme.textLight)),
                      ],
                      const SizedBox(height: 6),
                      Text(order.formattedTotal,
                          style: GoogleFonts.jost(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textDark)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppTheme.borderLight),

          // ── Footer ──────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              children: [
                // Delivery city
                if ((order.deliveryDetails['city'] ?? '').toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: AppTheme.textLight),
                        const SizedBox(width: 4),
                        Text(
                          order.deliveryDetails['city'] as String,
                          style: GoogleFonts.jost(
                              fontSize: 11, color: AppTheme.textLight),
                        ),
                        const SizedBox(width: 8),
                        Text('·',
                            style: GoogleFonts.jost(
                                fontSize: 11, color: AppTheme.textLight)),
                        const SizedBox(width: 8),
                        Text(
                          order.paymentMethod,
                          style: GoogleFonts.jost(
                              fontSize: 11, color: AppTheme.textLight),
                        ),
                      ],
                    ),
                  ),
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          side:
                              const BorderSide(color: AppTheme.borderLight),
                        ),
                        child: Text('TRACK ORDER',
                            style: GoogleFonts.jost(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                                color: AppTheme.textDark)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 40)),
                        child: Text('REORDER',
                            style: GoogleFonts.jost(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
