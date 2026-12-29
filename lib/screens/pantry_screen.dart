import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key});

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  static const _storageKey = 'foodbudget_pantry_ingredients_v1';
  static const Map<String, String> _options = {
    'Овсяные хлопья': 'Крупы и бакалея',
    'Банан': 'Фрукты и овощи',
    'Молоко': 'Молочные продукты',
    'Яйца': 'Молочные продукты',
    'Помидор': 'Фрукты и овощи',
    'Творог': 'Молочные продукты',
    'Яблоко': 'Фрукты и овощи',
    'Гречка': 'Крупы и бакалея',
    'Куриное филе': 'Мясо и птица',
    'Фарш свинина-говядина': 'Мясо и птица',
    'Говядина (шейка)': 'Мясо и птица',
    'Свинина': 'Мясо и птица',
    'Рис': 'Крупы и бакалея',
    'Морковь': 'Фрукты и овощи',
    'Лук': 'Фрукты и овощи',
    'Макароны': 'Крупы и бакалея',
    'Картофель': 'Фрукты и овощи',
    'Вода': 'Прочее',
    'Мука': 'Крупы и бакалея',
    'Шампиньоны': 'Фрукты и овощи',
    'Чечевица': 'Крупы и бакалея',
    'Фасоль': 'Крупы и бакалея',
  };

  final Set<String> _available = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _available.addAll(prefs.getStringList(_storageKey) ?? const []);
      _loaded = true;
    });
  }

  Future<void> _toggle(String name, bool value) async {
    setState(() {
      if (value) {
        _available.add(name);
      } else {
        _available.remove(name);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, _available.toList());
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<String>>{};
    for (final entry in _options.entries) {
      groups.putIfAbsent(entry.value, () => []).add(entry.key);
    }

    return Scaffold(
      backgroundColor: paperWhite,
      appBar: AppBar(title: const Text('Домашние запасы')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(17, 10, 17, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [vermilion, lacquerRed, Color(0xFF5C1720)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: antiqueGold, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Что уже есть дома?', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 7),
                      const Text('Отметь продукты, которые уже есть в достаточном количестве. Они не попадут в список покупок.', style: TextStyle(color: Color(0xFFEAD8C0), height: 1.4)),
                      const SizedBox(height: 12),
                      Text('Отмечено: ${_available.length}', style: const TextStyle(color: antiqueGold, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (final group in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: Text(group.key, style: const TextStyle(color: lacquerRed, fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                  ...group.value.map((name) => Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFCF5),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: const Color(0xFFE3D5BC)),
                    ),
                    child: CheckboxListTile(
                      value: _available.contains(name),
                      activeColor: lacquerRed,
                      title: Text(name, style: const TextStyle(color: inkBlack, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Есть дома'),
                      onChanged: (value) => _toggle(name, value ?? false),
                    ),
                  )),
                ],
              ],
            ),
    );
  }
}
