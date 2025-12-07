import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/favorites_service.dart';
import 'screens/category_list_screen.dart';
import 'screens/favorites_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoritesService()),
      ],
      child: const MealApp(),
    ),
  );
}

class MealApp extends StatelessWidget {
  const MealApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meal Categories',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      routes: {
        FavoritesScreen.routeName: (_) => const FavoritesScreen(),
      },
      home: const CategoryListScreen(),
    );
  }
}
