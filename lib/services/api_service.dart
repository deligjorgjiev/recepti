import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String base = 'https://www.themealdb.com/api/json/v1/1';

  static Future<List<CategoryModel>> fetchCategories() async {
    final url = Uri.parse('$base/categories.php');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final List list = data['categories'] ?? [];
      return list.map((e) => CategoryModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  static Future<List<Meal>> fetchMealsByCategory(String category) async {
    final url = Uri.parse('$base/filter.php?c=${Uri.encodeQueryComponent(category)}');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final List list = data['meals'] ?? [];
      return list.map((e) => Meal.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load meals for category $category');
    }
  }

  static Future<List<Meal>> searchMeals(String query) async {
    final url = Uri.parse('$base/search.php?s=${Uri.encodeQueryComponent(query)}');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final List? list = data['meals'];
      if (list == null) return [];
      return list.map((e) => Meal.fromJson(e)).toList();
    } else {
      throw Exception('Search failed');
    }
  }

  static Future<MealDetail> fetchMealDetail(String id) async {
    final url = Uri.parse('$base/lookup.php?i=${Uri.encodeQueryComponent(id)}');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final List list = data['meals'] ?? [];
      if (list.isEmpty) throw Exception('No meal found');
      return MealDetail.fromJson(list[0]);
    } else {
      throw Exception('Failed to load meal detail');
    }
  }

  static Future<MealDetail> fetchRandomMeal() async {
    final url = Uri.parse('$base/random.php');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final List list = data['meals'] ?? [];
      if (list.isEmpty) throw Exception('No meal found');
      return MealDetail.fromJson(list[0]);
    } else {
      throw Exception('Failed to load random meal');
    }
  }

  static Future<Meal?> fetchMealById(String id) async {
    final url = Uri.parse('$base/lookup.php?i=${Uri.encodeQueryComponent(id)}');
    final res = await http.get(url);

    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final List list = data['meals'] ?? [];
      if (list.isEmpty) return null;

      final jsonMeal = list[0];
      return Meal(
        idMeal: jsonMeal['idMeal'] ?? '',
        strMeal: jsonMeal['strMeal'] ?? '',
        strMealThumb: jsonMeal['strMealThumb'] ?? '',
      );
    } else {
      throw Exception('Failed to load meal by id $id');
    }
  }
}
