import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/app_bar_widget.dart';
import '../services/user_service.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userService = UserService();
    final authService = AuthService();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            const AtelierAppBar(showBack: true),
            Expanded(
              child: StreamBuilder<Map<String, dynamic>?>(
                stream: userService.getUserProfile(),
                builder: (context, snap) {
                  final profile = snap.data ?? {};
                  final name = profile['name'] as String? ??
                      userService.currentUserName;
                  final email = profile['email'] as String? ??
                      userService.currentUserEmail;

                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildProfileHeader(context, name, email),
                        const SizedBox(height: 20),
                        _buildMenuSection(context),
                        const SizedBox(height: 14),
                        _buildLogout(context, authService),
                        const SizedBox(height: 30),
                      ],
                    ),
                  );
                },
              ),
            ),
            AtelierBottomNavBar(
              currentIndex: 3,
              onTap: (i) {
                if (i == 0)
                  Navigator.pushReplacementNamed(context, '/home');
                if (i == 1) Navigator.pushNamed(context, '/collection');
                if (i == 2) Navigator.pushNamed(context, '/cart');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
      BuildContext context, String name, String email) {
    // Get initials from name
    final parts = name.trim().split(' ');
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : name.isNotEmpty
            ? name[0].toUpperCase()
            : 'A';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/profile/edit'),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: GoogleFonts.cormorantGaramond(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -6,
                  right: -6,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppTheme.borderLight, width: 1.5),
                    ),
                    child: const Icon(Icons.edit_outlined,
                        size: 14, color: AppTheme.textDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: GoogleFonts.cormorantGaramond(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: GoogleFonts.jost(
                fontSize: 12, color: AppTheme.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    final menuItems = [
      {
        'icon': Icons.receipt_long_outlined,
        'label': 'My Orders',
        'route': '/profile/orders'
      },
      {
        'icon': Icons.person_outline,
        'label': 'Edit Profile',
        'route': '/profile/edit'
      },
      {
        'icon': Icons.location_on_outlined,
        'label': 'Saved Addresses',
        'route': '/profile/addresses'
      },
      {
        'icon': Icons.payment_outlined,
        'label': 'Payment Methods',
        'route': '/profile/payments'
      },
      {
        'icon': Icons.notifications_outlined,
        'label': 'Notifications',
        'route': '/profile/notifications'
      },
      {
        'icon': Icons.favorite_border,
        'label': 'Wishlist',
        'route': '/profile/wishlist'
      },
      {
        'icon': Icons.help_outline,
        'label': 'Help & Support',
        'route': '/profile/help'
      },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: menuItems.asMap().entries.map((e) {
          final i = e.key;
          final item = e.value;
          return Column(
            children: [
              ListTile(
                onTap: () =>
                    Navigator.pushNamed(context, item['route'] as String),
                leading: Icon(item['icon'] as IconData,
                    size: 20, color: AppTheme.primaryGreen),
                title: Text(
                  item['label'] as String,
                  style: GoogleFonts.jost(
                      fontSize: 14, color: AppTheme.textDark),
                ),
                trailing: const Icon(Icons.chevron_right,
                    size: 18, color: AppTheme.textLight),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
              ),
              if (i < menuItems.length - 1)
                const Divider(
                    height: 1, indent: 18, endIndent: 18,
                    color: AppTheme.borderLight),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLogout(BuildContext context, AuthService authService) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: AppTheme.backgroundWhite,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              title: Text('Sign Out',
                  style: GoogleFonts.cormorantGaramond(
                      fontSize: 20, fontWeight: FontWeight.w600)),
              content: Text('Are you sure you want to sign out?',
                  style: GoogleFonts.jost(
                      fontSize: 13, color: AppTheme.textMedium)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text('CANCEL',
                        style: GoogleFonts.jost(
                            color: AppTheme.textLight,
                            fontWeight: FontWeight.w600))),
                TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text('SIGN OUT',
                        style: GoogleFonts.jost(
                            color: Colors.red,
                            fontWeight: FontWeight.w700))),
              ],
            ),
          );
          if (confirm == true) {
            await authService.signOut();
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login', (route) => false);
            }
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppTheme.backgroundWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade100),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout, size: 18, color: Colors.red),
              const SizedBox(width: 10),
              Text('SIGN OUT',
                  style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: Colors.red)),
            ],
          ),
        ),
      ),
    );
  }
}
