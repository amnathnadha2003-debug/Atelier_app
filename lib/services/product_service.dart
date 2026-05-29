import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Real-time stream of all products, optionally filtered by gender ──
  Stream<List<ProductModel>> getProducts({String? gender}) {
    Query query = _db.collection('products');
    if (gender != null && gender.isNotEmpty) {
      query = query.where('gender', isEqualTo: gender.toUpperCase());
    }
    return query.snapshots().map(
        (snap) => snap.docs.map((d) => ProductModel.fromDoc(d)).toList());
  }

  // ── Fetch single product by ID ───────────────────────────────────────
  Future<ProductModel?> getProduct(String id) async {
    final doc = await _db.collection('products').doc(id).get();
    if (!doc.exists) return null;
    return ProductModel.fromDoc(doc);
  }

  // ── Fetch products by category ───────────────────────────────────────
  Stream<List<ProductModel>> getProductsByCategory(String category) {
    return _db
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ProductModel.fromDoc(d)).toList());
  }

  // ── Static helper used by ProductDetailScreen for related products ───
  static Future<List<ProductModel>> getByGender(String gender) async {
    final snap = await FirebaseFirestore.instance
        .collection('products')
        .where('gender', isEqualTo: gender)
        .get();
    return snap.docs.map((d) => ProductModel.fromDoc(d)).toList();
  }

  // ── Seed sample products once (called from HomeScreen.initState) ─────
  Future<void> seedProducts() async {
    final existing =
        await _db.collection('products').limit(1).get();
    if (existing.docs.isNotEmpty) return; // already seeded

    final products = [
      {
        'gender': 'WOMEN',
        'category': 'MODERN MINIMALIST',
        'name': 'Oslo Linen Wrap Dress',
        'price': 8500,
        'badge': 'NEW',
        'description':
            'Crafted from premium European linen, this wrap dress combines effortless elegance with everyday comfort.',
        'image':
            'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=600&q=80',
        'sizes': ['XS', 'S', 'M', 'L', 'XL'],
        'colors': ['Ivory', 'Dusty Rose', 'Sage'],
        'inStock': true,
      },
      {
        'gender': 'WOMEN',
        'category': 'SIGNATURE LINE',
        'name': 'Architectural Silk Midi',
        'price': 18500,
        'badge': 'BEST SELLER',
        'description':
            'A sculptural midi dress in pure silk charmeuse. The structured bodice and flowing skirt create an architectural silhouette.',
        'image':
            'https://images.unsplash.com/photo-1496747611176-843222e1e57c?w=600&q=80',
        'sizes': ['XS', 'S', 'M', 'L'],
        'colors': ['Midnight', 'Ivory', 'Champagne'],
        'inStock': true,
      },
      {
        'gender': 'WOMEN',
        'category': 'KNITWEAR',
        'name': 'Pure Cashmere Sweater',
        'price': 12500,
        'badge': '',
        'description':
            'Luxuriously soft Grade-A Mongolian cashmere in a relaxed fit.',
        'image':
            'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=600&q=80',
        'sizes': ['XS', 'S', 'M', 'L', 'XL'],
        'colors': ['Camel', 'Ivory', 'Charcoal', 'Blush'],
        'inStock': true,
      },
      {
        'gender': 'MEN',
        'category': 'HERITAGE TAILORING',
        'name': 'Navy Tailored Overcoat',
        'price': 24900,
        'badge': 'BEST SELLER',
        'description':
            'A heritage-inspired overcoat in premium wool-cashmere blend.',
        'image':
            'https://images.unsplash.com/photo-1617137968427-85924c800a22?w=600&q=80',
        'sizes': ['S', 'M', 'L', 'XL', 'XXL'],
        'colors': ['Navy', 'Charcoal', 'Camel'],
        'inStock': true,
      },
      {
        'gender': 'MEN',
        'category': 'FORMAL WEAR',
        'name': 'Slim-Fit Wool Suit',
        'price': 38000,
        'badge': 'NEW',
        'description':
            'Impeccably tailored in Super 120s Italian wool.',
        'image':
            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=600&q=80',
        'sizes': ['S', 'M', 'L', 'XL'],
        'colors': ['Charcoal', 'Navy', 'Black'],
        'inStock': true,
      },
      {
        'gender': 'KIDS',
        'category': 'ESSENTIALS',
        'name': 'Mini Linen Bloomer Set',
        'price': 3200,
        'badge': 'NEW',
        'description':
            'Adorable and breathable linen bloomer set in soft pastel shades.',
        'image':
            'https://images.unsplash.com/photo-1503944168849-8bf86875bbd8?w=600&q=80',
        'sizes': ['0-6M', '6-12M', '1Y', '2Y', '3Y'],
        'colors': ['Blush', 'Lavender', 'Sage'],
        'inStock': true,
      },
    ];

    final batch = _db.batch();
    for (final p in products) {
      final ref = _db.collection('products').doc();
      batch.set(ref, {...p, 'createdAt': FieldValue.serverTimestamp()});
    }
    await batch.commit();
  }
}
