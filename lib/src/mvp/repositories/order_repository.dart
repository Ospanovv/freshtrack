import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/supplier_order.dart';
import '../services/firestore_paths.dart';

class OrderRepository {
  OrderRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore.collection(FirestorePaths.orders);
  }

  Stream<List<SupplierOrder>> watchOrders(String uid) {
    return _collection
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          final List<SupplierOrder> orders = snapshot.docs
              .map(SupplierOrder.fromDoc)
              .toList();
          orders.sort(
            (SupplierOrder a, SupplierOrder b) =>
                b.createdAt.compareTo(a.createdAt),
          );
          return orders;
        });
  }

  Future<SupplierOrder> createDraftOrder({
    required String uid,
    required String supplierName,
    required List<OrderLineItem> items,
    String sourceForecastId = '',
  }) async {
    final double totalCost = items.fold<double>(
      0,
      (double sum, OrderLineItem item) => sum + item.totalCost,
    );

    final SupplierOrder order = SupplierOrder(
      id: '',
      uid: uid,
      supplierName: supplierName,
      status: 'Draft',
      createdAt: DateTime.now(),
      totalCost: totalCost,
      items: items,
      sourceForecastId: sourceForecastId,
    );

    final DocumentReference<Map<String, dynamic>> doc = await _collection.add(
      order.toMap(),
    );

    return SupplierOrder(
      id: doc.id,
      uid: uid,
      supplierName: supplierName,
      status: order.status,
      createdAt: order.createdAt,
      totalCost: totalCost,
      items: items,
      sourceForecastId: sourceForecastId,
    );
  }

  Future<SupplierOrder?> getOrderById(String id) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _collection
        .doc(id)
        .get();
    if (!doc.exists) {
      return null;
    }
    return SupplierOrder.fromDoc(doc);
  }

  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    await _collection.doc(orderId).update(<String, dynamic>{'status': status});
  }

  Future<void> updateOrderItems({
    required String orderId,
    required List<OrderLineItem> items,
  }) async {
    final double totalCost = items.fold<double>(
      0,
      (double sum, OrderLineItem item) => sum + item.totalCost,
    );

    await _collection.doc(orderId).update(<String, dynamic>{
      'items': items.map((OrderLineItem item) => item.toMap()).toList(),
      'totalCost': totalCost,
    });
  }
}
