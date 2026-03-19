import 'package:flutter/material.dart';

import '../models/app_models.dart';

class MockData {
  static const String appName = 'FreshTrack AI';
  static const String valueProposition =
      'Predict demand. Automate orders. Reduce waste.';

  static const CafeProfile cafeProfile = CafeProfile(
    name: 'Luna Brew Cafe',
    location: 'Almaty, Abay Ave 152',
    businessType: 'Specialty Coffee & Bakery',
    preferredOrderTime: '8:30 PM',
    posConnected: true,
    whatsAppConnected: true,
    branches: 2,
  );

  static const List<OnboardingCardContent>
  onboardingCards = <OnboardingCardContent>[
    OnboardingCardContent(
      title: 'Demand Forecasting',
      description:
          'AI predicts tomorrow and weekly demand from sales history, weekday patterns, and weather.',
      icon: Icons.insights_rounded,
    ),
    OnboardingCardContent(
      title: 'Waste Reduction',
      description:
          'Track expiry risk and reduce over-ordering with daily waste prevention suggestions.',
      icon: Icons.recycling_rounded,
    ),
    OnboardingCardContent(
      title: 'Supplier Automation',
      description:
          'Generate optimized orders instantly and send them to suppliers with one tap on WhatsApp.',
      icon: Icons.local_shipping_rounded,
    ),
    OnboardingCardContent(
      title: 'WhatsApp Order Sending',
      description:
          'Ready-to-send order messages keep communication simple for small cafe teams.',
      icon: Icons.chat_rounded,
    ),
  ];

  static final List<InventoryItem> inventoryItems = <InventoryItem>[
    InventoryItem(
      id: 'inv-001',
      name: 'Whole Milk',
      category: 'Milk',
      quantity: 8,
      unit: 'L',
      expiryDate: DateTime(2026, 3, 18),
      status: InventoryStatus.critical,
      wasteRisk: 0.28,
    ),
    InventoryItem(
      id: 'inv-002',
      name: 'Oat Milk',
      category: 'Milk',
      quantity: 14,
      unit: 'L',
      expiryDate: DateTime(2026, 3, 20),
      status: InventoryStatus.lowStock,
      wasteRisk: 0.16,
    ),
    InventoryItem(
      id: 'inv-003',
      name: 'House Espresso Beans',
      category: 'Coffee Beans',
      quantity: 4,
      unit: 'packs',
      expiryDate: DateTime(2026, 5, 30),
      status: InventoryStatus.lowStock,
      wasteRisk: 0.09,
    ),
    InventoryItem(
      id: 'inv-004',
      name: 'Vanilla Syrup',
      category: 'Syrups',
      quantity: 6,
      unit: 'bottles',
      expiryDate: DateTime(2026, 8, 1),
      status: InventoryStatus.healthy,
      wasteRisk: 0.07,
    ),
    InventoryItem(
      id: 'inv-005',
      name: 'Croissants',
      category: 'Pastries',
      quantity: 22,
      unit: 'pcs',
      expiryDate: DateTime(2026, 3, 17),
      status: InventoryStatus.expiringSoon,
      wasteRisk: 0.64,
    ),
    InventoryItem(
      id: 'inv-006',
      name: 'Blueberries',
      category: 'Fruits',
      quantity: 3,
      unit: 'kg',
      expiryDate: DateTime(2026, 3, 19),
      status: InventoryStatus.expiringSoon,
      wasteRisk: 0.41,
    ),
    InventoryItem(
      id: 'inv-007',
      name: 'Iced Cups 16oz',
      category: 'Cups / Packaging',
      quantity: 110,
      unit: 'pcs',
      expiryDate: DateTime(2027, 1, 10),
      status: InventoryStatus.healthy,
      wasteRisk: 0.01,
    ),
    InventoryItem(
      id: 'inv-008',
      name: 'Chocolate Muffins',
      category: 'Pastries',
      quantity: 12,
      unit: 'pcs',
      expiryDate: DateTime(2026, 3, 18),
      status: InventoryStatus.lowStock,
      wasteRisk: 0.35,
    ),
  ];

  static final List<ForecastPoint> next7DayDemand = <ForecastPoint>[
    ForecastPoint(date: DateTime(2026, 3, 18), demand: 84),
    ForecastPoint(date: DateTime(2026, 3, 19), demand: 92),
    ForecastPoint(date: DateTime(2026, 3, 20), demand: 104),
    ForecastPoint(date: DateTime(2026, 3, 21), demand: 124),
    ForecastPoint(date: DateTime(2026, 3, 22), demand: 132),
    ForecastPoint(date: DateTime(2026, 3, 23), demand: 98),
    ForecastPoint(date: DateTime(2026, 3, 24), demand: 89),
  ];

