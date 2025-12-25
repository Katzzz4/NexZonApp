import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_model.dart';

class NewsService {
  static const String _apiKey = '82ca0043cc404753beaccf23dce4c475';
  static const String _baseUrl = 'newsapi.org';

  // ================= ESPORT ONLY =================
  Future<List<NewsModel>> fetchEsportNews({int page = 1}) async {
    try {
      final uri = Uri.https(
        _baseUrl,
        '/v2/everything',
        {
          'q': '"esports" OR "e-sports" OR "mobile legends" OR "valorant" OR "mpl" OR "free fire" OR "pubg" OR "dota" OR "league of legends" OR "csgo" OR "counter-strike" OR "overwatch" OR "apex legends"',
          'language': 'en',
          'sortBy': 'publishedAt',
          'pageSize': '20',
          'page': page.toString(),
          'apiKey': _apiKey,
        },
      );

      print('Fetching esports news from: ${uri.toString()}');

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List articles = data['articles'] ?? [];

        // Filter tambahan untuk memastikan hanya esports
        final filteredArticles = _filterEsportOnly(articles);

        // Jika tidak ada hasil, gunakan dummy data
        if (filteredArticles.isEmpty && page == 1) {
          return _getDummyArticles();
        }

        return filteredArticles;
      } else {
        print('API Error: ${response.statusCode} - ${response.body}');
        if (page == 1) {
          return _getDummyArticles();
        }
        return [];
      }
    } catch (e) {
      print('Network Error: $e');
      // Return dummy articles as fallback
      return _getDummyArticles();
    }
  }

  // ================= SEARCH ESPORT =================
  Future<List<NewsModel>> searchEsportNews(String keyword) async {
    try {
      final uri = Uri.https(
        _baseUrl,
        '/v2/everything',
        {
          'q': '($keyword) AND ("esports" OR "e-sports" OR "gaming" OR "mobile legends" OR "valorant")',
          'language': 'en',
          'sortBy': 'publishedAt',
          'pageSize': '20',
          'apiKey': _apiKey,
        },
      );

      print('Searching esports: ${uri.toString()}');

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List articles = data['articles'] ?? [];

        // Filter hasil pencarian untuk esports
        return _filterEsportOnly(articles);
      } else {
        print('Search API Error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Search Error: $e');
      return [];
    }
  }

  // ================= FILTER ESPORT ONLY =================
  List<NewsModel> _filterEsportOnly(List<dynamic> articles) {
    // Keywords untuk filter esports
    final esportKeywords = [
      'esports', 'e-sports', 'gaming', 'game', 'tournament',
      'mobile legends', 'valorant', 'mpl', 'vct', 'dota', 'league of legends',
      'csgo', 'counter-strike', 'overwatch', 'apex legends', 'pubg', 'free fire',
      'competitive', 'pro player', 'team', 'championship', 'league'
    ];

    final excludeKeywords = [
      'sports', 'football', 'basketball', 'soccer', 'tennis', 'cricket',
      'baseball', 'golf', 'hockey', 'rugby', 'olympics', 'athlete',
      'fitness', 'health', 'exercise', 'marathon', 'swimming'
    ];

    return articles.where((article) {
      final title = (article['title'] ?? '').toString().toLowerCase();
      final description = (article['description'] ?? '').toString().toLowerCase();
      final content = (article['content'] ?? '').toString().toLowerCase();

      final combinedText = '$title $description $content';

      // Cek apakah mengandung keyword esports
      final hasEsportKeyword = esportKeywords.any((keyword) => 
          combinedText.contains(keyword.toLowerCase()));

      // Cek apakah mengandung keyword yang harus di-exclude
      final hasExcludeKeyword = excludeKeywords.any((keyword) => 
          combinedText.contains(keyword.toLowerCase()));

      return hasEsportKeyword && !hasExcludeKeyword;
    }).map((e) => NewsModel.fromJson(e)).toList();
  }

  // ================= DUMMY DATA FOR FALLBACK =================
  List<NewsModel> _getDummyArticles() {
    return [
      NewsModel(
        title: 'Team RRQ Juara MPL ID Season 12',
        description: 'RRQ Hoshi berhasil mengalahkan ONIC Esports dengan skor 4-3 di grand final MPL ID Season 12',
        imageUrl: 'https://cdn.oneesports.id/cdn-data/sites/2/2023/10/MPL-ID-S12-Finals-RRQ-ONIC.jpg',
        content: 'RRQ Hoshi kembali menorehkan sejarah sebagai juara MPL ID Season 12 setelah mengalahkan ONIC Esports dalam pertandingan yang sangat ketat...',
        publishedAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        url: 'https://example.com/rrq-juara-mpl',
        author: 'Nexzon Esports',
      ),
      NewsModel(
        title: 'EVOS Legends Rekrut Pemain Baru untuk MPL Season 13',
        description: 'EVOS Legends mengumumkan perekrutan pemain baru dari tim akademi mereka',
        imageUrl: 'https://cdn.oneesports.id/cdn-data/sites/2/2023/11/EVOS-Legends-new-player.jpg',
        content: 'EVOS Legends siap menghadapi MPL ID Season 13 dengan roster baru yang terdiri dari pemain muda berbakat...',
        publishedAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        url: 'https://example.com/evos-rekrut-pemain',
        author: 'Esports Indonesia',
      ),
      NewsModel(
        title: 'VALORANT Masters Tokyo 2024: Tim Indonesia Siap Bertarung',
        description: 'Tim Indonesia lolos ke turnamen internasional VALORANT Masters Tokyo 2024',
        imageUrl: 'https://static.invenglobal.com/upload/image/2023/11/15/o1699996156310648.jpeg',
        content: 'Tim nasional Indonesia berhasil lolos ke VALORANT Masters Tokyo 2024 setelah mengalahkan tim-tim kuat di regional Asia Pasifik...',
        publishedAt: DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
        url: 'https://example.com/valorant-masters-indonesia',
        author: 'VALORANT News',
      ),
      NewsModel(
        title: 'Free Fire World Series 2024 Akan Digelar di Jakarta',
        description: 'Jakarta terpilih sebagai tuan rumah Free Fire World Series 2024',
        imageUrl: 'https://cdn.oneesports.id/cdn-data/sites/2/2023/12/Free-Fire-World-Series-Jakarta.jpg',
        content: 'Free Fire World Series 2024 akan menjadi turnamen esports terbesar di Indonesia dengan total hadiah mencapai 2 juta USD...',
        publishedAt: DateTime.now().subtract(const Duration(days: 4)).toIso8601String(),
        url: 'https://example.com/ffws-jakarta',
        author: 'Free Fire Esports',
      ),
      NewsModel(
        title: 'Dota 2: Tim Boom Esports Lolos ke The International 2024',
        description: 'Boom Esports menjadi tim Indonesia pertama yang lolos ke The International 2024',
        imageUrl: 'https://cdn.oneesports.id/cdn-data/sites/2/2023/11/Boom-Esports-TI2024.jpg',
        content: 'Boom Esports berhasil mengamankan tiket ke The International 2024 setelah performa impresif di regional Southeast Asia...',
        publishedAt: DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
        url: 'https://example.com/boom-international',
        author: 'Dota 2 Indonesia',
      ),
    ];
  }
}