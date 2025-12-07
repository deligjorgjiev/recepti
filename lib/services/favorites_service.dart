import 'package:flutter/foundation.dart';
import '../models/meal.dart';

class FavoritesService extends ChangeNotifier {
  final List<Meal> _favorites = [];

  List<Meal> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(String id) {
    return _favorites.any((m) => m.idMeal == id);
  }

  List<String> get favoriteMealIds =>
    _favorites.map((m) => m.idMeal).toList();

  void toggleFavorite(Meal meal) {
    if (isFavorite(meal.idMeal)) {
      _favorites.removeWhere((m) => m.idMeal == meal.idMeal);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();
  }
}
