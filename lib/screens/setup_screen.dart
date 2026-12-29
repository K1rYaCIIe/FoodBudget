import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_preferences.dart';
import '../theme/app_theme.dart';
import 'pantry_screen.dart';

class SetupScreen extends StatefulWidget {
  final ValueChanged<UserPreferences> onGenerate;

  const SetupScreen({super.key, required this.onGenerate});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final budgetController = TextEditingController(text: '3500');
  final Set<String> selectedDislikedIngredients = {};

  int peopleCount = 1;
  final Set<String> selectedAllergens = {};
  final Set<String> selectedTags = {};
  bool _preferencesLoaded = false;

  static const _budgetKey = 'foodbudget_weekly_budget';
  static const _peopleKey = 'foodbudget_people_count';
  static const _allergensKey = 'foodbudget_excluded_allergens';
  static const _tagsKey = 'foodbudget_preferred_tags';
  static const _dislikedKey = 'foodbudget_disliked_ingredients';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      budgetController.text = prefs.getString(_budgetKey) ?? '3500';
      peopleCount = (prefs.getInt(_peopleKey) ?? 1).clamp(1, 10) as int;
      selectedAllergens
        ..clear()
        ..addAll(prefs.getStringList(_allergensKey) ?? const []);
      selectedTags
        ..clear()
        ..addAll(prefs.getStringList(_tagsKey) ?? const []);
      selectedDislikedIngredients
        ..clear()
        ..addAll(prefs.getStringList(_dislikedKey) ?? const []);
      _preferencesLoaded = true;
    });
  }

  Future<void> _savePreferences() async {
    if (!_preferencesLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_budgetKey, budgetController.text),
      prefs.setInt(_peopleKey, peopleCount),
      prefs.setStringList(_allergensKey, selectedAllergens.toList()),
      prefs.setStringList(_tagsKey, selectedTags.toList()),
      prefs.setStringList(_dislikedKey, selectedDislikedIngredients.toList()),
    ]);
  }

  final Map<String, String> allergens = {
    'milk': 'Молочные продукты',
    'eggs': 'Яйца',
    'gluten': 'Глютен',
    'peanuts': 'Арахис',
  };

  final Map<String, String> tags = {
    'vegetarian': 'Вегетарианское',
    'vegan': 'Веганское',
    'high_protein': 'Больше белка',
    'budget': 'Недорогие блюда',
  };

  // Только ингредиенты, которые действительно присутствуют в recipes.json.
  // Пользователь выбирает их из списка, поэтому нельзя ввести неизвестное слово.
  final Map<String, String> dislikedOptions = {
    'лук': 'Лук',
    'молоко': 'Молоко',
    'банан': 'Банан',
    'яйца': 'Яйца',
    'помидор': 'Помидор',
    'творог': 'Творог',
    'яблоко': 'Яблоко',
    'гречка': 'Гречка',
    'куриное филе': 'Куриное филе',
    'фарш свинина-говядина': 'Фарш свинина-говядина',
    'говядина': 'Говядина (шейка)',
    'свинина': 'Свинина',
    'рис': 'Рис',
    'морковь': 'Морковь',
    'макароны': 'Макароны',
    'картофель': 'Картофель',
    'овсяные хлопья': 'Овсяные хлопья',
    'вода': 'Вода',
    'мука': 'Мука',
    'шампиньоны': 'Шампиньоны',
    'чечевица': 'Чечевица',
    'фасоль': 'Фасоль',
  };

  @override
  void dispose() {
    budgetController.dispose();
    super.dispose();
  }

  void generateMenu() {
    final budget = double.tryParse(budgetController.text.replaceAll(',', '.'));

    if (budget == null || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите корректный бюджет')),
      );
      return;
    }

    _savePreferences();
    final disliked = selectedDislikedIngredients.toList();

    widget.onGenerate(
      UserPreferences(
        weeklyBudget: budget,
        peopleCount: peopleCount,
        excludedAllergens: selectedAllergens.toList(),
        dislikedIngredients: disliked,
        preferredTags: selectedTags.toList(),
      ),
    );
  }

  Widget sectionHeading(String number, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 27,
            height: 27,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: lacquerRed,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: antiqueGold, width: 1),
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: parchment,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: inkBlack,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: inkBlack.withValues(alpha: 0.58),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget optionChips({
    required Map<String, String> options,
    required Set<String> selected,
    required IconData icon,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 9,
      children: options.entries.map((entry) {
        final active = selected.contains(entry.key);
        return FilterChip(
          avatar: Icon(
            active ? Icons.check_circle : icon,
            size: 16,
            color: active ? parchment : antiqueGold,
          ),
          label: Text(entry.value),
          selected: active,
          showCheckmark: false,
          onSelected: (value) {
            setState(() {
              if (value) {
                selected.add(entry.key);
              } else {
                selected.remove(entry.key);
              }
              _savePreferences();
            });
          },
          labelStyle: TextStyle(
            color: active ? Colors.white : inkBlack,
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
          backgroundColor: const Color(0xFFFFFCF5),
          selectedColor: lacquerRed,
          side: BorderSide(
            color: active ? antiqueGold : const Color(0xFFDCCBAE),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        );
      }).toList(),
    );
  }

  Widget dislikedIngredientChips() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCCBAE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Выбери продукты, которые нужно исключить:',
            style: TextStyle(
              color: inkBlack.withValues(alpha: 0.65),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: dislikedOptions.entries.map((entry) {
              final active = selectedDislikedIngredients.contains(entry.key);
              return FilterChip(
                label: Text(entry.value),
                selected: active,
                showCheckmark: false,
                avatar: Icon(
                  active ? Icons.block_rounded : Icons.add_circle_outline,
                  size: 15,
                  color: active ? Colors.white : lacquerRed,
                ),
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      selectedDislikedIngredients.add(entry.key);
                    } else {
                      selectedDislikedIngredients.remove(entry.key);
                    }
                    _savePreferences();
                  });
                },
                labelStyle: TextStyle(
                  color: active ? Colors.white : inkBlack,
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
                backgroundColor: paperWhite,
                selectedColor: lacquerRed,
                side: BorderSide(
                  color: active ? antiqueGold : const Color(0xFFDCCBAE),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }).toList(),
          ),
          if (selectedDislikedIngredients.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Исключено: ${selectedDislikedIngredients.length}',
              style: const TextStyle(
                color: lacquerRed,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  InputDecoration fieldDecoration({
    required String hint,
    required IconData icon,
    String? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      suffixText: suffix,
      prefixIcon: Icon(icon, color: lacquerRed),
      filled: true,
      fillColor: const Color(0xFFFFFCF5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCCBAE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCCBAE)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: lacquerRed, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paperWhite,
      appBar: AppBar(
        title: const Text('Настройка питания'),
        actions: [
          IconButton(
            tooltip: 'Домашние запасы',
            icon: const Icon(Icons.kitchen_outlined, color: lacquerRed),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PantryScreen()),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(17, 7, 17, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PavilionBanner(),
            sectionHeading(
              '01',
              'Недельный бюджет',
              'Определи сумму, которую готов потратить на продукты.',
            ),
            TextField(
              controller: budgetController,
              onChanged: (_) => _savePreferences(),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: fieldDecoration(
                hint: 'Например, 3500',
                icon: Icons.account_balance_wallet_outlined,
                suffix: '₽',
              ),
            ),
            sectionHeading(
              '02',
              'Количество человек',
              'Для скольких человек составить рацион?',
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFCF5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFDCCBAE)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: peopleCount > 1
                        ? () {
                            setState(() => peopleCount--);
                            _savePreferences();
                          }
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                    color: lacquerRed,
                  ),
                  SizedBox(
                    width: 35,
                    child: Text(
                      '$peopleCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: inkBlack,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: peopleCount < 10
                        ? () {
                            setState(() => peopleCount++);
                            _savePreferences();
                          }
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                    color: lacquerRed,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    peopleCount == 1 ? 'человек' : 'человека',
                    style: TextStyle(
                      color: inkBlack.withValues(alpha: 0.65),
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.groups_2_outlined, color: antiqueGold),
                ],
              ),
            ),
            sectionHeading(
              '03',
              'Предпочтения',
              'Выбери то, что подходит твоему рациону.',
            ),
            optionChips(
              options: tags,
              selected: selectedTags,
              icon: Icons.restaurant_outlined,
            ),
            const SizedBox(height: 7),
            const Padding(
              padding: EdgeInsets.only(left: 2),
              child: Text(
                'Вегетарианское: без мяса и рыбы, яйца и молочные продукты разрешены. Веганское: без продуктов животного происхождения.',
                style: TextStyle(fontSize: 11, height: 1.35, color: inkBlack),
              ),
            ),
            sectionHeading(
              '04',
              'Аллергии',
              'Исключим блюда с выбранными аллергенами.',
            ),
            optionChips(
              options: allergens,
              selected: selectedAllergens,
              icon: Icons.shield_outlined,
            ),
            sectionHeading(
              '05',
              'Нелюбимые продукты',
              'Укажи ингредиенты, которые не хочешь видеть в меню.',
            ),
            dislikedIngredientChips(),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 57,
              child: ElevatedButton.icon(
                onPressed: generateMenu,
                icon: const Icon(Icons.auto_awesome),
                label: const Text(
                  'Составить рацион на неделю',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: lacquerRed,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shadowColor: lacquerRed.withValues(alpha: 0.25),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: antiqueGold, width: 1),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 13),
            Center(
              child: Text(
                'Цены являются ориентировочными',
                style: TextStyle(
                  color: inkBlack.withValues(alpha: 0.52),
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PavilionBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8F2029), Color(0xFF54151D)],
        ),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: antiqueGold, width: 1),
        boxShadow: [
          BoxShadow(
            color: lacquerRed.withValues(alpha: 0.16),
            blurRadius: 13,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: -4,
            child: Icon(
              Icons.filter_drama_outlined,
              size: 75,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.restaurant_menu, color: antiqueGold, size: 19),
                  SizedBox(width: 8),
                  Text(
                    'FOOD · BALANCE · HARMONY',
                    style: TextStyle(
                      color: Color(0xFFE7C98F),
                      fontSize: 9,
                      letterSpacing: 1.7,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Питайся с умом,\nтрать разумно.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Настрой свой рацион, а мы составим меню на неделю.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
