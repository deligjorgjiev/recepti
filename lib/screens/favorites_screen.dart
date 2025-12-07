import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/favorites_service.dart';
import '../services/api_service.dart';
import '../widgets/meal_grid_item.dart';
import '../models/meal.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  static const routeName = '/favorites';

  const FavoritesScreen({super.key});

  Future<List<Meal>> _loadFavoriteMeals(List<String> ids) async {
    final meals = <Meal>[];

    for (final id in ids) {
      final meal = await ApiService.fetchMealById(id);
      if (meal != null) {
        meals.add(meal);
      }
    }

    return meals;
  }

  @override
  Widget build(BuildContext context) {
    final favService = Provider.of<FavoritesService>(context);
    final favoriteIds = favService.favoriteMealIds;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Омилени рецепти"),
      ),
      body: FutureBuilder<List<Meal>>(
        future: _loadFavoriteMeals(favoriteIds),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snap.hasError) {
            return Center(child: Text("Грешка: ${snap.error}"));
          }

          final meals = snap.data ?? [];

          if (meals.isEmpty) {
            return const Center(
              child: Text("Немате омилени рецепти."),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              childAspectRatio: 1,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];
              return MealGridItem(
                meal: meal,
                onTap: () async {
                  final detail = await ApiService.fetchMealDetail(meal.idMeal);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MealDetailScreen(mealDetail: detail),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
