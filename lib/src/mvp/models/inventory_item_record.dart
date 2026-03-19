import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryItemRecord {
  const InventoryItemRecord({
    required this.id,
    required this.uid,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.lowStockThreshold,
    required this.dailyUsage,
    required this.unitCost,
    required this.supplier,
    required this.expiryDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String uid;
  final String name;
  final String category;
  final double quantity;
  final String unit;
  final double lowStockThreshold;
  final double dailyUsage;
  final double unitCost;
  final String supplier;
  final DateTime expiryDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isLowStock => quantity <= lowStockThreshold;

  double get projectedTwoDayUsage => dailyUsage * 2;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'name': name,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'lowStockThreshold': lowStockThreshold,
      'dailyUsage': dailyUsage,
      'unitCost': unitCost,
      'supplier': supplier,
      'expiryDate': Timestamp.fromDate(expiryDate),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory InventoryItemRecord.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final Map<String, dynamic> map = doc.data() ?? <String, dynamic>{};
    return InventoryItemRecord(
      id: doc.id,
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? 'General',
      quantity: _asDouble(map['quantity']),
      unit: map['unit'] as String? ?? 'pcs',
      lowStockThreshold: _asDouble(map['lowStockThreshold'], fallback: 5),
      dailyUsage: _asDouble(map['dailyUsage'], fallback: 1),
      unitCost: _asDouble(map['unitCost'], fallback: 1),
      supplier: map['supplier'] as String? ?? 'Default Supplier',
      expiryDate: _asDate(map['expiryDate']),
      createdAt: _asDate(map['createdAt']),
      updatedAt: _asDate(map['updatedAt']),
    );
  }

  InventoryItemRecord copyWith({
    String? id,
    String? uid,
    String? name,
    String? category,
    double? quantity,
    String? unit,
    double? lowStockThreshold,
    double? dailyUsage,
    double? unitCost,
    String? supplier,
    DateTime? expiryDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InventoryItemRecord(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      dailyUsage: dailyUsage ?? this.dailyUsage,
      unitCost: unitCost ?? this.unitCost,
      supplier: supplier ?? this.supplier,
      expiryDate: expiryDate ?? this.expiryDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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

  static double _asDouble(Object? value, {double fallback = 0}) {
    if (value is int) {
      return value.toDouble();
    }
    if (value is double) {
      return value;
    }
    if (value is String) {
      return double.tryParse(value) ?? fallback;
    }
    return fallback;
  }
}
