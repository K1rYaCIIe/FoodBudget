import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/recipe.dart';

class DataService {
  static Future<List<Recipe>> loadRecipes() async {
    final String jsonString = await rootBundle.loadString(
      'assets/data/recipes.json',
    );

    final List<dynamic> jsonData = jsonDecode(jsonString);

    return jsonData.map((item) => Recipe.fromJson(item)).toList();
  }

  static List<Recipe> filterRecipes({
    required List<Recipe> recipes,
    List<String> excludedAllergens = const [],
    List<String> dislikedIngredients = const [],
    List<String> preferredTags = const [],
  }) {
    return recipes.where((recipe) {
      // Проверка аллергий
      final hasAllergen = recipe.allergens.any(
        (allergen) => excludedAllergens.contains(allergen),
      );

      if (hasAllergen) return false;

      // Проверка нелюбимых продуктов
      final hasDislikedIngredient = recipe.ingredients.any(
        (ingredient) => dislikedIngredients.any(
          (disliked) =>
              ingredient.name.toLowerCase().contains(disliked.toLowerCase()),
        ),
      );

      if (hasDislikedIngredient) return false;

      // Проверка предпочтений
      if (preferredTags.isNotEmpty) {
        final hasPreferredTag = recipe.tags.any(
          (tag) => preferredTags.contains(tag),
        );

        if (!hasPreferredTag) return false;
      }

      return true;
    }).toList();
  }
}
