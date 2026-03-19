import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _loading = true;
  late final List<OrderLineItem> _recommendedItems;
  late final Map<String, double> _quantities;
  late List<OrderHistoryEntry> _history;
  String? _selectedSupplier;

  @override
  void initState() {
    super.initState();
    _recommendedItems = List<OrderLineItem>.from(
      MockData.recommendedOrderItems,
    );
    _quantities = <String, double>{
      for (final OrderLineItem item in _recommendedItems)
        item.name: item.quantity,
    };
    _history = List<OrderHistoryEntry>.from(MockData.orderHistory);
    _selectedSupplier = MockData.suppliers.first.name;

    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    });
  }

  double get _subtotal {
    double total = 0;
    for (final OrderLineItem item in _recommendedItems) {
      total += (_quantities[item.name] ?? item.quantity) * item.pricePerUnit;
    }
    return total;
  }

  double get _deliveryFee => 12;

  double get _tax => _subtotal * 0.08;

  double get _total => _subtotal + _deliveryFee + _tax;

  String get _whatsAppMessage {
    final List<String> parts = _recommendedItems.map((OrderLineItem item) {
      final double quantity = _quantities[item.name] ?? item.quantity;
      final String value = quantity == quantity.roundToDouble()
          ? quantity.toInt().toString()
          : quantity.toStringAsFixed(1);
      return '$value ${item.unit} ${item.name.toLowerCase()}';
    }).toList();

    return 'Hello, we would like to order ${parts.join(', ')} for tomorrow.';
  }

  SupplierContact get _currentSupplier {
    return MockData.suppliers.firstWhere(
      (SupplierContact supplier) => supplier.name == _selectedSupplier,
      orElse: () => MockData.suppliers.first,
    );
  }

  void _updateQuantity(String itemName, double nextValue) {
    if (nextValue < 0) {
      return;
    }

    setState(() {
      _quantities[itemName] = nextValue;
    });
  }

  void _generateOrder() {
    final OrderHistoryEntry draft = OrderHistoryEntry(
      id: 'ord-${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      supplier: _selectedSupplier ?? 'Unknown supplier',
      total: _total,
      status: OrderStatus.draft,
      items: _recommendedItems
          .map(
            (OrderLineItem item) => OrderLineItem(
              name: item.name,
              quantity: _quantities[item.name] ?? item.quantity,
              unit: item.unit,
              pricePerUnit: item.pricePerUnit,
            ),
          )
          .toList(),
    );

    setState(() {
      _history = <OrderHistoryEntry>[draft, ..._history];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order draft generated. Ready to send.')),
    );
  }

  Future<void> _showWhatsAppPreview() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'WhatsApp Order Draft',
                style: Theme.of(context).textTheme.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),
              SoftCard(
                margin: EdgeInsets.zero,
                child: Text(
                  _whatsAppMessage,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppPalette.whatsapp,
                  ),
                  icon: const Icon(Icons.chat_rounded),
                  label: const Text('Send via WhatsApp'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const LoadingStateView(
        message: 'Preparing smart order workflow...',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        96,
      ),
      children: <Widget>[
        _buildSupplierCard(context),
        _buildSummaryCard(context),
        _buildEditableItems(context),
        _buildPriceBreakdown(context),
        _buildPrimaryCtas(context),
        _buildHistoryTimeline(context),
      ],
    );
  }

  Widget _buildSupplierCard(BuildContext context) {
    final SupplierContact supplier = _currentSupplier;

    return SoftCard(
      gradient: const LinearGradient(
        colors: <Color>[Color(0xFFFFFFFF), Color(0xFFF4F9F6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Supplier Card',
            subtitle: 'Select supplier and communication channel',
            icon: Icons.storefront_rounded,
          ),
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 20,
                backgroundColor: AppPalette.primary.withValues(alpha: 0.15),
                child: const Icon(
                  Icons.local_shipping_outlined,
                  color: AppPalette.primaryDark,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      supplier.name,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      supplier.phone,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (supplier.preferred)
                const AppTag(
                  text: 'Preferred',
                  color: AppPalette.primary,
                  icon: Icons.verified_rounded,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _selectedSupplier,
            decoration: const InputDecoration(
              labelText: 'Supplier',
              prefixIcon: Icon(Icons.business_rounded),
            ),
            items: MockData.suppliers
                .map(
                  (SupplierContact supplier) => DropdownMenuItem<String>(
                    value: supplier.name,
                    child: Text(supplier.name),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              setState(() {
                _selectedSupplier = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Order Summary',
            subtitle: 'Forecast-driven purchasing snapshot',
            icon: Icons.summarize_rounded,
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: MetricCard(
                  label: 'Items',
                  value: '${_recommendedItems.length}',
                  subtitle: 'editable line items',
                  highlight: AppPalette.infoBlue,
                  icon: Icons.list_alt_rounded,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: MetricCard(
                  label: 'Estimated Total',
                  value: '\$${_total.toStringAsFixed(0)}',
                  subtitle: 'includes tax + delivery',
                  highlight: AppPalette.primary,
                  icon: Icons.attach_money_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEditableItems(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Editable Items',
            subtitle: 'Adjust quantities before generating order',
            icon: Icons.edit_note_rounded,
          ),
          ..._recommendedItems.map(
            (OrderLineItem item) => Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: const Color(0xFFF8FBF9),
                border: Border.all(color: const Color(0xFFE2ECE7)),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item.name,
                          style: Theme.of(context).textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '\$${item.pricePerUnit.toStringAsFixed(2)} per ${item.unit}',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _updateQuantity(
                      item.name,
                      (_quantities[item.name] ?? item.quantity) - 1,
                    ),
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  SizedBox(
                    width: 38,
                    child: Text(
                      (_quantities[item.name] ?? item.quantity).toStringAsFixed(
                        0,
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _updateQuantity(
                      item.name,
                      (_quantities[item.name] ?? item.quantity) + 1,
                    ),
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                  SizedBox(
                    width: 26,
                    child: Text(
                      item.unit,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdown(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Price Breakdown',
            subtitle: 'Clear cost visibility before sending',
            icon: Icons.calculate_outlined,
          ),
          _priceRow(context, 'Subtotal', _subtotal),
          const SizedBox(height: AppSpacing.xs),
          _priceRow(context, 'Delivery fee', _deliveryFee),
          const SizedBox(height: AppSpacing.xs),
          _priceRow(context, 'Tax (8%)', _tax),
          const Divider(height: AppSpacing.md),
          _priceRow(context, 'Total', _total, emphasize: true),
        ],
      ),
    );
  }

  Widget _priceRow(
    BuildContext context,
    String label,
    double value, {
    bool emphasize = false,
  }) {
    final TextStyle? style = emphasize
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '\$${value.toStringAsFixed(2)}',
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildPrimaryCtas(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Actions',
            subtitle: 'Generate and send supplier order',
            icon: Icons.flash_on_rounded,
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _generateOrder,
              icon: const Icon(Icons.auto_fix_high_rounded),
              label: const Text('Generate Order'),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showWhatsAppPreview,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppPalette.whatsapp,
              ),
              icon: const Icon(Icons.chat_rounded),
              label: const Text('Send via WhatsApp'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTimeline(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Order History Timeline',
            subtitle: 'Track draft, sent, confirmed, delivered',
            icon: Icons.timeline_rounded,
          ),
          ..._history.asMap().entries.map((
            MapEntry<int, OrderHistoryEntry> entry,
          ) {
            final bool isLast = entry.key == _history.length - 1;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 30,
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: orderStatusColor(entry.value.status),
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (!isLast)
                        Container(
                          width: 2,
                          height: 64,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: const Color(0xFFD9E3E7),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: const Color(0xFFF8FBF9),
                      border: Border.all(color: const Color(0xFFE3ECE8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                entry.value.supplier,
                                style: Theme.of(context).textTheme.titleSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            StatusChip(
                              label: entry.value.status.label,
                              color: orderStatusColor(entry.value.status),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${entry.value.date.day}/${entry.value.date.month}/${entry.value.date.year}',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Estimated \$${entry.value.total.toStringAsFixed(0)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
