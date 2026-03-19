import 'package:cloud_firestore/cloud_firestore.dart';

class ForecastRecommendation {
  const ForecastRecommendation({
    required this.itemId,
    required this.itemName,
    required this.currentStock,
    required this.recommendedOrderQuantity,
    required this.unit,
    required this.reason,
    required this.confidence,
    required this.supplier,
  });

  final String itemId;
  final String itemName;
  final double currentStock;
  final double recommendedOrderQuantity;
  final String unit;
  final String reason;
  final double confidence;
  final String supplier;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'itemId': itemId,
      'itemName': itemName,
      'currentStock': currentStock,
      'recommendedOrderQuantity': recommendedOrderQuantity,
      'unit': unit,
      'reason': reason,
      'confidence': confidence,
      'supplier': supplier,
    };
  }

  factory ForecastRecommendation.fromMap(Map<String, dynamic> map) {
    return ForecastRecommendation(
      itemId: map['itemId'] as String? ?? '',
      itemName: map['itemName'] as String? ?? '',
      currentStock: _asDouble(map['currentStock']),
      recommendedOrderQuantity: _asDouble(map['recommendedOrderQuantity']),
      unit: map['unit'] as String? ?? 'pcs',
      reason: map['reason'] as String? ?? '',
      confidence: _asDouble(map['confidence']),
      supplier: map['supplier'] as String? ?? 'Default Supplier',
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
}

class ForecastRecord {
  const ForecastRecord({
    required this.id,
    required this.uid,
    required this.createdAt,
    required this.recommendations,
  });

  final String id;
  final String uid;
  final DateTime createdAt;
  final List<ForecastRecommendation> recommendations;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'createdAt': Timestamp.fromDate(createdAt),
      'recommendations': recommendations
          .map((ForecastRecommendation item) => item.toMap())
          .toList(),
    };
  }

  factory ForecastRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> map = doc.data() ?? <String, dynamic>{};
    final List<dynamic> rawRecommendations =
        map['recommendations'] as List<dynamic>? ?? <dynamic>[];

    return ForecastRecord(
      id: doc.id,
      uid: map['uid'] as String? ?? '',
      createdAt: _asDate(map['createdAt']),
      recommendations: rawRecommendations
          .whereType<Map<String, dynamic>>()
          .map(ForecastRecommendation.fromMap)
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
}
