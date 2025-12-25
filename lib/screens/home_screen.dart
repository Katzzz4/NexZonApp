import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'login_screen.dart';
import 'detail_news_screen.dart';
import 'bookmarks_screen.dart';
import '../services/auth_service.dart';
import '../services/news_service.dart';
import '../services/bookmark_service.dart';
import 'package:share_plus/share_plus.dart';
import '../models/news_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;
  late Future<List<NewsModel>> latestNews;
  final NewsService _newsService = NewsService();
  final BookmarkService _bookmarkService = BookmarkService();

  List<String> selectedInterests = [];
  bool isLoadingMore = false;
  int currentPage = 1;

  @override
  void initState() {
    super.initState();
    latestNews = _newsService.fetchEsportNews(page: 1);
  }

  Future<void> _refreshNews() async {
    setState(() {
      currentPage = 1;
      latestNews = _newsService.fetchEsportNews(page: 1);
    });
  }

  Future<void> _loadMoreNews() async {
    if (isLoadingMore) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final moreNews =
          await _newsService.fetchEsportNews(page: currentPage + 1);

      setState(() {
        currentPage++;
        // Gabungkan dengan data yang sudah ada
        latestNews = latestNews.then((existingNews) {
          // Pastikan existingNews tidak null
          final existing = existingNews ?? [];
          return Future.value([...existing, ...moreNews]);
        });
        isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        isLoadingMore = false;
      });
      print('Error loading more news: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final isLoggedIn = authService.currentUser != null;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 13, 19, 92),
        title: const Text('NEXZON'),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            'assets/images/Logo.jpg',
            height: 18, // Atur sesuai kebutuhan
            width: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshNews,
            tooltip: 'Refresh',
          ),
          if (isLoggedIn)
            IconButton(
              icon: const Icon(Icons.bookmark_border),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const BookmarksScreen()),
                );
                setState(() {}); // Untuk refresh HomeScreen jika perlu
              },
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshNews,
        backgroundColor: const Color(0xFF1E1E1E),
        color: Color.fromARGB(255, 13, 19, 92),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.only(top: 12), // Atur sesuai kebutuhan
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tab Menu
                _buildTabMenu(),
                const SizedBox(height: 20),

                // Content berdasarkan tab
                if (selectedTab == 0) _buildLatestNews(),
                if (selectedTab == 1) _buildTopNews(),
                if (selectedTab == 2) _buildForYou(isLoggedIn),

                // Load More Button
                if (selectedTab == 0) _buildLoadMoreButton(),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabMenu() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildTabButton("TERBARU", 0),
          _buildTabButton("TERPOPULER", 1),
          _buildTabButton("FOR YOU", 2),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    bool active = selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? Color.fromARGB(255, 13, 19, 92) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border:
              active ? null : Border.all(color: Colors.grey.shade700, width: 1),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: active ? Colors.white : Colors.grey,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildLatestNews() {
    return FutureBuilder<List<NewsModel>>(
      future: latestNews,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(50),
            child: Center(
              child: CircularProgressIndicator(
                color: Colors.blue,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 50),
                  const SizedBox(height: 10),
                  const Text(
                    "Gagal memuat berita",
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _refreshNews,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final articles = snapshot.data ?? [];

        if (articles.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text(
                "Tidak ada berita tersedia",
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "BERITA ESPORTS TERBARU",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...articles.map((e) => _buildNewsCard(e)),
          ],
        );
      },
    );
  }

  Widget _buildTopNews() {
    // Karena fetchTopEsportNews tidak ada, kita gunakan fetchEsportNews dengan sorting berbeda
    return FutureBuilder<List<NewsModel>>(
      future: _newsService.fetchEsportNews(page: 1),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || snapshot.data == null) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text(
                "Gagal memuat berita terpopuler",
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        final articles = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "BERITA ESPORTS TERPOPULER",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...articles.take(10).map((article) => _buildNewsCard(article)),
          ],
        );
      },
    );
  }

  Widget _buildForYou(bool isLoggedIn) {
    if (!isLoggedIn) {
      return Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            const Icon(
              Icons.person_outline,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 20),
            const Text(
              "LOGIN UNTUK MENGAKSES FOR YOU",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Personalize your news feed by logging in",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 13, 19, 92),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                "LOGIN SEKARANG",
                style: TextStyle(fontSize: 14, color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    // Jika belum memilih minimal 3 minat, tampilkan pemilihan minat
    if (selectedInterests.length < 3) {
      return _buildInterestSelection();
    }

    // Tampilkan berita berdasarkan minat
    return FutureBuilder<List<NewsModel>>(
      future: _newsService.fetchEsportNews(page: 1),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(
              child: Text(
            "Error loading personalized news",
            style: TextStyle(color: Colors.white),
          ));
        }

        final articles = snapshot.data ?? [];

        // Filter artikel berdasarkan minat yang dipilih
        final filteredArticles = articles.where((article) {
          final title = article.title.toLowerCase();
          return selectedInterests
              .any((interest) => title.contains(interest.toLowerCase()));
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "BERITA SESUAI MINAT ANDA",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (filteredArticles.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    "Belum ada berita untuk minat Anda",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ...filteredArticles.map((article) => _buildNewsCard(article)),
          ],
        );
      },
    );
  }

  Widget _buildInterestSelection() {
    final interests = [
      'Mobile Legends',
      'VALORANT',
      'Free Fire',
      'PUBG Mobile',
      'Dota 2',
      'League of Legends',
      'CS:GO',
      'Turnamen',
      'Player Profile',
      'Team News',
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "PILIH MINAT ANDA",
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Pilih minimal 3 topik yang Anda minati untuk mendapatkan rekomendasi berita yang lebih personal",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: interests.map((interest) {
              final isSelected = selectedInterests.contains(interest);

              return FilterChip(
                label: Text(interest),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      selectedInterests.add(interest);
                    } else {
                      selectedInterests.remove(interest);
                    }
                  });
                },
                backgroundColor: Colors.grey.shade800,
                selectedColor: Colors.blue,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                ),
                showCheckmark: true,
                checkmarkColor: Colors.white,
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          if (selectedInterests.length < 3)
            const Text(
              'Pilih minimal 3 minat!',
              style: TextStyle(color: Colors.redAccent, fontSize: 14),
            ),
          ElevatedButton(
            onPressed: selectedInterests.length >= 3
                ? () {
                    // Simpan preferensi minat
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Berhasil menyimpan ${selectedInterests.length} minat'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    setState(() {}); // Untuk menampilkan berita setelah simpan
                  }
                : null,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Text('SIMPAN MINAT'),
          ),
        ],
      ),
    );
  }

  Widget _buildNewsCard(NewsModel article) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final isLoggedIn = authService.currentUser != null;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailNewsScreen(article: article),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Image
            if (article.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: CachedNetworkImage(
                  imageUrl: article.imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 180,
                    color: Colors.grey.shade800,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 180,
                    color: Colors.grey.shade800,
                    child: const Icon(
                      Icons.image_not_supported,
                      color: Colors.grey,
                      size: 50,
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    article.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Description
                  Text(
                    article.description,
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 14,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // Metadata
                  Row(
                    children: [
                      // Author and Date
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (article.author != null)
                              Text(
                                article.author!,
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                ),
                              ),
                            Text(
                              article.formattedDate,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Action Buttons
                      if (isLoggedIn)
                        FutureBuilder<bool>(
                          future: _bookmarkService.isBookmarked(article),
                          builder: (context, snapshot) {
                            final isBookmarked = snapshot.data ?? false;
                            return IconButton(
                              icon: Icon(
                                isBookmarked
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                color:
                                    isBookmarked ? Colors.amber : Colors.grey,
                              ),
                              onPressed: () async {
                                if (isBookmarked) {
                                  await _bookmarkService
                                      .removeBookmark(article);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          '"${article.title}" dihapus dari bookmark'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                } else {
                                  await _bookmarkService.saveBookmark(article);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          '"${article.title}" ditambahkan ke bookmark'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                                setState(() {}); // Refresh icon
                              },
                            );
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.share, color: Colors.grey),
                        onPressed: () {
                          _shareArticle(article);
                        },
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

  Widget _buildLoadMoreButton() {
    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ElevatedButton(
          onPressed: _loadMoreNews,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color.fromARGB(255, 13, 19, 92),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          ),
          child: const Text('Muat Lebih Banyak'),
        ),
      ),
    );
  }

  void _bookmarkArticle(NewsModel article) async {
    await _bookmarkService.saveBookmark(article);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${article.title}" ditambahkan ke bookmark'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _shareArticle(NewsModel article) {
    final url = article.url ?? '';
    final text = '${article.title}\n\n${article.description}\n\n$url';
    Share.share(text);
  }
}
