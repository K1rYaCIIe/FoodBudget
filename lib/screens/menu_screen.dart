import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../services/meal_generator.dart';
import '../models/recipe.dart';
import 'recipe_screen.dart';
import 'shopping_screen.dart';

class MenuScreen extends StatefulWidget {
  final MealPlan plan;

  const MenuScreen({super.key, required this.plan});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late List<MealDay> days;
  late double totalPrice;

  @override
  void initState() {
    super.initState();
    days = List.from(widget.plan.days);
    totalPrice = widget.plan.totalPrice;
  }

  Recipe getMeal(MealDay day, String category) {
    switch (category) {
      case 'breakfast':
        return day.breakfast;
      case 'lunch':
        return day.lunch;
      default:
        return day.dinner;
    }
  }

  void updateMeal(int dayIndex, String category, Recipe newRecipe) {
    final oldRecipe = getMeal(days[dayIndex], category);
    final difference =
        (newRecipe.price - oldRecipe.price) * widget.plan.peopleCount;

    if (totalPrice + difference > widget.plan.budget) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Замена превышает недельный бюджет.')),
      );
      return;
    }

    setState(() {
      final oldDay = days[dayIndex];
      days[dayIndex] = MealDay(
        day: oldDay.day,
        breakfast: category == 'breakfast' ? newRecipe : oldDay.breakfast,
        lunch: category == 'lunch' ? newRecipe : oldDay.lunch,
        dinner: category == 'dinner' ? newRecipe : oldDay.dinner,
      );
      totalPrice += difference;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Блюдо успешно заменено')),
    );
  }

  void showReplacement(int dayIndex, String category) {
    final current = getMeal(days[dayIndex], category);
    final usedInDay = days[dayIndex].meals
        .map((meal) => meal.id)
        .where((id) => id != current.id)
        .toSet();

    final alternatives = widget.plan.availableRecipes
        .where(
          (recipe) =>
              recipe.category == category &&
              recipe.id != current.id &&
              !usedInDay.contains(recipe.id),
        )
        .toList()
      ..sort((a, b) => a.price.compareTo(b.price));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: paperWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: antiqueGold.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Выберите другое блюдо',
                  style: TextStyle(
                    color: inkBlack,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Сейчас в меню: ${current.name}',
                  style: TextStyle(color: inkBlack.withValues(alpha: 0.62)),
                ),
                const SizedBox(height: 14),
                if (alternatives.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Других подходящих блюд пока нет.'),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: alternatives.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final recipe = alternatives[index];
                        final newTotal = totalPrice +
                            (recipe.price - current.price) *
                                widget.plan.peopleCount;
                        final exceedsBudget = newTotal > widget.plan.budget;

                        return Material(
                          color: const Color(0xFFFFFCF5),
                          borderRadius: BorderRadius.circular(15),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 3,
                            ),
                            title: Text(
                              recipe.name,
                              style: const TextStyle(
                                color: inkBlack,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${recipe.price.toStringAsFixed(0)} ₽ за порцию'
                              '${exceedsBudget ? ' · Выше бюджета' : ''}',
                              style: TextStyle(
                                color: exceedsBudget
                                    ? lacquerRed
                                    : inkBlack.withValues(alpha: 0.58),
                              ),
                            ),
                            trailing: Icon(
                              exceedsBudget
                                  ? Icons.lock_outline
                                  : Icons.swap_horiz_rounded,
                              color: exceedsBudget
                                  ? lacquerRed
                                  : bambooGreen,
                            ),
                            enabled: !exceedsBudget,
                            onTap: exceedsBudget
                                ? null
                                : () {
                                    Navigator.pop(sheetContext);
                                    updateMeal(dayIndex, category, recipe);
                                  },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void openRecipe(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeScreen(
          recipe: recipe,
          peopleCount: widget.plan.peopleCount,
        ),
      ),
    );
  }

  Widget mealRow(
    int dayIndex,
    String label,
    String symbol,
    String category,
    Recipe recipe,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: parchment,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(symbol, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => openRecipe(recipe),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        color: bambooGreen,
                        fontSize: 9,
                        letterSpacing: 1.15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      recipe.name,
                      style: const TextStyle(
                        color: inkBlack,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            '${recipe.price.toStringAsFixed(0)} ₽',
            style: const TextStyle(
              color: lacquerRed,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Заменить блюдо',
            icon: const Icon(
              Icons.swap_horiz_rounded,
              color: antiqueGold,
              size: 22,
            ),
            onPressed: () => showReplacement(dayIndex, category),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.plan.budget - totalPrice;
    final progress =
        (totalPrice / widget.plan.budget).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      backgroundColor: paperWhite,
      appBar: AppBar(
        title: const Text('Мой рацион'),
        actions: [
          IconButton(
            tooltip: 'Список покупок',
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () {
              final updatedPlan = MealPlan(
                days: days,
                totalPrice: totalPrice,
                budget: widget.plan.budget,
                peopleCount: widget.plan.peopleCount,
                availableRecipes: widget.plan.availableRecipes,
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShoppingScreen(plan: updatedPlan),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _WuxiaHero(
            budget: widget.plan.budget,
            total: totalPrice,
            remaining: remaining,
            peopleCount: widget.plan.peopleCount,
            progress: progress,
          ),
          const SizedBox(height: 25),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ПЛАН НА НЕДЕЛЮ',
                    style: TextStyle(
                      color: bambooGreen,
                      fontSize: 10,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Твой рацион',
                    style: TextStyle(
                      color: inkBlack,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: parchment,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${days.length} дней',
                  style: const TextStyle(
                    color: lacquerRed,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ...days.asMap().entries.map((entry) {
            final index = entry.key;
            final day = entry.value;
            return _DayScroll(
              dayName: day.day,
              dayPrice: day.totalPrice,
              child: Column(
                children: [
                  mealRow(
                    index,
                    'Завтрак',
                    '🌅',
                    'breakfast',
                    day.breakfast,
                  ),
                  const _GoldDivider(),
                  mealRow(index, 'Обед', '☀️', 'lunch', day.lunch),
                  const _GoldDivider(),
                  mealRow(index, 'Ужин', '🌙', 'dinner', day.dinner),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          Text(
            'Нажми на блюдо, чтобы открыть рецепт. '
            'Стрелки позволяют выбрать замену.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: inkBlack.withValues(alpha: 0.55),
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _WuxiaHero extends StatelessWidget {
  final double budget;
  final double total;
  final double remaining;
  final int peopleCount;
  final double progress;

  const _WuxiaHero({
    required this.budget,
    required this.total,
    required this.remaining,
    required this.peopleCount,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 214,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8F2029), Color(0xFF54151D)],
        ),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: antiqueGold.withValues(alpha: 0.75), width: 1),
        boxShadow: [
          BoxShadow(
            color: lacquerRed.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -25,
            child: Icon(
              Icons.blur_on_rounded,
              size: 150,
              color: Colors.white.withValues(alpha: 0.045),
            ),
          ),
          Positioned(
            right: 16,
            top: 16,
            child: _Lantern(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 18, 19, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '食 · FOOD & BALANCE',
                  style: TextStyle(
                    color: Color(0xFFE7C98F),
                    fontSize: 9,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Твой недельный рацион',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _HeroAmount(
                        label: 'РАСХОДЫ',
                        value: '${total.toStringAsFixed(0)} ₽',
                        large: true,
                      ),
                    ),
                    Expanded(
                      child: _HeroAmount(
                        label: 'ОСТАТОК',
                        value: '${remaining.toStringAsFixed(0)} ₽',
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: Colors.black.withValues(alpha: 0.24),
                    valueColor: const AlwaysStoppedAnimation(antiqueGold),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Бюджет: ${budget.toStringAsFixed(0)} ₽',
                      style: const TextStyle(
                        color: Color(0xFFF2DFC0),
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      'Человек: $peopleCount',
                      style: const TextStyle(
                        color: Color(0xFFF2DFC0),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAmount extends StatelessWidget {
  final String label;
  final String value;
  final bool large;

  const _HeroAmount({
    required this.label,
    required this.value,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFE7C98F),
            fontSize: 9,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: large ? 23 : 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _Lantern extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 76,
      child: CustomPaint(painter: _LanternPainter()),
    );
  }
}

class _LanternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = antiqueGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final red = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF7761), Color(0xFFB51F2A), Color(0xFF64131C)],
      ).createShader(Offset.zero & size);
    final glow = Paint()..color = const Color(0xFFFFC56D).withValues(alpha: 0.18);

    canvas.drawCircle(Offset(size.width / 2, 35), 25, glow);
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, 9),
      gold,
    );
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(7, 10, size.width - 14, 49),
      const Radius.circular(18),
    );
    canvas.drawRRect(body, red);
    canvas.drawRRect(body, gold);
    canvas.drawLine(Offset(10, 23), Offset(size.width - 10, 23), gold);
    canvas.drawLine(Offset(10, 47), Offset(size.width - 10, 47), gold);
    canvas.drawLine(
      Offset(size.width / 2, 59),
      Offset(size.width / 2, 72),
      gold,
    );
    canvas.drawLine(
      Offset(size.width / 2 - 5, 65),
      Offset(size.width / 2 + 5, 65),
      gold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DayScroll extends StatelessWidget {
  final String dayName;
  final double dayPrice;
  final Widget child;

  const _DayScroll({
    required this.dayName,
    required this.dayPrice,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.fromLTRB(15, 14, 13, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF5),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDDC9A6)),
        boxShadow: [
          BoxShadow(
            color: inkBlack.withValues(alpha: 0.045),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 25,
                decoration: BoxDecoration(
                  color: lacquerRed,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  dayName,
                  style: const TextStyle(
                    color: inkBlack,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${dayPrice.toStringAsFixed(0)} ₽',
                style: const TextStyle(
                  color: lacquerRed,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const _GoldDivider(),
          const SizedBox(height: 3),
          child,
        ],
      ),
    );
  }
}

class _GoldDivider extends StatelessWidget {
  const _GoldDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(height: 0.7, color: antiqueGold.withValues(alpha: 0.45)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7),
          child: Icon(
            Icons.diamond_outlined,
            size: 9,
            color: antiqueGold.withValues(alpha: 0.8),
          ),
        ),
        Expanded(
          child: Container(height: 0.7, color: antiqueGold.withValues(alpha: 0.45)),
        ),
      ],
    );
  }
}