  static final List<ForecastRecommendation> forecastRecommendations =
      <ForecastRecommendation>[
        ForecastRecommendation(
          item: 'Whole Milk',
          expectedDemand: 18,
          recommendedOrder: 12,
          unit: 'L',
          confidence: 0.88,
          factors: <String>['Weekend traffic', 'Cool weather'],
        ),
        ForecastRecommendation(
          item: 'Espresso Beans',
          expectedDemand: 9,
          recommendedOrder: 4,
          unit: 'packs',
          confidence: 0.84,
          factors: <String>['Morning rush trend', 'Historical sell-through'],
        ),
        ForecastRecommendation(
          item: 'Croissants',
          expectedDemand: 34,
          recommendedOrder: 20,
          unit: 'pcs',
          confidence: 0.79,
          factors: <String>['Sunday brunch demand', 'Holiday footfall'],
        ),
        ForecastRecommendation(
          item: 'Iced Latte Syrup',
          expectedDemand: 6,
          recommendedOrder: 3,
          unit: 'bottles',
          confidence: 0.75,
          factors: <String>['Promotion planned', 'Weather warming trend'],
        ),
      ];

  static const List<String> dashboardAiSuggestions = <String>[
    'Order 12L milk tomorrow to avoid stockout before afternoon peak.',
    'Reduce pastry stock by 15% on Tuesdays to cut end-of-day waste.',
    'Promote iced latte today; weather pattern suggests +18% demand.',
  ];

  static const List<String> dailyRecommendations = <String>[
    'Dish of the Day: Pistachio cold brew bundle.',
    'Auto-restock trigger enabled for milk below 10L.',
    'Emergency reorder suggested for espresso beans by 4 PM.',
  ];

  static const List<InsightMetric> dashboardMiniMetrics = <InsightMetric>[
    InsightMetric(
      label: 'Waste Saved',
      value: '14.2 kg',
      trend: '+18%',
      subtitle: 'vs last week',
    ),
    InsightMetric(
      label: 'Profit Impact',
      value: '+\$1,240',
      trend: '+9%',
      subtitle: 'monthly uplift',
    ),
    InsightMetric(
      label: 'Forecast Accuracy',
      value: '87%',
      trend: '+4 pts',
      subtitle: '7-day average',
    ),
    InsightMetric(
      label: 'Inventory Health',
      value: '81/100',
      trend: 'Stable',
      subtitle: 'low waste risk',
    ),
  ];

  static final List<OrderLineItem> recommendedOrderItems = <OrderLineItem>[
    const OrderLineItem(
      name: 'Whole Milk',
      quantity: 12,
      unit: 'L',
      pricePerUnit: 2.0,
    ),
    const OrderLineItem(
      name: 'Espresso Beans',
      quantity: 4,
      unit: 'packs',
      pricePerUnit: 18,
    ),
    const OrderLineItem(
      name: 'Croissants',
      quantity: 20,
      unit: 'pcs',
      pricePerUnit: 0.95,
    ),
    const OrderLineItem(
      name: 'Blueberries',
      quantity: 4,
      unit: 'kg',
      pricePerUnit: 5.6,
    ),
  ];

  static final List<OrderHistoryEntry> orderHistory = <OrderHistoryEntry>[
    OrderHistoryEntry(
      id: 'ord-9281',
      date: DateTime(2026, 3, 15),
      supplier: 'Alma Dairy Co.',
      total: 124,
      status: OrderStatus.delivered,
      items: <OrderLineItem>[
        const OrderLineItem(
          name: 'Whole Milk',
          quantity: 16,
          unit: 'L',
          pricePerUnit: 2,
        ),
      ],
    ),
    OrderHistoryEntry(
      id: 'ord-9282',
      date: DateTime(2026, 3, 16),
      supplier: 'Bean District',
      total: 96,
      status: OrderStatus.confirmed,
      items: <OrderLineItem>[
        const OrderLineItem(
          name: 'Espresso Beans',
          quantity: 4,
          unit: 'packs',
          pricePerUnit: 24,
        ),
      ],
    ),
    OrderHistoryEntry(
      id: 'ord-9283',
      date: DateTime(2026, 3, 17),
      supplier: 'Bakes Hub',
      total: 46,
      status: OrderStatus.sent,
      items: <OrderLineItem>[
        const OrderLineItem(
          name: 'Croissants',
          quantity: 40,
          unit: 'pcs',
          pricePerUnit: 1.15,
        ),
      ],
    ),
  ];

