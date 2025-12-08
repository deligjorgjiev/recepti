import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:recepti/services/notification_service.dart';
import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/search_field.dart';
import 'category_meals_screen.dart';
import 'meal_detail_screen.dart';
import 'favorites_screen.dart';

class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {
  late Future<List<CategoryModel>> _futureCategories;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _futureCategories = ApiService.fetchCategories();

    FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    ).then((result) {
      if (result.authorizationStatus == AuthorizationStatus.authorized) {
        NotificationService.scheduleDailyNotification(10, 0);
      }
    });
  }

  void _openRandomRecipe() async {
    try {
      final mealDetail = await ApiService.fetchRandomMeal();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MealDetailScreen(mealDetail: mealDetail)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load random recipe: $e')),
      );
    }
  }

  void _openFavorites() {
    Navigator.of(context).pushNamed(FavoritesScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории на јадења'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Рандом рецепт',
            onPressed: _openRandomRecipe,
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Омилени рецепти',
            onPressed: _openFavorites,
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            controller: _searchController,
            hint: 'Пребарувај категории...',
            onChanged: (v) {
              setState(() {
                _query = v.trim().toLowerCase();
              });
            },
          ),
          Expanded(
            child: FutureBuilder<List<CategoryModel>>(
              future: _futureCategories,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }

                final categories = snap.data ?? [];
                final filtered = _query.isEmpty
                    ? categories
                    : categories
                        .where((c) =>
                            c.strCategory.toLowerCase().contains(_query))
                        .toList();

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final cat = filtered[index];
                    return CategoryCard(
                      category: cat,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CategoryMealsScreen(categoryName: cat.strCategory),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
