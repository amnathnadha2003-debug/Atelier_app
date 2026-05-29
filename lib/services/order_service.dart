import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';

class OrderService {
  final _db   = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  // ── Real-time stream of the current user's orders ──────────────────
  // FIX 1: Removed .orderBy('createdAt') — it requires a Firestore composite
  // index that doesn't exist yet and causes "failed-precondition" errors.
  // We sort client-side instead, which works without any index setup.
  Stream<List<OrderModel>> getOrders() {
    final uid = _uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('orders')
        .where('userId', isEqualTo: uid)
        // No .orderBy() here — avoids missing composite-index error
        .snapshots()
        .map((snap) {
          final orders = snap.docs
              .map(OrderModel.fromFirestore)
              .toList();
          // FIX 1b: Sort client-side — newest first
          orders.sort((a, b) {
            final aDate = a.createdAt ?? DateTime(2000);
            final bDate = b.createdAt ?? DateTime(2000);
            return bDate.compareTo(aDate);
          });
          return orders;
        });
  }

  // ── Place a new order (accepts CartItemModel list directly) ─────────
  // FIX 2: Accept List<CartItemModel> so checkout_screen doesn't need
  // to convert manually. Converts to Firestore map internally.
  // FIX 3: Stores 'image' field (not 'imageUrl') so OrderModel.fromFirestore
  // can read it back correctly, matching CartItemModel's Firestore key.
  Future<String> placeOrder({
    required List<CartItemModel> items,
    required Map<String, dynamic> deliveryDetails,
    int subtotal = 0,
    int shippingCost = 0,
    String paymentMethod = 'Cash on Delivery',
  }) async {
    final uid = _uid;
    if (uid == null) throw Exception('User not signed in');

    final int total = subtotal + shippingCost;

    // FIX 3: Save items with key 'image' (not 'imageUrl') — consistent
    // with how CartItemModel saves to Firestore in CartService
    final itemMaps = items.map((i) => {
      'productId': i.productId,
      'name':      i.name,
      'category':  i.category,
      'image':     i.imageUrl,   // use 'image' key consistently
      'price':     i.price,
      'quantity':  i.quantity,
      'size':      i.size,
      'color':     i.color,
    }).toList();

    final docRef = await _db.collection('orders').add({
      'userId':          uid,
      'items':           itemMaps,
      'total':           total,
      'subtotal':        subtotal,
      'shippingCost':    shippingCost,
      'paymentMethod':   paymentMethod,
      'status':          'PROCESSING',
      'deliveryDetails': deliveryDetails,
      'createdAt':       FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }
}
