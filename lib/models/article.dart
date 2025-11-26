class Article {
  final int id;
  final String title;
  final String imageUrl;
  final String summary;
  final String url;
  final String publishedAt;
  final String newsSite;

  Article({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.summary,
    required this.url,
    required this.publishedAt,
    required this.newsSite,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'],
      title: json['title'],
      imageUrl: json['image_url'],
      summary: json['summary'],
      url: json['url'],
      publishedAt: json['published_at'],
      newsSite: json['news_site'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image_url': imageUrl,
      'summary': summary,
      'url': url,
      'published_at': publishedAt,
      'news_site': newsSite,
    };
  }
}