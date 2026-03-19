import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../models/inventory_item_record.dart';
import '../repositories/inventory_repository.dart';
import '../widgets/mvp_widgets.dart';

class InventoryFormScreen extends StatefulWidget {
  const InventoryFormScreen({super.key, this.item});

  final InventoryItemRecord? item;

  @override
  State<InventoryFormScreen> createState() => _InventoryFormScreenState();
}

class _InventoryFormScreenState extends State<InventoryFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  static const List<String> _categories = <String>[
    'Dairy',
    'Coffee Beans',
    'Bakery',
    'Syrups',
    'Fruits',
    'Packaging',
    'Ingredients',
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _quantityController;
  late final TextEditingController _unitController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _usageController;
  late final TextEditingController _unitCostController;
  late final TextEditingController _supplierController;

  late DateTime _expiryDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final InventoryItemRecord? item = widget.item;

    _nameController = TextEditingController(text: item?.name ?? '');
    _categoryController = TextEditingController(
      text: _normalizeCategory(item?.category ?? 'Dairy'),
    );
    _quantityController = TextEditingController(
      text: item == null ? '' : item.quantity.toStringAsFixed(1),
    );
    _unitController = TextEditingController(text: item?.unit ?? 'L');
    _thresholdController = TextEditingController(
      text: item == null ? '8' : item.lowStockThreshold.toStringAsFixed(1),
    );
    _usageController = TextEditingController(
      text: item == null ? '2' : item.dailyUsage.toStringAsFixed(1),
    );
    _unitCostController = TextEditingController(
      text: item == null ? '1.5' : item.unitCost.toStringAsFixed(2),
    );
    _supplierController = TextEditingController(
      text: item?.supplier ?? 'Default Supplier',
    );
    _expiryDate =
        item?.expiryDate ?? DateTime.now().add(const Duration(days: 7));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _thresholdController.dispose();
    _usageController.dispose();
    _unitCostController.dispose();
    _supplierController.dispose();
    super.dispose();
  }

  bool get _editing => widget.item != null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final User? user = context.read<User?>();
    if (user == null) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final InventoryItemRecord base =
          widget.item ??
          InventoryItemRecord(
            id: '',
            uid: user.uid,
            name: '',
            category: '',
            quantity: 0,
            unit: '',
            lowStockThreshold: 0,
            dailyUsage: 0,
            unitCost: 0,
            supplier: '',
            expiryDate: _expiryDate,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

      final InventoryItemRecord next = base.copyWith(
        uid: user.uid,
        name: _nameController.text.trim(),
        category: _categoryController.text.trim(),
        quantity: double.parse(_quantityController.text.trim()),
        unit: _unitController.text.trim(),
        lowStockThreshold: double.parse(_thresholdController.text.trim()),
        dailyUsage: double.parse(_usageController.text.trim()),
        unitCost: double.parse(_unitCostController.text.trim()),
        supplier: _supplierController.text.trim(),
        expiryDate: _expiryDate,
        updatedAt: DateTime.now(),
      );

      if (_editing) {
        await context.read<InventoryRepository>().updateItem(next);
      } else {
        await context.read<InventoryRepository>().createItem(next);
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Future<void> _pickExpiryDate() async {
    final DateTime? selected = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      initialDate: _expiryDate,
    );

    if (selected != null) {
      setState(() {
        _expiryDate = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Edit Inventory Item' : 'Add Inventory Item'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: <Widget>[
            MvpCard(
              margin: EdgeInsets.zero,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SectionTitle(
                      title: _editing
                          ? 'Update Inventory'
                          : 'Create Inventory Record',
                      subtitle:
                          'Keep stock data accurate for better AI recommendations',
                      icon: Icons.edit_note_rounded,
                    ),
                    _field(
                      controller: _nameController,
                      label: 'Item Name',
                      icon: Icons.inventory_2_outlined,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: _categories.contains(_categoryController.text)
                          ? _categoryController.text
                          : _categories.first,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: _categories.map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(
                            category,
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
                          _categoryController.text = value;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _field(
                            controller: _quantityController,
                            label: 'Quantity',
                            icon: Icons.scale_outlined,
                            number: true,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _field(
                            controller: _unitController,
                            label: 'Unit',
                            icon: Icons.straighten_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _field(
                            controller: _thresholdController,
                            label: 'Low Stock Threshold',
                            icon: Icons.low_priority_rounded,
                            number: true,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _field(
                            controller: _usageController,
                            label: 'Daily Usage',
                            icon: Icons.trending_down_rounded,
                            number: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _field(
                            controller: _unitCostController,
                            label: 'Unit Cost',
                            icon: Icons.attach_money_rounded,
                            number: true,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _field(
                            controller: _supplierController,
                            label: 'Supplier',
                            icon: Icons.storefront_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: _pickExpiryDate,
                      icon: const Icon(Icons.event_rounded),
                      label: Text(
                        'Expiry: ${_expiryDate.day}/${_expiryDate.month}/${_expiryDate.year}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(_saving ? 'Saving...' : 'Save Item'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool number = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: (String? value) {
        if (value == null || value.trim().isEmpty) {
          return 'Required';
        }
        if (number && double.tryParse(value.trim()) == null) {
          return 'Invalid number';
        }
        return null;
      },
    );
  }

  String _normalizeCategory(String raw) {
    final String value = raw.trim();
    final String key = value.toLowerCase();
    if (key.isEmpty) {
      return 'Ingredients';
    }
    if (key.contains('milk') || key.contains('dairy')) {
      return 'Dairy';
    }
    if (key.contains('bean') || key.contains('coffee')) {
      return 'Coffee Beans';
    }
    if (key.contains('pastr') || key.contains('bakery') || key.contains('bread')) {
      return 'Bakery';
    }
    if (key.contains('syrup')) {
      return 'Syrups';
    }
    if (key.contains('fruit')) {
      return 'Fruits';
    }
    if (key.contains('pack') || key.contains('cup') || key.contains('lid')) {
      return 'Packaging';
    }
    if (_categories.contains(value)) {
      return value;
    }
    return 'Ingredients';
  }
}
