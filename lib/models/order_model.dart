import 'package:cloud_firestore/cloud_firestore.dart';

/// A single item inside an order document
class OrderItem {
  final String productId;
  final String name;
  final String category;
  final String imageUrl;  // stored as 'image' in Firestore
  final int    price;
  final int    quantity;
  final String size;
  final String color;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.size,
    required this.color,
  });

  // FIX 3: Read 'image' key (not 'imageUrl') — matches what order_service writes
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] as String? ?? '',
      name:      map['name']      as String? ?? '',
      category:  map['category']  as String? ?? '',
      imageUrl:  map['image']     as String? ?? '',  // ← key is 'image'
      price:    (map['price']     as num?)?.toInt() ?? 0,
      quantity: (map['quantity']  as num?)?.toInt() ?? 1,
      size:      map['size']      as String? ?? '',
      color:     map['color']     as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'name':      name,
    'category':  category,
    'image':     imageUrl,   // write as 'image'
    'price':     price,
    'quantity':  quantity,
    'size':      size,
    'color':     color,
  };
}

/// A full order document from Firestore orders/{orderId}
class OrderModel {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final int    total;
  final int    subtotal;
  final int    shippingCost;
  final String status;
  final String paymentMethod;
  final Map<String, dynamic> deliveryDetails;
  final DateTime? createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.subtotal,
    required this.shippingCost,
    required this.status,
    required this.paymentMethod,
    required this.deliveryDetails,
    this.createdAt,
  });

  // ── Firestore deserialization ──────────────────────────────────────
  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    final rawItems = data['items'] as List<dynamic>? ?? [];

    DateTime? date;
    final ts = data['createdAt'];
    if (ts is Timestamp) date = ts.toDate();

    return OrderModel(
      id:          doc.id,
      userId:      data['userId']        as String? ?? '',
      total:      (data['total']         as num?)?.toInt() ?? 0,
      subtotal:   (data['subtotal']      as num?)?.toInt() ?? 0,
      shippingCost:(data['shippingCost'] as num?)?.toInt() ?? 0,
      status:      data['status']        as String? ?? 'PROCESSING',
      paymentMethod: data['paymentMethod'] as String? ?? '',
      deliveryDetails: Map<String, dynamic>.from(
          data['deliveryDetails'] as Map? ?? {}),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItem.fromMap)
          .toList(),
      createdAt: date,
    );
  }

  // ── Convenience getters used by the UI ────────────────────────────

  /// e.g. "#ATL-A3F9B2"
  String get shortId {
    final safe = id.length >= 6 ? id.substring(0, 6) : id;
    return '#ATL-${safe.toUpperCase()}';
  }

  /// e.g. "LKR 24,900"
  String get formattedTotal {
    final formatted = total.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]},',
    );
    return 'LKR $formatted';
  }

  /// e.g. "12 April 2026"
  String get formattedDate {
    if (createdAt == null) return '';
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${createdAt!.day} ${months[createdAt!.month]} ${createdAt!.year}';
  }

  /// Image URL of the first item — used as the order thumbnail
  String? get firstItemImage =>
      items.isNotEmpty ? items.first.imageUrl : null;

  /// Name of the first item
  String? get firstItemName =>
      items.isNotEmpty ? items.first.name : null;
}
