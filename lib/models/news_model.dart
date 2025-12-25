class NewsModel {
  final String title;
  final String description;
  final String imageUrl;
  final String content;
  final String publishedAt;
  final String? url;
  final String? author;
  final String? source;

  NewsModel({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.content,
    required this.publishedAt,
    this.url,
    this.author,
    this.source,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      title: json['title']?.toString() ?? 'No Title',
      description: json['description']?.toString() ?? 'No Description',
      imageUrl: json['urlToImage']?.toString() ?? json['imageUrl']?.toString() ?? '',
      content: json['content']?.toString() ?? json['description']?.toString() ?? '',
      publishedAt: json['publishedAt']?.toString() ?? DateTime.now().toIso8601String(),
      url: json['url']?.toString(),
      author: json['author']?.toString(),
      source: json['source'] is String 
          ? json['source'] 
          : (json['source'] is Map ? json['source']['name']?.toString() : null),
    );
  }

  // Helper untuk format tanggal
  String get formattedDate {
    try {
      final date = DateTime.parse(publishedAt);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 365) {
        return '${(difference.inDays / 365).floor()} tahun lalu';
      } else if (difference.inDays > 30) {
        return '${(difference.inDays / 30).floor()} bulan lalu';
      } else if (difference.inDays > 0) {
        return '${difference.inDays} hari lalu';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} jam lalu';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} menit lalu';
      } else {
        return 'Baru saja';
      }
    } catch (e) {
      return publishedAt;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'urlToImage': imageUrl, // Simpan dengan key 'urlToImage' untuk konsistensi
      'content': content,
      'publishedAt': publishedAt,
      'url': url,
      'author': author,
      'source': source,
    };
  }
}