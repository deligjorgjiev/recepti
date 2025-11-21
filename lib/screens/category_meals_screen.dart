import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_grid_item.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';

class CategoryMealsScreen extends StatefulWidget {
  final String categoryName;

  const CategoryMealsScreen({super.key, required this.categoryName});

  @override
  State<CategoryMealsScreen> createState() => _CategoryMealsScreenState();
}

class _CategoryMealsScreenState extends State<CategoryMealsScreen> {
  late Future<List<Meal>> _futureMeals;
  List<Meal> _displayMeals = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _futureMeals = ApiService.fetchMealsByCategory(widget.categoryName);
    _futureMeals.then((value) {
      if (mounted) setState(() => _displayMeals = value);
    }).catchError((e) {
    });
  }

  Future<void> _onSearchChanged(String q) async {
    final query = q.trim();
    if (query.isEmpty) {
      final baseList = await ApiService.fetchMealsByCategory(widget.categoryName);
      if (mounted) {
        setState(() {
        _displayMeals = baseList;
        _isSearching = false;
      });
      }
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final results = await ApiService.searchMeals(query);
      final filtered = results.where((m) => (m.strCategory ?? '').toLowerCase() == widget.categoryName.toLowerCase()).toList();

      if (filtered.isEmpty) {
        final byCategory = await ApiService.fetchMealsByCategory(widget.categoryName);
        final fallback = byCategory.where((m) => m.strMeal.toLowerCase().contains(query.toLowerCase())).toList();
        if (mounted) setState(() => _displayMeals = fallback);
      } else {
        if (mounted) setState(() => _displayMeals = filtered);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Search failed: $e')));
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Јадења: ${widget.categoryName}'),
      ),
      body: Column(
        children: [
          SearchField(
            controller: _searchController,
            hint: 'Пребарувај јадења во категоријата...',
            onChanged: _onSearchChanged,
          ),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _futureMeals,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting && _displayMeals.isEmpty) return const Center(child: CircularProgressIndicator());
                if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));

                final listToShow = _displayMeals;

                if (listToShow.isEmpty) {
                  return const Center(child: Text('Нема јадења.'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,   
                    childAspectRatio: 1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: listToShow.length,
                  itemBuilder: (context, index) {
                    final meal = listToShow[index];
                    return MealGridItem(
                      meal: meal,
                      onTap: () async {
                        final detail = await ApiService.fetchMealDetail(meal.idMeal);
                        if (!mounted) return;
                        Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealDetail: detail)));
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
