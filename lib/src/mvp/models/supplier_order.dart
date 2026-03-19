import 'package:cloud_firestore/cloud_firestore.dart';

class OrderLineItem {
  const OrderLineItem({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.unitCost,
  });

  final String itemId;
  final String name;
  final double quantity;
  final String unit;
  final double unitCost;

  double get totalCost => quantity * unitCost;
  String get formattedQuantity => formatQuantity(quantity, unit);

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'itemId': itemId,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'unitCost': unitCost,
    };
  }

  factory OrderLineItem.fromMap(Map<String, dynamic> map) {
    return OrderLineItem(
      itemId: map['itemId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      quantity: _asDouble(map['quantity']),
      unit: map['unit'] as String? ?? 'pcs',
      unitCost: _asDouble(map['unitCost']),
    );
  }

  static double _asDouble(Object? value) {
    if (value is int) {
      return value.toDouble();
    }
    if (value is double) {
      return value;
    }
    return 0;
  }

  static String formatQuantity(double quantity, String unit) {
    final String normalizedUnit = unit.trim().toLowerCase();
    const Set<String> decimalUnits = <String>{
      'l',
      'liter',
      'litre',
      'ml',
      'kg',
      'g',
    };

    if (decimalUnits.contains(normalizedUnit)) {
      final double rounded = (quantity * 10).roundToDouble() / 10;
      final bool whole = (rounded - rounded.truncateToDouble()).abs() < 0.001;
      return whole
          ? rounded.truncate().toString()
          : rounded.toStringAsFixed(1);
    }

    return quantity.round().toString();
  }
}

class SupplierOrder {
  const SupplierOrder({
    required this.id,
    required this.uid,
    required this.supplierName,
    required this.status,
    required this.createdAt,
    required this.totalCost,
    required this.items,
    required this.sourceForecastId,
  });

  final String id;
  final String uid;
  final String supplierName;
  final String status;
  final DateTime createdAt;
  final double totalCost;
  final List<OrderLineItem> items;
  final String sourceForecastId;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'supplierName': supplierName,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'totalCost': totalCost,
      'sourceForecastId': sourceForecastId,
      'items': items.map((OrderLineItem item) => item.toMap()).toList(),
    };
  }

  factory SupplierOrder.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> map = doc.data() ?? <String, dynamic>{};
    final List<dynamic> rawItems =
        map['items'] as List<dynamic>? ?? <dynamic>[];

    return SupplierOrder(
      id: doc.id,
      uid: map['uid'] as String? ?? '',
      supplierName: map['supplierName'] as String? ?? 'Unknown Supplier',
      status: map['status'] as String? ?? 'Draft',
      createdAt: _asDate(map['createdAt']),
      totalCost: _asDouble(map['totalCost']),
      sourceForecastId: map['sourceForecastId'] as String? ?? '',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderLineItem.fromMap)
          .toList(),
    );
  }

  static DateTime _asDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return DateTime.now();
  }

  static double _asDouble(Object? value) {
    if (value is int) {
      return value.toDouble();
    }
    if (value is double) {
      return value;
    }
    return 0;
  }
}
