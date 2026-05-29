import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

/// Firestore path: carts/{userId}/items/{productId}
class CartService {
  final _db   = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  CollectionReference? get _itemsRef {
    final uid = _uid;
    if (uid == null) return null;
    return _db.collection('carts').doc(uid).collection('items');
  }

  // ── Real-time stream of the current user's cart ────────────────────
  Stream<List<CartItemModel>> getCartItems() {
    final ref = _itemsRef;
    if (ref == null) return const Stream.empty();
    return ref.snapshots().map(
        (snap) => snap.docs.map(CartItemModel.fromFirestore).toList());
  }

  // ── Add a product to cart (or increment qty if already there) ──────
  Future<void> addToCart({
    required ProductModel product,
    required String size,
    required String color,
    int quantity = 1,
  }) async {
    final ref = _itemsRef;
    if (ref == null) return;

    final docRef = ref.doc(product.id);
    final existing = await docRef.get();

    if (existing.exists) {
      // Product already in cart — just increase quantity
      final current = (existing.data() as Map<String, dynamic>)['quantity'] as int? ?? 1;
      await docRef.update({
        'quantity':  current + quantity,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      // New cart item
      await docRef.set({
        'productId': product.id,
        'name':      product.name,
        'category':  product.category,
        'imageUrl':  product.imageUrl,
        'price':     product.price,
        'quantity':  quantity,
        'size':      size,
        'color':     color,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ── Remove a single item ───────────────────────────────────────────
  Future<void> removeFromCart(String itemId) async {
    await _itemsRef?.doc(itemId).delete();
  }

  // ── Update quantity — removes item if qty reaches 0 ───────────────
  Future<void> updateQuantity(String itemId, int newQty) async {
    if (newQty <= 0) {
      await removeFromCart(itemId);
    } else {
      await _itemsRef?.doc(itemId).update({
        'quantity':  newQty,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ── Wipe the whole cart (called after order is placed) ─────────────
  Future<void> clearCart() async {
    final ref = _itemsRef;
    if (ref == null) return;
    final snap = await ref.get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}