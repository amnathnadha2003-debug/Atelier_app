import 'package:cloud_firestore/cloud_firestore.dart';

class CartItemModel {
  final String id;         // Firestore doc ID (== productId)
  final String productId;
  final String name;
  final String category;
  final String imageUrl;   // stored as 'imageUrl' in Firestore
  final int price;
  final int quantity;
  final String size;
  final String color;

  const CartItemModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.size,
    required this.color,
  });

  // ── Convenience getters ────────────────────────────────────────────
  /// The image URL — aliased as 'image' for backward compat with cart_screen
  String get image => imageUrl;

  /// e.g. "LKR 17,000" for qty 2 × LKR 8,500
  String get formattedTotal {
    final amt = price * quantity;
    final s = amt.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]},',
    );
    return 'LKR $s';
  }

  // ── Firestore deserialization ──────────────────────────────────────
  factory CartItemModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CartItemModel(
      id:         doc.id,
      productId:  d['productId']  as String? ?? doc.id,
      name:       d['name']       as String? ?? '',
      category:   d['category']   as String? ?? '',
      imageUrl:   d['imageUrl']   as String? ?? '',
      price:     (d['price']      as num?)?.toInt() ?? 0,
      quantity:  (d['quantity']   as num?)?.toInt() ?? 1,
      size:       d['size']       as String? ?? '',
      color:      d['color']      as String? ?? '',
    );
  }

  // ── Firestore serialization ────────────────────────────────────────
  Map<String, dynamic> toMap() => {
    'productId': productId,
    'name':      name,
    'category':  category,
    'imageUrl':  imageUrl,
    'price':     price,
    'quantity':  quantity,
    'size':      size,
    'color':     color,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}