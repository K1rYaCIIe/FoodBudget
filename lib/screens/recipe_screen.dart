import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';

class RecipeScreen extends StatelessWidget {
  final Recipe recipe;
  final int peopleCount;

  const RecipeScreen({
    super.key,
    required this.recipe,
    required this.peopleCount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paperWhite,
      appBar: AppBar(
        title: const Text('Кулинарный свиток'),
        backgroundColor: paperWhite,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _RecipeHero(recipe: recipe),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  icon: Icons.restaurant_menu_rounded,
                  label: 'Категория',
                  value: recipe.category,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTile(
                  icon: Icons.people_alt_outlined,
                  label: 'Порции',
                  value: '$peopleCount',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SectionHeading(
            title: 'Ингредиенты',
            subtitle: 'Подготовьте всё необходимое',
            icon: Icons.spa_outlined,
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF5),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE3D5BC)),
            ),
            child: Column(
              children: recipe.ingredients.asMap().entries.map((entry) {
                final ingredient = entry.value;
                final isLast = entry.key == recipe.ingredients.length - 1;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: parchment,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.eco_outlined,
                              color: lacquerRed,
                              size: 17,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ingredient.name,
                              style: const TextStyle(
                                color: inkBlack,
                                fontWeight: FontWeight.w500,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Text(
                            '${_formatAmount(ingredient.amount * peopleCount)} ${ingredient.unit}',
                            style: const TextStyle(
                              color: lacquerRed,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isLast)
                      const Divider(
                        height: 1,
                        indent: 58,
                        endIndent: 16,
                        color: Color(0xFFEDE1C9),
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 25),
          _SectionHeading(
            title: 'Путь приготовления',
            subtitle: 'Шаг за шагом к готовому блюду',
            icon: Icons.menu_book_rounded,
          ),
          const SizedBox(height: 12),
          ...recipe.instructions.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFCF5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE3D5BC)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: lacquerRed,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: antiqueGold, width: 1.2),
                      ),
                      child: Text(
                        '${entry.key + 1}',
                        style: const TextStyle(
                          color: paperWhite,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          entry.value,
                          style: const TextStyle(
                            color: inkBlack,
                            fontSize: 14,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          if (recipe.allergens.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E7D5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: antiqueGold),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: lacquerRed),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Аллергены: ${recipe.allergens.join(', ')}',
                      style: const TextStyle(color: inkBlack, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Center(
            child: Text(
              'Пусть приготовление будет в радость',
              style: TextStyle(
                color: inkBlack.withValues(alpha: 0.55),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    if (amount == amount.roundToDouble()) return amount.toStringAsFixed(0);
    return amount.toStringAsFixed(1).replaceAll('.', ',');
  }
}

class _RecipeHero extends StatelessWidget {
  final Recipe recipe;

  const _RecipeHero({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8D2630), Color(0xFF5D1720)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: antiqueGold, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: lacquerRed.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -5,
            top: -12,
            child: Icon(
              Icons.ramen_dining_rounded,
              size: 104,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: antiqueGold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: antiqueGold.withValues(alpha: 0.7)),
                ),
                child: Text(
                  recipe.category.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFF4DDAE),
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                recipe.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  height: 1.18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.account_balance_wallet_outlined,
                      color: Color(0xFFF0D7A5), size: 17),
                  const SizedBox(width: 7),
                  Text(
                    '${recipe.price.toStringAsFixed(0)} ₽ за порцию',
                    style: const TextStyle(
                      color: Color(0xFFF5E7CE),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(height: 1, color: antiqueGold.withValues(alpha: 0.65)),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Icon(Icons.restaurant, color: Color(0xFFF0D7A5), size: 15),
                  SizedBox(width: 7),
                  Text(
                    'Кулинарная запись FoodBudget',
                    style: TextStyle(color: Color(0xFFEAD8B9), fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE1C9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: lacquerRed, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Color(0xFF76675A), fontSize: 11)),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: inkBlack, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: lacquerRed,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: antiqueGold),
          ),
          child: Icon(icon, color: paperWhite, size: 21),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: inkBlack)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF88796A))),
            ],
          ),
        ),
      ],
    );
  }
}
