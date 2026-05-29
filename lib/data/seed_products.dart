import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Run this once to populate Firestore with full product data.
/// Called from main.dart → SeedService.seedIfEmpty()
class SeedService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Checks if products collection is empty, then seeds only once.
  static Future<void> seedIfEmpty() async {
    try {
      final snap = await _db.collection('products').limit(1).get();
      if (snap.docs.isNotEmpty) return; // already seeded — skip
      await _seedProducts();
    } catch (e) {
      // Seed is non-critical — swallow errors silently
      debugPrint('Seed error: $e');
    }
  }

  static Future<void> _seedProducts() async {
    final products = _buildProductList();
    // Firestore batch — max 500 writes per batch
    final batches = <WriteBatch>[];
    WriteBatch batch = _db.batch();
    int count = 0;

    for (final product in products) {
      if (count > 0 && count % 490 == 0) {
        batches.add(batch);
        batch = _db.batch();
      }
      final ref = _db.collection('products').doc();
      batch.set(ref, {
        ...product,
        'createdAt': FieldValue.serverTimestamp(),
      });
      count++;
    }
    batches.add(batch);

    for (final b in batches) {
      await b.commit();
    }

    debugPrint('✅ Seeded ${products.length} products into Firestore.');
  }

  static List<Map<String, dynamic>> _buildProductList() {
    return [
      // ── WOMEN — MODERN MINIMALIST ──────────────────────────────────
      {
        'gender': 'WOMEN',
        'category': 'MODERN MINIMALIST',
        'name': 'Oslo Linen Wrap Dress',
        'price': 8500,
        'badge': 'NEW',
        'description':
            'Crafted from premium European linen, this wrap dress combines effortless elegance with everyday comfort. Features an adjustable tie waist and fluid silhouette that flatters every figure.',
        'image':
            'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=800&q=80',
        'sizes': ['XS', 'S', 'M', 'L', 'XL'],
        'colors': ['Ivory', 'Dusty Rose', 'Sage'],
        'inStock': true,
        'sku': 'ATL-W-001',
      },
      {
        'gender': 'WOMEN',
        'category': 'MODERN MINIMALIST',
        'name': 'Copenhagen Shift Dress',
        'price': 7200,
        'badge': '',
        'description':
            'A clean-lined shift dress in breathable organic cotton. The relaxed silhouette and subtle side slits make this piece effortlessly versatile.',
        'image':
            'https://images.unsplash.com/photo-1496747611176-843222e1e57c?w=800&q=80',
        'sizes': ['XS', 'S', 'M', 'L', 'XL'],
        'colors': ['White', 'Stone', 'Black'],
        'inStock': true,
        'sku': 'ATL-W-002',
      },
      // ── WOMEN — SIGNATURE LINE ─────────────────────────────────────
      {
        'gender': 'WOMEN',
        'category': 'SIGNATURE LINE',
        'name': 'Architectural Silk Midi',
        'price': 18500,
        'badge': 'BEST SELLER',
        'description':
            'A sculptural midi dress in pure silk charmeuse. The structured bodice and flowing skirt create an architectural silhouette.',
        'image':
            'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=800&q=80',
        'sizes': ['XS', 'S', 'M', 'L'],
        'colors': ['Midnight', 'Ivory', 'Champagne'],
        'inStock': true,
        'sku': 'ATL-W-003',
      },
      {
        'gender': 'WOMEN',
        'category': 'SIGNATURE LINE',
        'name': 'Pleated Crepe Maxi',
        'price': 22000,
        'badge': 'NEW',
        'description':
            'A floor-grazing maxi in draped crepe with a knife-pleat skirt and asymmetric neckline.',
        'image':
            'https://images.unsplash.com/photo-1550614000-4895a10e1bfd?w=800&q=80',
        'sizes': ['XS', 'S', 'M', 'L', 'XL'],
        'colors': ['Onyx', 'Blush', 'Sage'],
        'inStock': true,
        'sku': 'ATL-W-004',
      },
      // ── WOMEN — KNITWEAR ───────────────────────────────────────────
      {
        'gender': 'WOMEN',
        'category': 'KNITWEAR',
        'name': 'Pure Cashmere Sweater',
        'price': 12500,
        'badge': '',
        'description':
            'Luxuriously soft Grade-A Mongolian cashmere in a relaxed fit. Features ribbed cuffs and hem.',
        'image':
            'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=800&q=80',
        'sizes': ['XS', 'S', 'M', 'L', 'XL'],
        'colors': ['Camel', 'Ivory', 'Charcoal', 'Blush'],
        'inStock': true,
        'sku': 'ATL-W-005',
      },
      {
        'gender': 'WOMEN',
        'category': 'KNITWEAR',
        'name': 'Ribbed Merino Cardigan',
        'price': 9800,
        'badge': '',
        'description':
            'A long-line ribbed cardigan in fine Merino wool with tortoiseshell buttons.',
        'image':
            'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=800&q=80',
        'sizes': ['XS', 'S', 'M', 'L', 'XL'],
        'colors': ['Oatmeal', 'Navy', 'Terracotta'],
        'inStock': true,
        'sku': 'ATL-W-006',
      },
      // ── WOMEN — OUTERWEAR ──────────────────────────────────────────
      {
        'gender': 'WOMEN',
        'category': 'OUTERWEAR',
        'name': 'Classic Camel Wool Coat',
        'price': 45000,
        'badge': '',
        'description':
            'A timeless investment piece in double-faced Italian wool. Fully lined with elegant notch lapels.',
        'image':
            'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=800&q=80',
        'sizes': ['XS', 'S', 'M', 'L', 'XL'],
        'colors': ['Camel', 'Charcoal', 'Navy'],
        'inStock': true,
        'sku': 'ATL-W-007',
      },
      {
        'gender': 'WOMEN',
        'category': 'OUTERWEAR',
        'name': 'Tailored Blazer',
        'price': 28000,
        'badge': 'BEST SELLER',
        'description':
            'A sharp, structured blazer in a wool-blend fabric with a fitted silhouette.',
        'image':
            'https://images.unsplash.com/photo-1548624313-0396a2f7eb08?w=800&q=80',
        'sizes': ['XS', 'S', 'M', 'L', 'XL'],
        'colors': ['Black', 'Ivory', 'Camel'],
        'inStock': true,
        'sku': 'ATL-W-008',
      },
      // ── WOMEN — ESSENTIALS ─────────────────────────────────────────
      {
        'gender': 'WOMEN',
        'category': 'ESSENTIALS',
        'name': 'Fluid Wide-Leg Trouser',
        'price': 14200,
        'badge': '',
        'description':
            'Cut from flowing crepe fabric, these wide-leg trousers offer a polished silhouette.',
        'image':
            'https://images.unsplash.com/photo-1509631179647-0177331693ae?w=800&q=80',
        'sizes': ['XS', 'S', 'M', 'L', 'XL'],
        'colors': ['Sand', 'Black', 'Sage'],
        'inStock': true,
        'sku': 'ATL-W-009',
      },
      {
        'gender': 'WOMEN',
        'category': 'ESSENTIALS',
        'name': 'Silk Blend Camisole',
        'price': 5400,
        'badge': '',
        'description':
            'A versatile silk-blend camisole with adjustable spaghetti straps and a delicate lace trim.',
        'image':
            'https://images.unsplash.com/photo-1485968579580-b6d095142e6e?w=800&q=80',
        'sizes': ['XS', 'S', 'M', 'L'],
        'colors': ['Ivory', 'Blush', 'Black'],
        'inStock': true,
        'sku': 'ATL-W-010',
      },
      // ── MEN — HERITAGE TAILORING ───────────────────────────────────
      {
        'gender': 'MEN',
        'category': 'HERITAGE TAILORING',
        'name': 'Navy Tailored Overcoat',
        'price': 24900,
        'badge': 'BEST SELLER',
        'description':
            'A heritage-inspired overcoat in premium wool-cashmere blend.',
        'image':
            'https://images.unsplash.com/photo-1617137968427-85924c800a22?w=800&q=80',
        'sizes': ['S', 'M', 'L', 'XL', 'XXL'],
        'colors': ['Navy', 'Charcoal', 'Camel'],
        'inStock': true,
        'sku': 'ATL-M-001',
      },
      {
        'gender': 'MEN',
        'category': 'HERITAGE TAILORING',
        'name': 'Houndstooth Blazer',
        'price': 19500,
        'badge': 'NEW',
        'description':
            'A classic houndstooth blazer in Italian wool with a notch lapel and two-button front.',
        'image':
            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=800&q=80',
        'sizes': ['S', 'M', 'L', 'XL'],
        'colors': ['Black & White', 'Brown & Camel'],
        'inStock': true,
        'sku': 'ATL-M-002',
      },
      // ── MEN — FORMAL WEAR ──────────────────────────────────────────
      {
        'gender': 'MEN',
        'category': 'FORMAL WEAR',
        'name': 'Slim-Fit Wool Suit',
        'price': 38000,
        'badge': 'NEW',
        'description':
            'Impeccably tailored in Super 120s Italian wool with a slim silhouette.',
        'image':
            'https://images.unsplash.com/photo-1594938298603-c8148c4b4469?w=800&q=80',
        'sizes': ['S', 'M', 'L', 'XL'],
        'colors': ['Charcoal', 'Navy', 'Black'],
        'inStock': true,
        'sku': 'ATL-M-003',
      },
      {
        'gender': 'MEN',
        'category': 'FORMAL WEAR',
        'name': 'Tuxedo Dinner Jacket',
        'price': 52000,
        'badge': '',
        'description':
            'A peak-lapel tuxedo jacket in midnight-blue Italian wool with satin lapel facing.',
        'image':
            'https://images.unsplash.com/photo-1600091166971-7f9faad6c498?w=800&q=80',
        'sizes': ['S', 'M', 'L', 'XL', 'XXL'],
        'colors': ['Midnight Blue', 'Black'],
        'inStock': true,
        'sku': 'ATL-M-004',
      },
      // ── MEN — ESSENTIALS ───────────────────────────────────────────
      {
        'gender': 'MEN',
        'category': 'ESSENTIALS',
        'name': 'Poplin Tailored Shirt',
        'price': 6400,
        'badge': '',
        'description':
            'Crisp Egyptian cotton poplin in a contemporary slim fit.',
        'image':
            'https://images.unsplash.com/photo-1598032895397-b9472444bf93?w=800&q=80',
        'sizes': ['S', 'M', 'L', 'XL', 'XXL'],
        'colors': ['White', 'Light Blue', 'Ecru'],
        'inStock': true,
        'sku': 'ATL-M-005',
      },
      {
        'gender': 'MEN',
        'category': 'ESSENTIALS',
        'name': 'Chino Tailored Trousers',
        'price': 8900,
        'badge': '',
        'description':
            'Clean-cut chinos in a stretch-cotton twill with a mid-rise waist and tapered leg.',
        'image':
            'https://images.unsplash.com/photo-1604644401890-0bd678c83788?w=800&q=80',
        'sizes': ['S', 'M', 'L', 'XL', 'XXL'],
        'colors': ['Khaki', 'Navy', 'Olive', 'Stone'],
        'inStock': true,
        'sku': 'ATL-M-006',
      },
      // ── MEN — KNITWEAR ─────────────────────────────────────────────
      {
        'gender': 'MEN',
        'category': 'KNITWEAR',
        'name': 'Merino Turtleneck',
        'price': 9800,
        'badge': '',
        'description':
            'Ultra-fine Merino wool in a classic turtleneck silhouette.',
        'image':
            'https://images.unsplash.com/photo-1609873814058-a8928924184a?w=800&q=80',
        'sizes': ['S', 'M', 'L', 'XL'],
        'colors': ['Navy', 'Charcoal', 'Ivory', 'Forest'],
        'inStock': true,
        'sku': 'ATL-M-007',
      },
      {
        'gender': 'MEN',
        'category': 'KNITWEAR',
        'name': 'Lambswool V-Neck',
        'price': 7600,
        'badge': '',
        'description':
            'A timeless V-neck sweater in pure lambswool — lightweight and breathable.',
        'image':
            'https://images.unsplash.com/photo-1618354691229-88d47f285158?w=800&q=80',
        'sizes': ['S', 'M', 'L', 'XL', 'XXL'],
        'colors': ['Camel', 'Burgundy', 'Forest', 'Navy'],
        'inStock': true,
        'sku': 'ATL-M-008',
      },
      // ── KIDS — ESSENTIALS ──────────────────────────────────────────
      {
        'gender': 'KIDS',
        'category': 'ESSENTIALS',
        'name': 'Mini Linen Bloomer Set',
        'price': 3200,
        'badge': 'NEW',
        'description':
            'Adorable and breathable linen bloomer set in soft pastel shades.',
        'image':
            'https://images.unsplash.com/photo-1503944168849-8bf86875bbd8?w=800&q=80',
        'sizes': ['0-6M', '6-12M', '1Y', '2Y', '3Y'],
        'colors': ['Blush', 'Lavender', 'Sage'],
        'inStock': true,
        'sku': 'ATL-K-001',
      },
      {
        'gender': 'KIDS',
        'category': 'ESSENTIALS',
        'name': 'Classic Cotton Pinafore',
        'price': 2800,
        'badge': '',
        'description':
            'A sweet A-line pinafore in soft organic cotton with adjustable shoulder straps.',
        'image':
            'https://images.unsplash.com/photo-1519689680058-324335c77eba?w=800&q=80',
        'sizes': ['2Y', '3Y', '4Y', '5Y', '6Y'],
        'colors': ['White', 'Navy', 'Dusty Rose'],
        'inStock': true,
        'sku': 'ATL-K-002',
      },
      // ── KIDS — OUTERWEAR ───────────────────────────────────────────
      {
        'gender': 'KIDS',
        'category': 'OUTERWEAR',
        'name': 'Puffer Quilted Jacket',
        'price': 5500,
        'badge': 'BEST SELLER',
        'description':
            'A lightweight yet warm quilted puffer jacket with a water-resistant outer shell.',
        'image':
            'https://images.unsplash.com/photo-1471286174890-9c112ffca5b4?w=800&q=80',
        'sizes': ['2Y', '3Y', '4Y', '5Y', '6Y', '7Y', '8Y'],
        'colors': ['Navy', 'Red', 'Sage'],
        'inStock': true,
        'sku': 'ATL-K-003',
      },
      {
        'gender': 'KIDS',
        'category': 'OUTERWEAR',
        'name': 'Wool Duffle Coat',
        'price': 7200,
        'badge': '',
        'description':
            'A heritage duffle coat in soft wool-blend with toggle closures.',
        'image':
            'https://images.unsplash.com/photo-1560243563-062bfc001d68?w=800&q=80',
        'sizes': ['3Y', '4Y', '5Y', '6Y', '7Y', '8Y'],
        'colors': ['Camel', 'Navy', 'Red'],
        'inStock': true,
        'sku': 'ATL-K-004',
      },
      // ── KIDS — KNITWEAR ────────────────────────────────────────────
      {
        'gender': 'KIDS',
        'category': 'KNITWEAR',
        'name': 'Merino Wool Cardigan',
        'price': 4200,
        'badge': 'NEW',
        'description':
            'A fine-knit Merino cardigan with pearlescent buttons — soft enough for sensitive skin.',
        'image':
            'https://images.unsplash.com/photo-1522771930-78848d9293e8?w=800&q=80',
        'sizes': ['1Y', '2Y', '3Y', '4Y', '5Y'],
        'colors': ['Oatmeal', 'Dusty Blue', 'Blush'],
        'inStock': true,
        'sku': 'ATL-K-005',
      },
    ];
  }
}
