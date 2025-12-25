import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/news_model.dart';

class BookmarkService {
  static const String _bookmarksKey = 'bookmarked_articles';

  Future<void> saveBookmark(NewsModel article) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookmarksJson = prefs.getStringList(_bookmarksKey) ?? [];

      // Hapus duplikat berdasarkan url sebelum menambah
      bookmarksJson.removeWhere((json) {
        try {
          final data = jsonDecode(json);
          return data['url'] == article.url;
        } catch (e) {
          return false;
        }
      });

      // Pastikan artikel memiliki URL sebelum menyimpan
      if (article.url == null || article.url!.isEmpty) {
        print('Error: Article URL is null or empty');
        return;
      }

      final articleJson = jsonEncode(article.toJson());
      bookmarksJson.add(articleJson);
      
      await prefs.setStringList(_bookmarksKey, bookmarksJson);
      print('Bookmark saved: ${article.title}');
    } catch (e) {
      print('Error saving bookmark: $e');
    }
  }

  Future<void> removeBookmark(NewsModel article) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookmarksJson = prefs.getStringList(_bookmarksKey) ?? [];

      bookmarksJson.removeWhere((json) {
        try {
          final data = jsonDecode(json);
          return data['url'] == article.url;
        } catch (e) {
          return false;
        }
      });

      await prefs.setStringList(_bookmarksKey, bookmarksJson);
      print('Bookmark removed: ${article.title}');
    } catch (e) {
      print('Error removing bookmark: $e');
    }
  }

  Future<List<NewsModel>> getBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookmarksJson = prefs.getStringList(_bookmarksKey) ?? [];
      
      print('Found ${bookmarksJson.length} bookmarks in storage');
      
      List<NewsModel> bookmarks = [];
      for (var json in bookmarksJson) {
        try {
          final data = jsonDecode(json);
          final article = NewsModel.fromJson(data);
          bookmarks.add(article);
          print('Loaded bookmark: ${article.title}');
        } catch (e) {
          print('Error parsing bookmark JSON: $e');
          continue;
        }
      }
      
      print('Successfully loaded ${bookmarks.length} bookmarks');
      return bookmarks;
    } catch (e) {
      print('Error getting bookmarks: $e');
      return [];
    }
  }

  Future<bool> isBookmarked(NewsModel article) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookmarksJson = prefs.getStringList(_bookmarksKey) ?? [];

      if (article.url == null) return false;

      for (var json in bookmarksJson) {
        try {
          final data = jsonDecode(json);
          if (data['url'] == article.url) {
            return true;
          }
        } catch (e) {
          continue;
        }
      }
      return false;
    } catch (e) {
      print('Error checking bookmark: $e');
      return false;
    }
  }
}