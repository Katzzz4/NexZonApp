import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'detail_news_screen.dart';
import 'detail_video_screen.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';
import '../services/news_service.dart';
import '../services/youtube_service.dart';
import '../models/news_model.dart';
import '../models/video_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final NewsService _newsService = NewsService();
  final YoutubeService _youtubeService = YoutubeService();

  bool _isSearching = false;
  bool _isLoading = false;
  int _searchTab = 0; // 0 = Artikel, 1 = Video
  List<NewsModel> _searchResultsNews = [];
  List<YoutubeVideo> _searchResultsVideos = [];

  // Dummy data untuk trending dan recent searches
  final List<String> _trendingTopics = [
    'MPL ID Season 12',
    'RRQ Hoshi',
    'EVOS Legends',
    'VALORANT Masters',
    'Free Fire World Series',
    'PUBG Mobile Pro League',
    'Onic Esports',
    'Alter Ego',
    'Aura Fire',
    'Bigetron Esports',
    'Mobile Legends',
    'Esports Indonesia',
    'Turnamen Internasional',
    'Player Profile',
    'Team Strategy',
  ];

  final List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      if (_searchFocusNode.hasFocus) {
        setState(() {
          _isSearching = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResultsNews = [];
        _searchResultsVideos = [];
        _isSearching = false;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _isLoading = true;
    });

    try {
      // Simpan ke recent searches
      if (!_recentSearches.contains(query)) {
        _recentSearches.insert(0, query);
        if (_recentSearches.length > 5) {
          _recentSearches.removeLast();
        }
      }

      // Fetch data dari API secara parallel
      final newsFuture = _newsService.searchEsportNews(query);
      final videosFuture = _youtubeService.searchVideos(query);

      final results = await Future.wait([newsFuture, videosFuture]);

      setState(() {
        _searchResultsNews = results[0] as List<NewsModel>;
        _searchResultsVideos = results[1] as List<YoutubeVideo>;
        _isLoading = false;
      });
    } catch (e) {
      print('Search error: $e');
      setState(() {
        _isLoading = false;
        // Fallback ke data dummy jika API error
        _searchResultsNews = _getDummyNewsResults(query);
        _searchResultsVideos = _getDummyVideoResults(query);
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _searchResultsNews = [];
      _searchResultsVideos = [];
      _isSearching = false;
      _isLoading = false;
    });
  }

  void _selectTrendingTopic(String topic) {
    _searchController.text = topic;
    _searchFocusNode.requestFocus();
    _performSearch(topic);
  }

  void _removeRecentSearch(String search) {
    setState(() {
      _recentSearches.remove(search);
    });
  }

  void _clearRecentSearches() {
    setState(() {
      _recentSearches.clear();
    });
  }

  List<NewsModel> _getDummyNewsResults(String query) {
    return [
      NewsModel(
        title: 'Hasil Pencarian: $query',
        description: 'Berita terkait dengan pencarian Anda tentang $query',
        imageUrl: 'https://images.unsplash.com/photo-1542751371-adc38448a05e?w=400',
        content: 'Konten berita tentang $query...',
        publishedAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        url: 'https://example.com/search/$query',
        author: 'Nexzon Esports',
      ),
      NewsModel(
        title: 'Update Terbaru tentang $query',
        description: 'Informasi terbaru seputar $query di dunia esports',
        imageUrl: 'https://images.unsplash.com/photo-1552820728-8b83bb6b773f?w=400',
        content: 'Update lengkap mengenai $query...',
        publishedAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        url: 'https://example.com/$query-news',
        author: 'Esports News',
      ),
    ];
  }

  List<YoutubeVideo> _getDummyVideoResults(String query) {
    return [
      YoutubeVideo(
        id: 'search1',
        title: 'Video Tutorial $query',
        description: 'Video tutorial lengkap tentang $query',
        channelTitle: 'Esports Tutorial',
        publishedAt: DateTime.now().subtract(const Duration(days: 1)),
        thumbnailUrl: 'https://img.youtube.com/vi/search1/maxresdefault.jpg',
        channelId: 'channel1',
        viewCount: 150000,
        likeCount: 5000,
        videoUrl: 'https://www.youtube.com/watch?v=search1',
      ),
      YoutubeVideo(
        id: 'search2',
        title: 'Highlight $query Terbaru',
        description: 'Highlight pertandingan $query terbaru',
        channelTitle: 'Esports Highlights',
        publishedAt: DateTime.now().subtract(const Duration(days: 3)),
        thumbnailUrl: 'https://img.youtube.com/vi/search2/maxresdefault.jpg',
        channelId: 'channel2',
        viewCount: 250000,
        likeCount: 8000,
        videoUrl: 'https://www.youtube.com/watch?v=search2',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final isLoggedIn = authService.currentUser != null;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor:  Color.fromARGB(255, 13, 19, 92),
        title: const Text('PENCARIAN'),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            'assets/images/Logo.jpg',
            height: 18, // Atur sesuai kebutuhan
            width: 18,
          ),
        ),
        actions: [
          if (_isSearching && _searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: _clearRecentSearches,
              tooltip: 'Hapus Riwayat',
            ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF2C2C2C),
                hintText: 'Cari berita, video, tim, player...',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: Icon(
                  Icons.search,
                  color: _isSearching ? Colors.blue : Colors.grey,
                ),
                suffixIcon: _isSearching
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_isLoading)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.grey),
                            onPressed: _clearSearch,
                          ),
                        ],
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 16,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
              ),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              onChanged: (value) {
                if (value.length >= 3) {
                  _performSearch(value);
                } else if (value.isEmpty) {
                  _clearSearch();
                }
              },
              onSubmitted: _performSearch,
            ),
          ),

          // Search Results or Trending Topics
          Expanded(
            child: _isSearching
                ? _buildSearchResults(isLoggedIn)
                : _buildTrendingTopics(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(bool isLoggedIn) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.blue,
        ),
      );
    }

    final hasNewsResults = _searchResultsNews.isNotEmpty;
    final hasVideoResults = _searchResultsVideos.isNotEmpty;

    if (!hasNewsResults && !hasVideoResults) {
      return _buildNoResults();
    }

    return Column(
      children: [
        // Search Tabs
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C2C),
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade800, width: 1),
            ),
          ),
          child: Row(
            children: [
              _buildSearchTab('ARTIKEL', 0, hasNewsResults),
              _buildSearchTab('VIDEO', 1, hasVideoResults),
            ],
          ),
        ),

        // Results
        Expanded(
          child: _searchTab == 0
              ? _buildNewsResults(isLoggedIn)
              : _buildVideoResults(isLoggedIn),
        ),
      ],
    );
  }

  Widget _buildSearchTab(String title, int index, bool hasResults) {
    final isActive = _searchTab == index;
    final count =
        index == 0 ? _searchResultsNews.length : _searchResultsVideos.length;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (hasResults) {
            setState(() {
              _searchTab = index;
            });
          }
        },
        child: Container(
          decoration: BoxDecoration(
            color: isActive ? Colors.blue : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: isActive ? Colors.blue : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isActive
                        ? Colors.white
                        : hasResults
                            ? Colors.grey
                            : Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '($count)',
                  style: TextStyle(
                    color: isActive
                        ? Colors.white
                        : hasResults
                            ? Colors.grey
                            : Colors.grey.shade600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNewsResults(bool isLoggedIn) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _searchResultsNews.length,
      itemBuilder: (context, index) {
        final article = _searchResultsNews[index];
        final isPremium = index < 2 && !isLoggedIn; // Contoh premium content

        return _buildNewsCard(article, index, isPremium, isLoggedIn);
      },
    );
  }

  Widget _buildVideoResults(bool isLoggedIn) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _searchResultsVideos.length,
      itemBuilder: (context, index) {
        final video = _searchResultsVideos[index];
        final isPremium = index < 2 && !isLoggedIn; // Contoh premium content

        return _buildVideoCard(video, index, isPremium, isLoggedIn);
      },
    );
  }

  Widget _buildNewsCard(
      NewsModel article, int index, bool isPremium, bool isLoggedIn) {
    return GestureDetector(
      onTap: () {
        if (isPremium && !isLoggedIn) {
          _showPremiumDialog();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailNewsScreen(article: article),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isPremium ? Colors.amber.shade700 : Colors.transparent,
            width: isPremium ? 2 : 0,
          ),
        ),
        child: Column(
          children: [
            // Premium Badge
            if (isPremium)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.amber.shade700,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.white),
                    const SizedBox(width: 6),
                    const Text(
                      'KONTEN PREMIUM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _showPremiumDialog,
                      child: const Text(
                        'LOGIN UNTUK AKSES',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail
                Container(
                  width: 100,
                  height: 100,
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade800,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: article.imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: article.imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey.shade800,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey.shade800,
                              child: const Icon(
                                Icons.article,
                                color: Colors.grey,
                                size: 40,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.article,
                            color: Colors.grey,
                            size: 40,
                          ),
                  ),
                ),

                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 12,
                      right: 12,
                      bottom: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.title,
                          style: TextStyle(
                            color: isPremium && !isLoggedIn
                                ? Colors.grey.shade600
                                : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          article.description,
                          style: TextStyle(
                            color: isPremium && !isLoggedIn
                                ? Colors.grey.shade700
                                : Colors.grey.shade400,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (article.author != null)
                              Text(
                                article.author!,
                                style: TextStyle(
                                  color: isPremium && !isLoggedIn
                                      ? Colors.grey.shade700
                                      : Colors.grey.shade500,
                                  fontSize: 11,
                                ),
                              ),
                            if (article.author != null)
                              const SizedBox(width: 8),
                            Text(
                              article.formattedDate,
                              style: TextStyle(
                                color: isPremium && !isLoggedIn
                                    ? Colors.grey.shade700
                                    : Colors.grey.shade600,
                                fontSize: 11,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 14,
                              color: isPremium && !isLoggedIn
                                  ? Colors.grey.shade700
                                  : Colors.grey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoCard(
      YoutubeVideo video, int index, bool isPremium, bool isLoggedIn) {
    return GestureDetector(
      onTap: () {
        if (isPremium && !isLoggedIn) {
          _showPremiumDialog();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailVideoScreen(video: video),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isPremium ? Colors.amber.shade700 : Colors.transparent,
            width: isPremium ? 2 : 0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Premium Badge
            if (isPremium)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.amber.shade700,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.white),
                    const SizedBox(width: 6),
                    const Text(
                      'VIDEO PREMIUM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _showPremiumDialog,
                      child: const Text(
                        'LOGIN UNTUK AKSES',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Thumbnail
            Stack(
              children: [
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(isPremium ? 0 : 12),
                      topRight: Radius.circular(isPremium ? 0 : 12),
                      bottomLeft: const Radius.circular(12),
                      bottomRight: const Radius.circular(12),
                    ),
                    color: Colors.grey.shade800,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(isPremium ? 0 : 12),
                      topRight: Radius.circular(isPremium ? 0 : 12),
                      bottomLeft: const Radius.circular(12),
                      bottomRight: const Radius.circular(12),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: video.thumbnailUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey.shade800,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey.shade800,
                        child: const Center(
                          child: Icon(
                            Icons.videocam_off,
                            color: Colors.grey,
                            size: 50,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Play Button Overlay
                Positioned.fill(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.play_arrow,
                        color: isPremium && !isLoggedIn
                            ? Colors.grey.shade600
                            : Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                ),
                // Duration
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '15:30',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Video Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    style: TextStyle(
                      color: isPremium && !isLoggedIn
                          ? Colors.grey.shade600
                          : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Channel Info
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade800,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white70,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              video.channelTitle,
                              style: TextStyle(
                                color: isPremium && !isLoggedIn
                                    ? Colors.grey.shade700
                                    : Colors.grey.shade400,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${video.formattedViews} • ${video.formattedDate}',
                              style: TextStyle(
                                color: isPremium && !isLoggedIn
                                    ? Colors.grey.shade700
                                    : Colors.grey.shade500,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.more_vert,
                        color: isPremium && !isLoggedIn
                            ? Colors.grey.shade700
                            : Colors.grey,
                        size: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResults() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          const Text(
            'Tidak Ada Hasil Ditemukan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            'Tidak ada hasil untuk "${_searchController.text}".\nCoba kata kunci lain atau lihat topik trending di bawah.',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          // Suggestions
          const Text(
            'Coba cari dengan:',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _trendingTopics.take(5).map((topic) {
              return ActionChip(
                label: Text(topic),
                backgroundColor: const Color(0xFF2C2C2C),
                labelStyle: const TextStyle(color: Colors.white),
                onPressed: () => _selectTrendingTopic(topic),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendingTopics() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent Searches
          if (_recentSearches.isNotEmpty) ...[
            Row(
              children: [
                const Text(
                  'PENCARIAN TERBARU',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _clearRecentSearches,
                  child: const Text(
                    'Hapus Semua',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              children: _recentSearches.map((search) {
                return ListTile(
                  leading: const Icon(
                    Icons.history,
                    color: Colors.grey,
                    size: 20,
                  ),
                  title: Text(
                    search,
                    style: const TextStyle(color: Colors.white),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.grey,
                      size: 16,
                    ),
                    onPressed: () => _removeRecentSearch(search),
                  ),
                  onTap: () => _selectTrendingTopic(search),
                  contentPadding: EdgeInsets.zero,
                  minLeadingWidth: 0,
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Divider(color: Colors.grey),
            const SizedBox(height: 24),
          ],

          // Trending Topics
          const Text(
            'TRENDING SEKARANG',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Topik paling populer di Nexzon Esports',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _trendingTopics.length,
            itemBuilder: (context, index) {
              final topic = _trendingTopics[index];
              final isHot = index < 3;
              final trendIcon = isHot ? Icons.local_fire_department : null;
              final trendColor = isHot ? Colors.orange : Colors.blue;

              return Card(
                color: const Color(0xFF2C2C2C),
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: trendColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: trendIcon != null
                          ? Icon(trendIcon, color: trendColor, size: 24)
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: trendColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  title: Text(
                    topic,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    '${1000 + index * 200} konten',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.trending_up,
                    color: Colors.green,
                  ),
                  onTap: () => _selectTrendingTopic(topic),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              );
            },
          ),

          // Categories
          const SizedBox(height: 32),
          const Text(
            'KATEGORI POPULER',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _buildCategoryCard(
                'Mobile Legends',
                Icons.smartphone,
                Colors.blue,
              ),
              _buildCategoryCard(
                'PC Games',
                Icons.computer,
                Colors.green,
              ),
              _buildCategoryCard(
                'Turnamen',
                Icons.emoji_events,
                Colors.amber,
              ),
              _buildCategoryCard(
                'Player Profile',
                Icons.people,
                Colors.purple,
              ),
              _buildCategoryCard(
                'Team Strategy',
                Icons.psychology,
                Colors.red,
              ),
              _buildCategoryCard(
                'Live Stream',
                Icons.live_tv,
                Colors.pink,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String title, IconData icon, Color color) {
    return GestureDetector(
      onTap: () => _selectTrendingTopic(title),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade800),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color),
            ),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPremiumDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.star, color: Colors.amber),
            SizedBox(width: 8),
            Text(
              'Konten Premium',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nikmati akses tak terbatas ke konten eksklusif dengan login ke akun Anda.',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 8),
            Text(
              'Fitur Premium:',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 16),
                SizedBox(width: 8),
                Text(
                  'Konten eksklusif',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 16),
                SizedBox(width: 8),
                Text(
                  'Tanpa iklan',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 16),
                SizedBox(width: 8),
                Text(
                  'Download video',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'NANTI',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>  LoginScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('LOGIN SEKARANG'),
          ),
        ],
      ),
    );
  }
}