  static final List<AppAlert> alerts = <AppAlert>[
    AppAlert(
      id: 'alert-001',
      title: 'Milk Stock Critical',
      message: 'Whole milk will run out by tomorrow noon based on forecast.',
      time: DateTime(2026, 3, 17, 9, 20),
      severity: AlertSeverity.critical,
    ),
    AppAlert(
      id: 'alert-002',
      title: 'Pastries Expiring Today',
      message: '22 croissants should be discounted after 5 PM to reduce waste.',
      time: DateTime(2026, 3, 17, 11, 10),
      severity: AlertSeverity.warning,
    ),
    AppAlert(
      id: 'alert-003',
      title: 'Demand Spike Expected',
      message: 'Weekend demand expected +21% due to city marathon event.',
      time: DateTime(2026, 3, 17, 12, 5),
      severity: AlertSeverity.info,
    ),
    AppAlert(
      id: 'alert-004',
      title: 'Supplier Order Pending',
      message: 'Tomorrow order draft is not sent to Alma Dairy Co. yet.',
      time: DateTime(2026, 3, 17, 14, 40),
      severity: AlertSeverity.warning,
    ),
  ];

  static final List<SupplierContact> suppliers = <SupplierContact>[
    SupplierContact(
      id: 'sup-1',
      name: 'Alma Dairy Co.',
      phone: '+7 701 210 23 11',
      categories: <String>['Milk', 'Dairy'],
      lastOrderDate: DateTime(2026, 3, 16),
      preferred: true,
    ),
    SupplierContact(
      id: 'sup-2',
      name: 'Bean District',
      phone: '+7 777 928 11 35',
      categories: <String>['Coffee Beans', 'Syrups'],
      lastOrderDate: DateTime(2026, 3, 16),
    ),
    SupplierContact(
      id: 'sup-3',
      name: 'Bakes Hub',
      phone: '+7 705 451 92 71',
      categories: <String>['Pastries'],
      lastOrderDate: DateTime(2026, 3, 17),
    ),
    SupplierContact(
      id: 'sup-4',
      name: 'Fresh Valley Produce',
      phone: '+7 775 118 49 62',
      categories: <String>['Fruits'],
      lastOrderDate: DateTime(2026, 3, 14),
    ),
  ];

  static const List<String> forecastFactors = <String>[
    'Weather: 14°C and cloudy',
    'Local event: Almaty city marathon nearby',
    'Weekend effect: +17% traffic',
    'Historical sales: last 8 weeks',
    'Holiday effect: Nauryz pre-holiday bump',
  ];

  static final List<SalesWastePoint> salesVsWaste = <SalesWastePoint>[
    const SalesWastePoint(day: 'Mon', sales: 540, waste: 62),
    const SalesWastePoint(day: 'Tue', sales: 510, waste: 59),
    const SalesWastePoint(day: 'Wed', sales: 575, waste: 55),
    const SalesWastePoint(day: 'Thu', sales: 600, waste: 48),
    const SalesWastePoint(day: 'Fri', sales: 680, waste: 51),
    const SalesWastePoint(day: 'Sat', sales: 760, waste: 46),
    const SalesWastePoint(day: 'Sun', sales: 710, waste: 42),
  ];

  static final List<RankedItem> topWasteItems = <RankedItem>[
    const RankedItem(
      name: 'Croissants',
      metric: '4.8 kg/week',
      note: 'High evening leftovers',
    ),
    const RankedItem(
      name: 'Blueberries',
      metric: '2.1 kg/week',
      note: 'Short shelf life',
    ),
    const RankedItem(
      name: 'Whole Milk',
      metric: '1.7 kg/week',
      note: 'Oversupply on Tuesdays',
    ),
  ];

  static final List<RankedItem> topProfitableItems = <RankedItem>[
    const RankedItem(
      name: 'Iced Latte',
      metric: '41% margin',
      note: 'Strong afternoon sales',
    ),
    const RankedItem(
      name: 'Flat White',
      metric: '38% margin',
      note: 'Consistent demand',
    ),
    const RankedItem(
      name: 'Pistachio Croissant',
      metric: '34% margin',
      note: 'Great bundle item',
    ),
  ];

  static const List<String> insightsAiRecommendations = <String>[
    'Promote croissants after 5 PM to reduce evening waste by ~22%.',
    'Reduce milk ordering on Tuesdays by 10% based on current trend.',
    'Bundle slow-moving pastries with coffee during 3 PM - 6 PM.',
    'Shift one order window from morning to evening for fresher stock.',
  ];

  static const List<String> whatChangedToday = <String>[
    'Forecast increased for Saturday (+11 drinks) due to marathon traffic.',
    'Waste risk for pastries rose from 0.49 to 0.64.',
    'Bean inventory dropped below reorder threshold at 2:15 PM.',
  ];
}
