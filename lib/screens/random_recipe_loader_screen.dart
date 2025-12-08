import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'meal_detail_screen.dart';

class RandomRecipeLoaderScreen extends StatelessWidget {
  const RandomRecipeLoaderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: ApiService.fetchRandomMeal(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return MealDetailScreen(mealDetail: snap.data!);
      },
    );
  }
}
