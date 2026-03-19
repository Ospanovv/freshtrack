import 'package:flutter/material.dart';

enum InventoryStatus { healthy, lowStock, expiringSoon, critical }

enum OrderStatus { draft, sent, confirmed, delivered }

enum AlertSeverity { info, warning, critical }

enum UserRole { owner, manager }

extension InventoryStatusX on InventoryStatus {
  String get label => switch (this) {
    InventoryStatus.healthy => 'Healthy',
    InventoryStatus.lowStock => 'Low Stock',
    InventoryStatus.expiringSoon => 'Expiring Soon',
    InventoryStatus.critical => 'Critical',
  };
}

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
    OrderStatus.draft => 'Draft',
    OrderStatus.sent => 'Sent',
    OrderStatus.confirmed => 'Confirmed',
    OrderStatus.delivered => 'Delivered',
  };
}

extension AlertSeverityX on AlertSeverity {
  String get label => switch (this) {
    AlertSeverity.info => 'Info',
    AlertSeverity.warning => 'Warning',
    AlertSeverity.critical => 'Critical',
  };
}

extension UserRoleX on UserRole {
  String get label => switch (this) {
    UserRole.owner => 'Owner',
    UserRole.manager => 'Manager',
  };
}

class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.expiryDate,
    required this.status,
    required this.wasteRisk,
  });

  final String id;
  final String name;
  final String category;
  final double quantity;
  final String unit;
  final DateTime expiryDate;
  final InventoryStatus status;
  final double wasteRisk;

  InventoryItem copyWith({
    String? id,
    String? name,
    String? category,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    InventoryStatus? status,
    double? wasteRisk,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
      wasteRisk: wasteRisk ?? this.wasteRisk,
    );
  }
}

class ForecastPoint {
  const ForecastPoint({required this.date, required this.demand});

  final DateTime date;
  final double demand;
}

class ForecastRecommendation {
  const ForecastRecommendation({
    required this.item,
    required this.expectedDemand,
    required this.recommendedOrder,
    required this.unit,
    required this.confidence,
    required this.factors,
  });

  final String item;
  final double expectedDemand;
  final double recommendedOrder;
  final String unit;
  final double confidence;
  final List<String> factors;
}

class SupplierContact {
  const SupplierContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.categories,
    required this.lastOrderDate,
    this.preferred = false,
  });

  final String id;
  final String name;
  final String phone;
  final List<String> categories;
  final DateTime lastOrderDate;
  final bool preferred;
}

class OrderLineItem {
  const OrderLineItem({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.pricePerUnit,
  });

  final String name;
  final double quantity;
  final String unit;
  final double pricePerUnit;

  double get lineTotal => quantity * pricePerUnit;
}

class OrderHistoryEntry {
  const OrderHistoryEntry({
    required this.id,
    required this.date,
    required this.supplier,
    required this.total,
    required this.status,
    required this.items,
  });

  final String id;
  final DateTime date;
  final String supplier;
  final double total;
  final OrderStatus status;
  final List<OrderLineItem> items;
}

class AppAlert {
  const AppAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.severity,
    this.resolved = false,
  });

  final String id;
  final String title;
  final String message;
  final DateTime time;
  final AlertSeverity severity;
  final bool resolved;

  AppAlert copyWith({
    String? id,
    String? title,
    String? message,
    DateTime? time,
    AlertSeverity? severity,
    bool? resolved,
  }) {
    return AppAlert(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      time: time ?? this.time,
      severity: severity ?? this.severity,
      resolved: resolved ?? this.resolved,
    );
  }
}

class InsightMetric {
  const InsightMetric({
    required this.label,
    required this.value,
    required this.trend,
    required this.subtitle,
  });

  final String label;
  final String value;
  final String trend;
  final String subtitle;
}

class RankedItem {
  const RankedItem({
    required this.name,
    required this.metric,
    required this.note,
  });

  final String name;
  final String metric;
  final String note;
}

class SalesWastePoint {
  const SalesWastePoint({
    required this.day,
    required this.sales,
    required this.waste,
  });

  final String day;
  final double sales;
  final double waste;
}

class CafeProfile {
  const CafeProfile({
    required this.name,
    required this.location,
    required this.businessType,
    required this.preferredOrderTime,
    required this.posConnected,
    required this.whatsAppConnected,
    required this.branches,
  });

  final String name;
  final String location;
  final String businessType;
  final String preferredOrderTime;
  final bool posConnected;
  final bool whatsAppConnected;
  final int branches;
}

class OnboardingCardContent {
  const OnboardingCardContent({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}
