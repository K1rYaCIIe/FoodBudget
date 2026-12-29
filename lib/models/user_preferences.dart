class UserPreferences {
  final double weeklyBudget;
  final int peopleCount;

  // Аллергии пользователя
  final List<String> excludedAllergens;

  // Продукты, которые пользователь не любит или не ест
  final List<String> dislikedIngredients;

  // Предпочтения в питании
  final List<String> preferredTags;

  const UserPreferences({
    required this.weeklyBudget,
    this.peopleCount = 1,
    this.excludedAllergens = const [],
    this.dislikedIngredients = const [],
    this.preferredTags = const [],
  });
}
