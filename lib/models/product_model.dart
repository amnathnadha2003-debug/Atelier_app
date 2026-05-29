import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String gender;
  final String category;
  final String name;
  final int price;
  final String badge;
  final String description;
  final String image;
  final List<String> sizes;
  final List<String> colors;
  final bool inStock;

  ProductModel({
    required this.id,
    required this.gender,
    required this.category,
    required this.name,
    required this.price,
    required this.badge,
    required this.description,
    required this.image,
    required this.sizes,
    required this.colors,
    required this.inStock,
  });

  /// Alias so screens can use either `.image` or `.imageUrl`
  String get imageUrl => image;

  /// No sale price in this model — always false
  bool get hasSale => false;
  String? get formattedOriginalPrice => null;

  factory ProductModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id:          doc.id,
      gender:      d['gender']      ?? '',
      category:    d['category']    ?? '',
      name:        d['name']        ?? '',
      price:       (d['price'] ?? 0).toInt(),
      badge:       d['badge']       ?? '',
      description: d['description'] ?? '',
      image:       d['image']       ?? '',
      sizes:       List<String>.from(d['sizes']  ?? []),
      colors:      List<String>.from(d['colors'] ?? []),
      inStock:     d['inStock']     ?? true,
    );
  }

  String get formattedPrice {
    return 'LKR ${price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    )}';
  }

  Map<String, dynamic> toMap() => {
    'gender':      gender,
    'category':    category,
    'name':        name,
    'price':       price,
    'badge':       badge,
    'description': description,
    'image':       image,
    'sizes':       sizes,
    'colors':      colors,
    'inStock':     inStock,
  };
}
