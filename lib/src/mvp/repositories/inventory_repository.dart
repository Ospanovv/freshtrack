import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/inventory_item_record.dart';
import '../services/firestore_paths.dart';

class InventoryRepository {
  InventoryRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore.collection(FirestorePaths.inventory);
  }

  Stream<List<InventoryItemRecord>> watchInventory(String uid) {
    return _collection
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          final List<InventoryItemRecord> items = snapshot.docs
              .map(InventoryItemRecord.fromDoc)
              .toList();
          items.sort(
            (InventoryItemRecord a, InventoryItemRecord b) =>
                b.updatedAt.compareTo(a.updatedAt),
          );
          return items;
        });
  }

  Future<List<InventoryItemRecord>> fetchInventory(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _collection
        .where('uid', isEqualTo: uid)
        .get();

    final List<InventoryItemRecord> items = snapshot.docs
        .map(InventoryItemRecord.fromDoc)
        .toList();
    items.sort(
      (InventoryItemRecord a, InventoryItemRecord b) =>
          b.updatedAt.compareTo(a.updatedAt),
    );
    return items;
  }

  Future<void> createItem(InventoryItemRecord item) async {
    await _collection.add(item.toMap());
  }

  Future<void> updateItem(InventoryItemRecord item) async {
    await _collection.doc(item.id).update(item.toMap());
  }

  Future<void> deleteItem(String itemId) async {
    await _collection.doc(itemId).delete();
  }
}
