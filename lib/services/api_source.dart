import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart'; 

class ApiDataSource {
  static final ApiDataSource instance = ApiDataSource();

  Future<List<Article>> loadData(String endpoint) async {
    final response = await http.get(Uri.parse('https://api.spaceflightnewsapi.net/v4/$endpoint/?limit=10'));
    
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody = json.decode(response.body);
      final List results = jsonBody['results'];
      return results.map((e) => Article.fromJson(e)).toList();
    } else {
      throw Exception('Gagal load data');
    }
  }
}