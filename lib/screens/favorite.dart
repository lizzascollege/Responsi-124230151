import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article.dart';
import 'detail.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  List<Article> favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedData = prefs.getStringList('favorites') ?? [];
    setState(() {
      favorites = savedData.map((e) => Article.fromJson(jsonDecode(e))).toList();
    });
  }

  void _removeFavorite(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedData = prefs.getStringList('favorites') ?? [];
    
    savedData.removeAt(index);
    await prefs.setStringList('favorites', savedData);

    setState(() {
      favorites.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Koleksi Favoritku ")),
      body: favorites.isEmpty
          ? const Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 80, color: Colors.pinkAccent),
                SizedBox(height: 10),
                Text("Belum ada favorit", style: TextStyle(color: Colors.pink)),
              ],
            ))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final article = favorites[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Dismissible(
                    key: Key(article.id.toString()),
                    background: Container(
                      decoration: BoxDecoration(color: Colors.red[300], borderRadius: BorderRadius.circular(20)),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete_forever, color: Colors.white, size: 30),
                    ),
                    onDismissed: (direction) {
                      _removeFavorite(index);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Dihapus dari koleksi'),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        )
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.pink, blurRadius: 5)],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.network(
                            article.imageUrl, width: 70, height: 70, fit: BoxFit.cover,
                            errorBuilder: (ctx, _, __) => Container(width: 70, height: 70, color: Colors.pink[100], child: const Icon(Icons.broken_image, color: Colors.pink)),
                          ),
                        ),
                        title: Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(article.publishedAt.substring(0, 10), style: const TextStyle(color: Colors.pink)),
                        onTap: () {
                           Navigator.push(context, MaterialPageRoute(builder: (context) => DetailPage(article: article)));
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}