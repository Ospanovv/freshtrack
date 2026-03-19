import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/forecast_models.dart';
import '../models/inventory_item_record.dart';
import '../services/firestore_paths.dart';

class ForecastRepository {
  ForecastRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore.collection(FirestorePaths.forecasts);
  }

  Future<ForecastRecord> generateAndSaveForecast({
    required String uid,
    required List<InventoryItemRecord> inventory,
  }) async {
    final List<ForecastRecommendation> recommendations =
        inventory
            .map(_buildRecommendation)
            .whereType<ForecastRecommendation>()
            .toList()
          ..sort(
            (ForecastRecommendation a, ForecastRecommendation b) => b
                .recommendedOrderQuantity
                .compareTo(a.recommendedOrderQuantity),
          );

    final ForecastRecord record = ForecastRecord(
      id: '',
      uid: uid,
      createdAt: DateTime.now(),
      recommendations: recommendations,
    );

    final DocumentReference<Map<String, dynamic>> doc = await _collection.add(
      record.toMap(),
    );

    return ForecastRecord(
      id: doc.id,
      uid: uid,
      createdAt: record.createdAt,
      recommendations: recommendations,
    );
  }

  Stream<ForecastRecord?> watchLatestForecast(String uid) {
    return _collection
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          if (snapshot.docs.isEmpty) {
            return null;
          }
          final List<ForecastRecord> records = snapshot.docs
              .map(ForecastRecord.fromDoc)
              .toList()
            ..sort(
              (ForecastRecord a, ForecastRecord b) =>
                  b.createdAt.compareTo(a.createdAt),
            );
          return records.first;
        });
  }

  ForecastRecommendation? _buildRecommendation(InventoryItemRecord item) {
    final double projectedDemand = item.dailyUsage * 3;
    final double desiredStock = item.lowStockThreshold + projectedDemand;
    final double shortage = desiredStock - item.quantity;

    if (shortage <= 0) {
      return null;
    }

    final double recommendedOrder = math.max(1, shortage.ceilToDouble());
    final bool lowStock = item.quantity <= item.lowStockThreshold;
    final double confidence = (0.62 + (math.min(shortage, 20) / 100)).clamp(
      0.65,
      0.95,
    );

    final String reason = lowStock
        ? 'Current stock is below threshold and projected usage is high.'
        : 'Projected 3-day usage will reduce stock below safe level.';

    return ForecastRecommendation(
      itemId: item.id,
      itemName: item.name,
      currentStock: item.quantity,
      recommendedOrderQuantity: recommendedOrder,
      unit: item.unit,
      reason: reason,
      confidence: confidence,
      supplier: item.supplier,
    );
  }
}
