class Ingredient {
  final String name;
  final double amount;
  final String unit;

  Ingredient({required this.name, required this.amount, required this.unit});

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name'],
      amount: (json['amount'] as num).toDouble(),
      unit: json['unit'],
    );
  }
}

class Recipe {
  final int id;
  final String name;
  final String category;
  final double price;
  final List<Ingredient> ingredients;
  final List<String> allergens;
  final List<String> tags;
  final List<String> instructions;

  Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.ingredients,
    required this.allergens,
    required this.tags,
    required this.instructions,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      price: (json['price'] as num).toDouble(),
      ingredients: (json['ingredients'] as List)
          .map((item) => Ingredient.fromJson(item))
          .toList(),
      allergens: List<String>.from(json['allergens']),
      tags: List<String>.from(json['tags']),
      instructions: List<String>.from(json['instructions']),
    );
  }

  bool containsAllergen(String allergen) {
    return allergens.contains(allergen);
  }

  bool containsIngredient(String ingredient) {
    return ingredients.any(
      (item) => item.name.toLowerCase().contains(ingredient.toLowerCase()),
    );
  }
}
