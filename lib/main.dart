import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/collection_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/profile_screens/edit_profile_screen.dart';
import 'screens/profile_screens/my_orders_screen.dart';
import 'screens/profile_screens/wishlist_screen.dart';
import 'screens/profile_screens/loyalty_screen.dart';
import 'screens/profile_screens/addresses_screen.dart';
import 'screens/profile_screens/notifications_screen.dart';
import 'screens/profile_screens/payment_methods_screen.dart';
import 'screens/profile_screens/help_support_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const AtelierApp());
}

class AtelierApp extends StatelessWidget {
  const AtelierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atelier',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      // Auth gate: auto-login if user session exists
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Color(0xFFF8F7F2),
              body: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF1B4332),
                  strokeWidth: 2,
                ),
              ),
            );
          }
          if (snap.hasData && snap.data != null) {
            return const HomeScreen(); // already logged in
          }
          return const LoginScreen(); // not logged in
        },
      ),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/product': (context) => const ProductDetailScreen(),
        '/collection': (context) => const CollectionScreen(),
        '/cart': (context) => const CartScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/profile/edit': (context) => const EditProfileScreen(),
        '/profile/orders': (context) => const MyOrdersScreen(),
        '/profile/wishlist': (context) => const WishlistScreen(),
        '/profile/loyalty': (context) => const LoyaltyScreen(),
        '/profile/addresses': (context) => const AddressesScreen(),
        '/profile/notifications': (context) => const NotificationsScreen(),
        '/profile/payments': (context) => const PaymentMethodsScreen(),
        '/profile/help': (context) => const HelpSupportScreen(),
      },
    );
  }
}
