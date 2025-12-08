import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:recepti/screens/random_recipe_loader_screen.dart';

import 'firebase_options.dart';
import 'services/favorites_service.dart';
import 'services/notification_service.dart';

import 'screens/category_list_screen.dart';
import 'screens/favorites_screen.dart';

Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  await NotificationService.init();
  
  NotificationService.handleForegroundMessages();

  NotificationService.setOnNotificationSelect(() {
    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const RandomRecipeLoaderScreen()),
    );
  });

  runApp(
    ChangeNotifierProvider(
      create: (_) => FavoritesService(),
      child: const MealApp(),
    ),
  );
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MealApp extends StatelessWidget {
  const MealApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Meal Categories',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: const CategoryListScreen(),
      routes: {
        FavoritesScreen.routeName: (_) => const FavoritesScreen(),
      },
    );
  }
}
