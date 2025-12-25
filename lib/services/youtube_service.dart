import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/video_model.dart';

class YoutubeService {
  static const String _apiKey = 'AIzaSyADM9emiyInCTiyNbXJLsbIfCuVgZGMaRM'; // Ganti dengan API key Anda
  static const String _baseUrl = 'https://www.googleapis.com/youtube/v3';

  // Channel IDs untuk esports Indonesia
  static const Map<String, String> _esportsChannels = {
    'MPL Indonesia': 'UC4qN3hR5G3-b2vY5q5Q5J5w',
    'EVOS Esports': 'UCjZ4m2Q8-LMk2Q7pGkq5J5w',
    'RRQ Hoshi': 'UCjZ4m2Q8-LMk2Q7pGkq5J5w',
    'ONIC Esports': 'UCjZ4m2Q8-LMk2Q7pGkq5J5w',
    'Alter Ego': 'UCjZ4m2Q8-LMk2Q7pGkq5J5w',
  };

  // Keywords untuk esports
  static const List<String> _searchKeywords = [
    'esports',
    'mobile legends',
    'mlbb',
    'valorant',
    'turnamen esports',
    'mpl id',
    'free fire',
    'pubg mobile',
  ];

  Future<List<YoutubeVideo>> fetchEsportVideos({int maxResults = 20}) async {
    try {
      // Gabungkan keywords
      final query = _searchKeywords.join('|');
      
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/search?'
          'part=snippet&'
          'q=esports $query&'
          'type=video&'
          'maxResults=$maxResults&'
          'order=date&'
          'relevanceLanguage=id&'
          'regionCode=ID&'
          'key=$_apiKey',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final videoResponse = YoutubeApiResponse.fromJson(data);
        
        // Ambil statistik untuk setiap video
        return await _enrichVideosWithStats(videoResponse.items);
      } else {
        throw Exception('Failed to load videos: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching videos: $e');
      // Fallback ke data dummy
      return _getDummyVideos();
    }
  }

  Future<List<YoutubeVideo>> fetchVideosByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/search?'
          'part=snippet&'
          'q=esports $category&'
          'type=video&'
          'maxResults=15&'
          'order=viewCount&'
          'relevanceLanguage=id&'
          'key=$_apiKey',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final videoResponse = YoutubeApiResponse.fromJson(data);
        return await _enrichVideosWithStats(videoResponse.items);
      } else {
        throw Exception('Failed to load category videos: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching category videos: $e');
      return [];
    }
  }

  Future<List<YoutubeVideo>> searchVideos(String query) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/search?'
          'part=snippet&'
          'q=$query esports&'
          'type=video&'
          'maxResults=20&'
          'order=relevance&'
          'relevanceLanguage=id&'
          'key=$_apiKey',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final videoResponse = YoutubeApiResponse.fromJson(data);
        return await _enrichVideosWithStats(videoResponse.items);
      } else {
        throw Exception('Failed to search videos: ${response.statusCode}');
      }
    } catch (e) {
      print('Error searching videos: $e');
      return [];
    }
  }

  Future<List<YoutubeVideo>> _enrichVideosWithStats(List<YoutubeVideo> videos) async {
    if (videos.isEmpty) return videos;

    try {
      final videoIds = videos.map((v) => v.id).join(',');
      
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/videos?'
          'part=statistics,contentDetails&'
          'id=$videoIds&'
          'key=$_apiKey',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data['items'] as List;
        
        // Update videos dengan statistics
        return videos.map((video) {
          final stats = items.firstWhere(
            (item) => item['id'] == video.id,
            orElse: () => {'statistics': {}},
          );
          
          final statistics = stats['statistics'] ?? {};
          
          return YoutubeVideo(
            id: video.id,
            title: video.title,
            description: video.description,
            channelTitle: video.channelTitle,
            publishedAt: video.publishedAt,
            thumbnailUrl: video.thumbnailUrl,
            channelId: video.channelId,
            viewCount: int.parse(statistics['viewCount'] ?? '0'),
            likeCount: int.parse(statistics['likeCount'] ?? '0'),
            videoUrl: video.videoUrl,
          );
        }).toList();
      }
    } catch (e) {
      print('Error enriching videos: $e');
    }
    
    return videos;
  }

  List<YoutubeVideo> _getDummyVideos() {
    return [
      YoutubeVideo(
        id: 'dQw4w9WgXcQ',
        title: 'Final MPL ID Season 12 - RRQ vs ONIC Highlights',
        description: 'Highlight pertandingan seru final MPL ID Season 12 antara RRQ Hoshi vs ONIC Esports',
        channelTitle: 'MPL Indonesia',
        publishedAt: DateTime.now().subtract(const Duration(days: 1)),
        thumbnailUrl: 'https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
        channelId: 'UC4qN3hR5G3-b2vY5q5Q5J5w',
        viewCount: 1200000,
        likeCount: 45000,
        videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      ),
      YoutubeVideo(
        id: 'abcdef12345',
        title: 'EVOS Legends Training Camp Vlog',
        description: 'Behind the scenes training camp EVOS Legends untuk MPL Season 13',
        channelTitle: 'EVOS Esports',
        publishedAt: DateTime.now().subtract(const Duration(days: 3)),
        thumbnailUrl: 'https://img.youtube.com/vi/abcdef12345/maxresdefault.jpg',
        channelId: 'UCjZ4m2Q8-LMk2Q7pGkq5J5w',
        viewCount: 850000,
        likeCount: 32000,
        videoUrl: 'https://www.youtube.com/watch?v=abcdef12345',
      ),
      YoutubeVideo(
        id: 'xyz78901234',
        title: 'VALORANT Masters Tokyo 2024 - Day 1 Highlights',
        description: 'Kumpulan highlight terbaik dari hari pertama VALORANT Masters Tokyo 2024',
        channelTitle: 'VALORANT Esports',
        publishedAt: DateTime.now().subtract(const Duration(days: 5)),
        thumbnailUrl: 'https://img.youtube.com/vi/xyz78901234/maxresdefault.jpg',
        channelId: 'UCjZ4m2Q8-LMk2Q7pGkq5J5w',
        viewCount: 2300000,
        likeCount: 78000,
        videoUrl: 'https://www.youtube.com/watch?v=xyz78901234',
      ),
    ];
  }
}