import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal_detail.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MealDetailScreen extends StatelessWidget {
  final MealDetail mealDetail;

  const MealDetailScreen({super.key, required this.mealDetail});

  void _openYoutube(BuildContext context) async {
    final url = mealDetail.strYoutube;
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Нема YouTube линк.')));
      return;
    }
    final uri = Uri.parse(url);
    if (!await canLaunchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не може да се отвори линкот.')));
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final ingPairs = mealDetail.ingredients.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(mealDetail.strMeal),
        actions: [
          if (mealDetail.strYoutube != null && mealDetail.strYoutube!.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.video_library),
              tooltip: 'YouTube',
              onPressed: () => _openYoutube(context),
            )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CachedNetworkImage(
                  imageUrl: mealDetail.strMealThumb,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  placeholder: (c, s) => const SizedBox(height: 220, child: Center(child: CircularProgressIndicator())),
                  errorWidget: (c, s, e) => const SizedBox(height: 220, child: Center(child: Icon(Icons.error))),
                ),
                const SizedBox(height: 12),
                Text(mealDetail.strMeal, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Категорија: ${mealDetail.strCategory}', style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 12),
                const Text('Инструкции:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(mealDetail.strInstructions),
                const SizedBox(height: 12),
                const Text('Состојки:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                ...ingPairs.map((e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text('- ${e.key} : ${e.value}'),
                    )),
                const SizedBox(height: 12),
                if (mealDetail.strYoutube != null && mealDetail.strYoutube!.isNotEmpty)
                  ElevatedButton.icon(
                    onPressed: () => _openYoutube(context),
                    icon: const Icon(Icons.play_circle_fill),
                    label: const Text('Погледни на YouTube'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
