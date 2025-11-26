import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article.dart';

class DetailPage extends StatefulWidget {
  final Article article;
  const DetailPage({super.key, required this.article});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  void _checkFavorite() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedData = prefs.getStringList('favorites') ?? [];
    setState(() {
      isFavorite = savedData.any((item) => jsonDecode(item)['id'] == widget.article.id);
    });
  }

  void _toggleFavorite() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedData = prefs.getStringList('favorites') ?? [];

    if (isFavorite) {
      savedData.removeWhere((item) => jsonDecode(item)['id'] == widget.article.id);
    } else {
      savedData.add(jsonEncode(widget.article.toJson()));
    }

    await prefs.setStringList('favorites', savedData);
    setState(() {
      isFavorite = !isFavorite;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isFavorite ? "Disimpan ke Favorit " : "Dihapus dari Favorit "),
        backgroundColor: Colors.pink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      )
    );
  }

  Future<void> _launchURL() async {
    final Uri url = Uri.parse(widget.article.url);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.pink), onPressed: () => Navigator.pop(context)),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: IconButton(
              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.pinkAccent),
              onPressed: _toggleFavorite,
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
              child: Image.network(
                widget.article.imageUrl,
                height: 350,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (ctx, _, __) => Container(
                  height: 350, 
                  color: Colors.pink[100], 
                  child: const Center(child: Icon(Icons.image_not_supported_rounded, size: 60, color: Colors.pink))
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.article.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Chip(label: Text(widget.article.newsSite), backgroundColor: Colors.pink[50], labelStyle: const TextStyle(color: Colors.pink)),
                      const Spacer(),
                      Text(widget.article.publishedAt.substring(0, 10), style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(widget.article.summary, style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black54)),
                  const SizedBox(height: 80), 
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _launchURL,
        label: const Text("Baca Selengkapnya"),
        icon: const Icon(Icons.launch),
        backgroundColor: Colors.pink,
      ),
    );
  }
}