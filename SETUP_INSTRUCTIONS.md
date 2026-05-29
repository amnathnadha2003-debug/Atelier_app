# Atelier – Phase 2 Firebase Setup Instructions

## Prerequisites
- Flutter SDK installed
- Firebase project created at https://console.firebase.google.com
- FlutterFire CLI: `dart pub global activate flutterfire_cli`

---

## Step 1 – Copy Phase 2 files into your project

Replace/add these files from the `phase2_files` folder into your project:

```
lib/main.dart                                     ← REPLACE
lib/screens/login_screen.dart                     ← REPLACE
lib/screens/home_screen.dart                      ← REPLACE
lib/screens/product_detail_screen.dart            ← REPLACE
lib/screens/cart_screen.dart                      ← REPLACE
lib/screens/checkout_screen.dart                  ← REPLACE
lib/screens/collection_screen.dart                ← REPLACE
lib/screens/profile_screen.dart                   ← REPLACE
lib/screens/profile_screens/my_orders_screen.dart ← REPLACE
lib/screens/profile_screens/edit_profile_screen.dart ← REPLACE

lib/models/product_model.dart                     ← NEW (add)
lib/models/cart_item_model.dart                   ← NEW (add)
lib/models/order_model.dart                       ← NEW (add)

lib/services/auth_service.dart                    ← NEW (add)
lib/services/product_service.dart                 ← NEW (add)
lib/services/cart_service.dart                    ← NEW (add)
lib/services/order_service.dart                   ← NEW (add)
lib/services/user_service.dart                    ← NEW (add)
```

---

## Step 2 – Enable Firebase services

In your Firebase Console (https://console.firebase.google.com):

### Authentication
1. Go to Build → Authentication → Sign-in method
2. Enable **Email/Password**
3. Click Save

### Firestore Database
1. Go to Build → Firestore Database
2. Click **Create database**
3. Choose **Production mode** (we'll set rules below)
4. Select a region (e.g., `asia-south1` for Sri Lanka)
5. Click Done

### Security Rules
1. In Firestore → Rules tab
2. Copy and paste the contents of `firestore.rules`
3. Click **Publish**

---

## Step 3 – Connect Firebase to your Flutter app

If `firebase_options.dart` already exists from Phase 1, skip this step.

Otherwise run:
```bash
flutterfire configure
```
Select your Firebase project, enable Android (and iOS if needed).
This generates `lib/firebase_options.dart` automatically.

---

## Step 4 – Verify pubspec.yaml dependencies

Make sure your `pubspec.yaml` has:
```yaml
dependencies:
  flutter:
    sdk: flutter
  google_fonts: ^6.1.0
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.4
  firebase_storage: ^12.3.3
```

Then run:
```bash
flutter pub get
```

---

## Step 5 – Seed products into Firestore

Products are **auto-seeded** the first time the HomeScreen loads.
The `ProductService.seedProducts()` method checks if any products exist
and inserts the full catalogue only once.

You can also manually add products via Firebase Console:
- Collection: `products`
- Fields: `name`, `gender`, `category`, `price` (int), `badge`,
  `description`, `image` (URL), `sizes` (array), `colors` (array), `inStock` (bool)

---

## Step 6 – Run the app

```bash
flutter run
```

---

## Firestore Database Structure

```
users/
  {uid}/
    name: "Aruna Perera"
    email: "aruna@example.com"
    phone: "077 123 4567"
    dob: "15 March 1995"
    createdAt: Timestamp
    cart/
      {productId_size_color}/
        productId, name, category, image, price, size, color, quantity

products/
  {productId}/
    gender, category, name, price, badge, description,
    image, sizes[], colors[], inStock, createdAt

orders/
  {orderId}/
    userId, items[], deliveryDetails{}, paymentMethod,
    subtotal, shippingCost, total, status, createdAt
```

---

## Phase 2 Features Implemented

| Feature | Status |
|---------|--------|
| User Registration (Firebase Auth) | ✅ |
| User Login / Logout | ✅ |
| Auth state persistence (auto-login) | ✅ |
| Password reset email | ✅ |
| Products from Firestore | ✅ |
| Category browsing (Women/Men/Kids) | ✅ |
| Add to cart (Firestore sub-collection) | ✅ |
| Cart quantity update & remove | ✅ |
| Cart persistence across sessions | ✅ |
| Checkout with delivery details | ✅ |
| Place order → saved to Firestore | ✅ |
| Order history from Firestore | ✅ |
| View & update user profile | ✅ |
| Firestore security rules | ✅ |
| Product auto-seed on first launch | ✅ |
