class YoutubeVideo {
  final String id;
  final String title;
  final String description;
  final String channelTitle;
  final DateTime publishedAt;
  final String thumbnailUrl;
  final String channelId;
  final int viewCount;
  final int likeCount;
  final String videoUrl;

  YoutubeVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.channelTitle,
    required this.publishedAt,
    required this.thumbnailUrl,
    required this.channelId,
    required this.viewCount,
    required this.likeCount,
    required this.videoUrl,
  });

  factory YoutubeVideo.fromJson(Map<String, dynamic> json) {
    return YoutubeVideo(
      id: json['id']['videoId'] ?? '',
      title: json['snippet']['title'] ?? '',
      description: json['snippet']['description'] ?? '',
      channelTitle: json['snippet']['channelTitle'] ?? '',
      publishedAt: DateTime.parse(json['snippet']['publishedAt'] ?? DateTime.now().toString()),
      thumbnailUrl: json['snippet']['thumbnails']['high']['url'] ?? '',
      channelId: json['snippet']['channelId'] ?? '',
      viewCount: 0, // YouTube API perlu request terpisah
      likeCount: 0,  // YouTube API perlu request terpisah
      videoUrl: 'https://www.youtube.com/watch?v=${json['id']['videoId']}',
    );
  }

  String get formattedViews {
    if (viewCount >= 1000000) {
      return '${(viewCount / 1000000).toStringAsFixed(1)}M views';
    } else if (viewCount >= 1000) {
      return '${(viewCount / 1000).toStringAsFixed(1)}K views';
    }
    return '$viewCount views';
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(publishedAt);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} tahun lalu';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} bulan lalu';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} hari lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam lalu';
    } else {
      return '${difference.inMinutes} menit lalu';
    }
  }
}

class YoutubeApiResponse {
  final List<YoutubeVideo> items;
  final String nextPageToken;

  YoutubeApiResponse({
    required this.items,
    required this.nextPageToken,
  });

  factory YoutubeApiResponse.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List)
        .map((item) => YoutubeVideo.fromJson(item))
        .toList();

    return YoutubeApiResponse(
      items: items,
      nextPageToken: json['nextPageToken'] ?? '',
    );
  }
}