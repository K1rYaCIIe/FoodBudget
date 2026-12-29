import 'package:flutter/material.dart';

import 'models/user_preferences.dart';
import 'services/data_service.dart';
import 'services/meal_generator.dart';
import 'screens/setup_screen.dart';
import 'screens/menu_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const FoodBudgetApp());
}

class FoodBudgetApp extends StatelessWidget {
  const FoodBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FoodBudget',
      debugShowCheckedModeBanner: false,
      theme: buildFoodBudgetTheme(),
      home: const SetupScreenContainer(),
    );
  }
}

class SetupScreenContainer extends StatefulWidget {
  const SetupScreenContainer({super.key});

  @override
  State<SetupScreenContainer> createState() => _SetupScreenContainerState();
}

class _SetupScreenContainerState extends State<SetupScreenContainer> {
  bool isLoading = false;

  Future<void> generateMenu(UserPreferences preferences) async {
    setState(() {
      isLoading = true;
    });

    try {
      final recipes = await DataService.loadRecipes();
      final plan = MealGenerator.generate(
        recipes: recipes,
        preferences: preferences,
      );

      if (!mounted) return;

      if (plan == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Не удалось составить меню. '
              'Увеличьте бюджет или измените ограничения.',
            ),
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => MenuScreen(plan: plan)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка формирования меню: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SetupScreen(onGenerate: generateMenu),
        if (isLoading)
          Container(
            color: Colors.black26,
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
