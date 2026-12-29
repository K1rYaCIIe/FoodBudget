import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/meal_generator.dart';
import '../theme/app_theme.dart';

class ShoppingScreen extends StatefulWidget {
  final MealPlan plan;

  const ShoppingScreen({super.key, required this.plan});

  @override
  State<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  static const String _storageKey = 'foodbudget_shopping_state_v1';
  static const String _pantryKey = 'foodbudget_pantry_ingredients_v1';
  final Set<String> _pantryItems = {};
  final Set<String> purchased = {};
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadPurchasedItems();
  }

  String get _planSignature {
    final entries = shoppingItems.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return jsonEncode({
      'peopleCount': widget.plan.peopleCount,
      'items': entries.map((entry) => {
        'key': entry.key,
        'amount': (entry.value['amount'] as double).toStringAsFixed(3),
      }).toList(),
    });
  }

  Future<void> _loadPurchasedItems() async {
    final prefs = await SharedPreferences.getInstance();
    _pantryItems
      ..clear()
      ..addAll(prefs.getStringList(_pantryKey) ?? const []);
    final raw = prefs.getString(_storageKey);
    if (!mounted) return;

    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        if (data['signature'] == _planSignature) {
          final savedItems = (data['purchased'] as List<dynamic>? ?? [])
              .whereType<String>();
          purchased.addAll(savedItems);
        }
      } catch (_) {
        // Повреждённые или устаревшие данные не мешают открыть список.
        purchased.clear();
      }
    }

    setState(() => _isLoaded = true);
  }

  Future<void> _savePurchasedItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode({
      'signature': _planSignature,
      'purchased': purchased.toList(),
    }));
  }

  Map<String, Map<String, dynamic>> get shoppingItems {
    final Map<String, Map<String, dynamic>> result = {};

    for (final day in widget.plan.days) {
      for (final recipe in day.meals) {
        for (final ingredient in recipe.ingredients) {
          final key = '${ingredient.name}_${ingredient.unit}';
          if (_pantryItems.contains(ingredient.name)) continue;
          if (!result.containsKey(key)) {
            result[key] = {
              'name': ingredient.name,
              'amount': 0.0,
              'unit': ingredient.unit,
            };
          }
          result[key]!['amount'] =
              (result[key]!['amount'] as double) +
              ingredient.amount * widget.plan.peopleCount;
        }
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final items = shoppingItems.values.toList()
      ..sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
    final total = items.length;
    final bought = purchased.length;
    final progress = total == 0 ? 0.0 : bought / total;

    return Scaffold(
      backgroundColor: paperWhite,
      appBar: AppBar(
        title: const Text('Список покупок'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          _buildSummary(total, bought, progress),
          const SizedBox(height: 25),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: lacquerRed,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: antiqueGold, width: 1.2),
                ),
                child: const Icon(Icons.shopping_basket_outlined,
                    color: paperWhite, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Запасы павильона',
                        style: TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w700)),
                    Text(
                      'Покупки с учётом домашних запасов',
                      style: TextStyle(color: inkBlack.withOpacity(0.55), fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text('$bought/$total',
                  style: const TextStyle(
                      color: lacquerRed, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 13),
          if (items.isEmpty)
            _buildEmptyState()
          else
            ...items.map((item) => _buildItem(item)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: parchment.withOpacity(0.65),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: antiqueGold.withOpacity(0.55)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: lacquerRed, size: 18),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Список рассчитан на ${widget.plan.peopleCount} чел. Продукты, отмеченные в домашних запасах, исключены.',
                    style: TextStyle(
                        color: inkBlack.withOpacity(0.7), fontSize: 12, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(int total, int bought, double progress) {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [vermilion, lacquerRed, Color(0xFF5C1720)],
        ),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: antiqueGold, width: 1.3),
        boxShadow: [
          BoxShadow(color: lacquerRed.withOpacity(0.13), blurRadius: 14, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Покупки на неделю',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
              ),
              Icon(Icons.shopping_bag_outlined,
                  color: antiqueGold.withOpacity(0.8), size: 31),
            ],
          ),
          const SizedBox(height: 7),
          Text('$total различных продуктов',
              style: const TextStyle(color: Color(0xFFEAD8C0), fontSize: 13)),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(antiqueGold),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Куплено: $bought из $total',
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              Text('${(progress * 100).round()}%',
                  style: const TextStyle(color: antiqueGold, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItem(Map<String, dynamic> item) {
    final name = item['name'] as String;
    final amount = item['amount'] as double;
    final unit = item['unit'] as String;
    final key = '${name}_$unit';
    final isPurchased = purchased.contains(key);

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPurchased ? antiqueGold : const Color(0xFFE3D5BC),
          width: isPurchased ? 1.4 : 1,
        ),
      ),
      child: CheckboxListTile(
        value: isPurchased,
        activeColor: lacquerRed,
        checkColor: paperWhite,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        onChanged: _isLoaded ? (value) {
          setState(() {
            if (value == true) {
              purchased.add(key);
            } else {
              purchased.remove(key);
            }
          });
          _savePurchasedItems();
        } : null,
        title: Text(
          name,
          style: TextStyle(
            color: inkBlack,
            fontWeight: FontWeight.w600,
            decoration: isPurchased ? TextDecoration.lineThrough : null,
            decorationColor: lacquerRed,
          ),
        ),
        subtitle: Text(
          '${amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 1)} $unit',
          style: TextStyle(color: isPurchased ? bambooGreen : inkBlack.withOpacity(0.58)),
        ),
        secondary: Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            color: parchment.withOpacity(0.8),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(Icons.spa_outlined, color: lacquerRed.withOpacity(0.85), size: 19),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3D5BC)),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_outlined, color: lacquerRed, size: 34),
          SizedBox(height: 10),
          Text('Список пока пуст', style: TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
