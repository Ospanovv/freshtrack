import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user_profile.dart';
import '../services/firestore_paths.dart';

class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _docRef(String uid) {
    return _firestore.collection(FirestorePaths.users).doc(uid);
  }

  Future<void> upsertProfile(User user, {String? preferredName}) async {
    final DocumentSnapshot<Map<String, dynamic>> existingDoc = await _docRef(
      user.uid,
    ).get();
    final AppUserProfile? existing = existingDoc.exists && existingDoc.data() != null
        ? AppUserProfile.fromMap(existingDoc.data()!)
        : null;

    final DateTime now = DateTime.now();
    final String fallbackName = user.email?.split('@').first ?? 'Cafe Owner';
    final String name = (preferredName ?? user.displayName ?? fallbackName)
        .trim();

    final AppUserProfile profile = AppUserProfile(
      uid: user.uid,
      name: name,
      email: user.email ?? '',
      avatarUrl: user.photoURL ?? '',
      createdAt: existing?.createdAt ?? now,
      lastSignInAt: now,
      businessType: existing?.businessType ?? '',
      businessSize: existing?.businessSize ?? '',
      posStatus: existing?.posStatus ?? '',
      inventoryManagement: existing?.inventoryManagement ?? '',
      mainGoal: existing?.mainGoal ?? '',
      posSystemName: existing?.posSystemName ?? '',
      dataInputMode: existing?.dataInputMode ?? '',
      onboardingCompleted: existing?.onboardingCompleted ?? false,
      onboardingCompletedAt: existing?.onboardingCompletedAt,
    );

    await _docRef(user.uid).set(profile.toMap(), SetOptions(merge: true));
  }

  Future<AppUserProfile?> fetchProfile(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _docRef(uid).get();
    if (!doc.exists || doc.data() == null) {
      return null;
    }
    return AppUserProfile.fromMap(doc.data()!);
  }

  Future<void> saveBusinessOnboarding({
    required String uid,
    required String businessType,
    required String businessSize,
    required String posStatus,
    required String inventoryManagement,
    required String mainGoal,
    String posSystemName = '',
    String dataInputMode = '',
  }) async {
    await _docRef(uid).set(<String, dynamic>{
      'businessType': businessType.trim(),
      'businessSize': businessSize.trim(),
      'posStatus': posStatus.trim(),
      'inventoryManagement': inventoryManagement.trim(),
      'mainGoal': mainGoal.trim(),
      'posSystemName': posSystemName.trim(),
      'dataInputMode': dataInputMode.trim(),
      'onboardingCompleted': true,
      'onboardingCompletedAt': Timestamp.fromDate(DateTime.now()),
      'lastSignInAt': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
  }

  Future<void> updatePosSetup({
    required String uid,
    required String posSystemName,
    required String dataInputMode,
  }) async {
    await _docRef(uid).set(<String, dynamic>{
      'posSystemName': posSystemName.trim(),
      'dataInputMode': dataInputMode.trim(),
      'lastSignInAt': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
  }

  Stream<AppUserProfile?> watchProfile(String uid) {
    return _docRef(uid).snapshots().map((
      DocumentSnapshot<Map<String, dynamic>> doc,
    ) {
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return AppUserProfile.fromMap(doc.data()!);
    });
  }
}
