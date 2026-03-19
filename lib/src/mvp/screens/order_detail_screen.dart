import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../models/supplier_order.dart';
import '../repositories/order_repository.dart';
import '../widgets/mvp_widgets.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _updatingStatus = false;
  bool _savingItems = false;
  String _editorOrderId = '';
  final Map<String, TextEditingController> _quantityControllers =
      <String, TextEditingController>{};
  final Map<String, String> _unitSelections = <String, String>{};

  @override
  void dispose() {
    for (final TextEditingController controller in _quantityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _updateStatus(String status) async {
    setState(() {
      _updatingStatus = true;
    });

    try {
      await context.read<OrderRepository>().updateOrderStatus(
        orderId: widget.orderId,
        status: status,
      );
      if (!mounted) {
        return;
      }
      setState(() {});
    } finally {
      if (mounted) {
        setState(() {
          _updatingStatus = false;
        });
      }
    }
  }

  void _ensureEditors(SupplierOrder order) {
    if (_editorOrderId == order.id && _quantityControllers.isNotEmpty) {
      return;
    }
    for (final TextEditingController controller in _quantityControllers.values) {
      controller.dispose();
    }
    _quantityControllers.clear();
    _unitSelections.clear();
    _editorOrderId = order.id;

    for (final OrderLineItem item in order.items) {
      _quantityControllers[item.itemId] = TextEditingController(
        text: item.formattedQuantity,
      );
      _unitSelections[item.itemId] = item.unit;
    }
  }

  Future<void> _saveItemEdits(SupplierOrder order) async {
    if (_savingItems) {
      return;
    }
    setState(() {
      _savingItems = true;
    });

    try {
      final List<OrderLineItem> updatedItems = order.items.map((
        OrderLineItem item,
      ) {
        final String raw = (_quantityControllers[item.itemId]?.text ?? '')
            .replaceAll(',', '.')
            .trim();
        final double parsed = double.tryParse(raw) ?? item.quantity;
        final double safeQuantity = parsed <= 0 ? item.quantity : parsed;
        final String selectedUnit = _unitSelections[item.itemId] ?? item.unit;

        return OrderLineItem(
          itemId: item.itemId,
          name: item.name,
          quantity: safeQuantity,
          unit: selectedUnit,
          unitCost: item.unitCost,
        );
      }).toList();

      await context.read<OrderRepository>().updateOrderItems(
        orderId: order.id,
        items: updatedItems,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order items updated.')),
      );
      setState(() {});
    } finally {
      if (mounted) {
        setState(() {
          _savingItems = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: FutureBuilder<SupplierOrder?>(
        future: context.read<OrderRepository>().getOrderById(widget.orderId),
        builder: (BuildContext context, AsyncSnapshot<SupplierOrder?> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const StateView(
              icon: Icons.error_outline_rounded,
              title: 'Unable to load order',
              message: 'Please try again later.',
            );
          }

          final SupplierOrder? order = snapshot.data;
          if (order == null) {
            return const StateView(
              icon: Icons.receipt_long_outlined,
              title: 'Order not found',
              message: 'This order may have been removed.',
            );
          }
          _ensureEditors(order);

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: <Widget>[
              MvpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionTitle(
                      title: 'Order Summary',
                      subtitle: 'Generated supplier order draft from forecast',
                      icon: Icons.description_outlined,
                    ),
                    _row('Supplier', order.supplierName),
                    _row('Status', order.status),
                    _row(
                      'Created',
                      '${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}',
                    ),
                    _row(
                      'Total Cost',
                      '\$${order.totalCost.toStringAsFixed(2)}',
                    ),
                    if (order.sourceForecastId.isNotEmpty)
                      _row('Forecast Ref', order.sourceForecastId),
                  ],
                ),
              ),
              MvpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionTitle(
                      title: 'Line Items',
                      subtitle:
                          'Order quantities generated from inventory data',
                      icon: Icons.list_alt_rounded,
                    ),
                    ...order.items.map((OrderLineItem item) {
                      final TextEditingController quantityController =
                          _quantityControllers.putIfAbsent(
                            item.itemId,
                            () => TextEditingController(
                              text: item.formattedQuantity,
                            ),
                          );
                      final String selectedUnit =
                          _unitSelections[item.itemId] ?? item.unit;
                      final List<String> unitOptions = _unitOptionsFor(
                        item.name,
                        selectedUnit,
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppPalette.surfaceMuted,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppPalette.neutral300),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      style: Theme.of(context).textTheme.titleSmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    '\$${item.totalCost.toStringAsFixed(2)}',
                                    style: Theme.of(context).textTheme.labelSmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: TextField(
                                      controller: quantityController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      decoration: const InputDecoration(
                                        labelText: 'Qty',
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      initialValue: selectedUnit,
                                      isExpanded: true,
                                      decoration: const InputDecoration(
                                        labelText: 'Unit',
                                        isDense: true,
                                      ),
                                      items: unitOptions.map((String unit) {
                                        return DropdownMenuItem<String>(
                                          value: unit,
                                          child: Text(
                                            unit,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (String? value) {
                                        if (value == null) {
                                          return;
                                        }
                                        setState(() {
                                          _unitSelections[item.itemId] = value;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _savingItems ? null : () => _saveItemEdits(order),
                        icon: _savingItems
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(_savingItems ? 'Saving...' : 'Save Items'),
                      ),
                    ),
                  ],
                ),
              ),
              MvpCard(
                margin: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionTitle(
                      title: 'Order Actions',
                      subtitle: 'Update status for supplier communication',
                      icon: Icons.task_alt_rounded,
                    ),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: <Widget>[
                        _statusButton('Draft'),
                        _statusButton('Sent'),
                        _statusButton('Confirmed'),
                      ],
                    ),
                    if (_updatingStatus) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      const LinearProgressIndicator(minHeight: 2),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusButton(String status) {
    return OutlinedButton(
      onPressed: _updatingStatus ? null : () => _updateStatus(status),
      child: Text(status),
    );
  }

  List<String> _unitOptionsFor(String itemName, String currentUnit) {
    final String name = itemName.toLowerCase();
    List<String> defaults = <String>[
      'pcs',
      'pack',
      'box',
    ];
    if (name.contains('milk') ||
        name.contains('water') ||
        name.contains('syrup') ||
        name.contains('juice')) {
      defaults = <String>['L', 'ml', 'pcs', 'pack', 'box'];
    } else if (name.contains('bean') ||
        name.contains('flour') ||
        name.contains('sugar') ||
        name.contains('fruit')) {
      defaults = <String>['kg', 'g', 'pcs', 'pack', 'box'];
    }

    final LinkedHashSet<String> set = LinkedHashSet<String>.from(<String>[
      currentUnit.trim().isEmpty ? 'pcs' : currentUnit,
      ...defaults,
    ]);
    return set.toList();
  }
}
