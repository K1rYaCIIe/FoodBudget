import '../models/recipe.dart';
import '../models/user_preferences.dart';

class MealDay {
  final String day;
  final Recipe breakfast;
  final Recipe lunch;
  final Recipe dinner;

  MealDay({
    required this.day,
    required this.breakfast,
    required this.lunch,
    required this.dinner,
  });

  List<Recipe> get meals => [breakfast, lunch, dinner];

  double get totalPrice => breakfast.price + lunch.price + dinner.price;
}

class MealPlan {
  final List<Recipe> availableRecipes;
  final List<MealDay> days;
  final double totalPrice;
  final double budget;
  final int peopleCount;

  MealPlan({
    required this.availableRecipes,
    required this.days,
    required this.totalPrice,
    required this.budget,
    required this.peopleCount,
  });

  double get remainingBudget => budget - totalPrice;
}

class MealGenerator {
  // Названия ингредиентов в каталоге хранятся на русском языке.
  // Словарь позволяет вводить распространённые названия и на русском,
  // и на английском.
  static const Map<String, String> _ingredientAliases = {
    'banana': 'банан',
    'water': 'вода',
    'buckwheat': 'гречка',
    'potato': 'картофель',
    'potatoes': 'картофель',
    'chicken': 'куриное филе',
    'chicken fillet': 'куриное филе',
    'beef': 'говядина',
    'beef neck': 'говядина',
    'pork': 'свинина',
    'minced pork and beef': 'фарш свинина-говядина',
    'minced meat': 'фарш свинина-говядина',
    'onion': 'лук',
    'pasta': 'макароны',
    'milk': 'молоко',
    'carrot': 'морковь',
    'flour': 'мука',
    'oats': 'овсяные хлопья',
    'oatmeal': 'овсяные хлопья',
    'tomato': 'помидор',
    'rice': 'рис',
    'cottage cheese': 'творог',
    'apple': 'яблоко',
    'eggs': 'яйца',
    'egg': 'яйца',
  };

  static String _normalizeIngredientQuery(String value) {
    final query = value.trim().toLowerCase();
    return _ingredientAliases[query] ?? query;
  }

  static const List<String> weekDays = [
    'Понедельник',
    'Вторник',
    'Среда',
    'Четверг',
    'Пятница',
    'Суббота',
    'Воскресенье',
  ];

  static MealPlan? generate({
    required List<Recipe> recipes,
    required UserPreferences preferences,
  }) {
    final budgetPerPerson = preferences.weeklyBudget / preferences.peopleCount;

    // Исключаем неподходящие блюда.
    final available = recipes.where((recipe) {
      final hasAllergen = recipe.allergens.any(
        preferences.excludedAllergens.contains,
      );

      final ingredientNames = recipe.ingredients
          .map((ingredient) => ingredient.name.trim().toLowerCase())
          .toList();
      const animalMeatWords = [
        'говядина', 'свинина', 'фарш', 'куриное', 'индейка', 'баранина',
        'рыба', 'лосось', 'тунец', 'креветки', 'мясо',
      ];
      const animalProductWords = [
        ...animalMeatWords, 'молоко', 'творог', 'сыр', 'сливки', 'масло',
        'йогурт', 'яйца', 'яйцо', 'мёд', 'мед',
      ];
      final vegetarianSelected = preferences.preferredTags.contains('vegetarian') ||
          preferences.preferredTags.contains('vegan');
      final veganSelected = preferences.preferredTags.contains('vegan');
      final containsMeatOrFish = ingredientNames.any((name) =>
          animalMeatWords.any(name.contains));
      final containsAnimalProduct = ingredientNames.any((name) =>
          animalProductWords.any(name.contains));
      final violatesDiet = veganSelected
          ? containsAnimalProduct
          : vegetarianSelected && containsMeatOrFish;

      final hasDisliked = recipe.ingredients.any((ingredient) {
        final ingredientName = ingredient.name.trim().toLowerCase();
        return preferences.dislikedIngredients.any((disliked) {
          final query = _normalizeIngredientQuery(disliked);
          return query.isNotEmpty && ingredientName.contains(query);
        });
      });

      return !hasAllergen && !hasDisliked && !violatesDiet;
    }).toList();

    // Разделяем блюда по типам приёма пищи.
    final breakfasts = available
        .where((r) => r.category == 'breakfast')
        .toList();

    final lunches = available.where((r) => r.category == 'lunch').toList();

    final dinners = available.where((r) => r.category == 'dinner').toList();

    if (breakfasts.isEmpty || lunches.isEmpty || dinners.isEmpty) {
      return null;
    }

    final categories = [breakfasts, lunches, dinners];

    // Находим минимальную стоимость одного дня.
    final minimumDayPrice = categories.fold<double>(0, (sum, category) {
      final minimum = category
          .map((r) => r.price)
          .reduce((a, b) => a < b ? a : b);

      return sum + minimum;
    });

    if (minimumDayPrice * 7 > budgetPerPerson) {
      return null;
    }

    final usage = <int, int>{};
    final days = <MealDay>[];

    double spentPerPerson = 0;

    // Формируем меню на семь дней.
    for (int dayIndex = 0; dayIndex < 7; dayIndex++) {
      final selected = <Recipe>[];

      for (int categoryIndex = 0; categoryIndex < 3; categoryIndex++) {
        final category = categories[categoryIndex];

        // Минимальная стоимость оставшихся блюд.
        double remainingMinimum = 0;

        for (int i = categoryIndex + 1; i < 3; i++) {
          final minimum = categories[i]
              .map((r) => r.price)
              .reduce((a, b) => a < b ? a : b);

          remainingMinimum += minimum;
        }

        remainingMinimum += (6 - dayIndex) * minimumDayPrice;

        final candidates = List<Recipe>.from(category);

        // Сначала менее повторяющиеся блюда,
        // затем более дешёвые и предпочтительные.
        candidates.sort((a, b) {
          final scoreA =
              (usage[a.id] ?? 0) * 1000 +
              a.price -
              (a.tags.any(preferences.preferredTags.contains) ? 20 : 0);

          final scoreB =
              (usage[b.id] ?? 0) * 1000 +
              b.price -
              (b.tags.any(preferences.preferredTags.contains) ? 20 : 0);

          return scoreA.compareTo(scoreB);
        });

        Recipe? chosen;

        for (final recipe in candidates) {
          final selectedPrice = selected.fold<double>(
            0,
            (sum, item) => sum + item.price,
          );

          final newTotal =
              spentPerPerson + selectedPrice + recipe.price + remainingMinimum;

          if (newTotal <= budgetPerPerson) {
            chosen = recipe;
            break;
          }
        }

        if (chosen == null) return null;

        selected.add(chosen);
        usage[chosen.id] = (usage[chosen.id] ?? 0) + 1;
      }

      final day = MealDay(
        day: weekDays[dayIndex],
        breakfast: selected[0],
        lunch: selected[1],
        dinner: selected[2],
      );

      days.add(day);
      spentPerPerson += day.totalPrice;
    }

    final totalPrice = spentPerPerson * preferences.peopleCount;

    return MealPlan(
      days: days,
      totalPrice: totalPrice,
      budget: preferences.weeklyBudget,
      peopleCount: preferences.peopleCount,
      availableRecipes: available,
    );
  }
}
