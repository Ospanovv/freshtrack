import 'package:cloud_firestore/cloud_firestore.dart';

class AppUserProfile {
  const AppUserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.createdAt,
    required this.lastSignInAt,
    this.businessType = '',
    this.businessSize = '',
    this.posStatus = '',
    this.inventoryManagement = '',
    this.mainGoal = '',
    this.posSystemName = '',
    this.dataInputMode = '',
    this.onboardingCompleted = false,
    this.onboardingCompletedAt,
  });

  final String uid;
  final String name;
  final String email;
  final String avatarUrl;
  final DateTime createdAt;
  final DateTime lastSignInAt;
  final String businessType;
  final String businessSize;
  final String posStatus;
  final String inventoryManagement;
  final String mainGoal;
  final String posSystemName;
  final String dataInputMode;
  final bool onboardingCompleted;
  final DateTime? onboardingCompletedAt;

  bool get hasPos =>
      posStatus.toLowerCase() == 'yes' ||
      posStatus.toLowerCase() == 'planning to use one';

  String get businessTypeLabel =>
      businessType.trim().isEmpty ? 'Cafe' : businessType;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'name': name,
      'email': email,
      'avatar': avatarUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastSignInAt': Timestamp.fromDate(lastSignInAt),
      'businessType': businessType,
      'businessSize': businessSize,
      'posStatus': posStatus,
      'inventoryManagement': inventoryManagement,
      'mainGoal': mainGoal,
      'posSystemName': posSystemName,
      'dataInputMode': dataInputMode,
      'onboardingCompleted': onboardingCompleted,
      'onboardingCompletedAt': onboardingCompletedAt == null
          ? null
          : Timestamp.fromDate(onboardingCompletedAt!),
    };
  }

  factory AppUserProfile.fromMap(Map<String, dynamic> map) {
    return AppUserProfile(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      avatarUrl: map['avatar'] as String? ?? '',
      createdAt: _asDate(map['createdAt']),
      lastSignInAt: _asDate(map['lastSignInAt']),
      businessType: map['businessType'] as String? ?? '',
      businessSize: map['businessSize'] as String? ?? '',
      posStatus: map['posStatus'] as String? ?? '',
      inventoryManagement: map['inventoryManagement'] as String? ?? '',
      mainGoal: map['mainGoal'] as String? ?? '',
      posSystemName: map['posSystemName'] as String? ?? '',
      dataInputMode: map['dataInputMode'] as String? ?? '',
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
      onboardingCompletedAt: _asNullableDate(map['onboardingCompletedAt']),
    );
  }

  AppUserProfile copyWith({
    String? uid,
    String? name,
    String? email,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? lastSignInAt,
    String? businessType,
    String? businessSize,
    String? posStatus,
    String? inventoryManagement,
    String? mainGoal,
    String? posSystemName,
    String? dataInputMode,
    bool? onboardingCompleted,
    DateTime? onboardingCompletedAt,
  }) {
    return AppUserProfile(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      lastSignInAt: lastSignInAt ?? this.lastSignInAt,
      businessType: businessType ?? this.businessType,
      businessSize: businessSize ?? this.businessSize,
      posStatus: posStatus ?? this.posStatus,
      inventoryManagement: inventoryManagement ?? this.inventoryManagement,
      mainGoal: mainGoal ?? this.mainGoal,
      posSystemName: posSystemName ?? this.posSystemName,
      dataInputMode: dataInputMode ?? this.dataInputMode,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      onboardingCompletedAt: onboardingCompletedAt ?? this.onboardingCompletedAt,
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

  static DateTime? _asNullableDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }
}
