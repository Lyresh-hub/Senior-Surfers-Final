import 'dart:convert';
import 'package:http/http.dart' as http;

class NewsService {
  static const String _apiKey = 'f673f04f50ce4e46950f0e5225972e88';
  static const String _baseUrl = 'https://newsapi.org/v2';

  /// Fetch news from Philippines
  /// Uses /everything endpoint because free tier has limited country support
  Future<List<NewsArticle>> fetchNews({
    String? query,
    String? category,
    int pageSize = 20,
  }) async {
    try {
      // Build search query for Philippines news
      String searchQuery;

      if (query != null && query.isNotEmpty) {
        // User search with Philippines context
        searchQuery = '$query (Philippines OR Philippine OR Manila)';
      } else if (category != null && category != 'all') {
        // Category-specific Philippines news
        String categoryKeywords = _getCategoryKeywords(category);
        searchQuery = 'Philippines $categoryKeywords';
      } else {
        // General Philippines news
        searchQuery =
            '(Philippines OR Philippine OR Manila) (news OR latest OR breaking)';
      }

      final endpoint =
          '$_baseUrl/everything?q=$searchQuery&language=en&sortBy=publishedAt&pageSize=$pageSize&apiKey=$_apiKey';

      print('📰 Fetching Philippines news from NewsAPI...');
      print('🔍 Search: $searchQuery');

      final response = await http.get(Uri.parse(endpoint));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'ok' && data['articles'] != null) {
          final articles = (data['articles'] as List)
              .map((article) => NewsArticle.fromNewsApiJson(article))
              .where((article) => _isPhilippineRelated(article))
              .toList();

          print('✅ Loaded ${articles.length} Philippine articles');

          // Print sources for debugging
          if (articles.isNotEmpty) {
            final sources = articles.map((a) => a.sourceName).toSet();
            print('📰 Sources: ${sources.join(", ")}');
          }

          return articles;
        } else {
          print('⚠️ No articles in response');
          return [];
        }
      } else if (response.statusCode == 401) {
        print('❌ API Error: Invalid API key');
        throw Exception('Invalid API key. Please check your NewsAPI key.');
      } else if (response.statusCode == 426) {
        print('⚠️ Upgrade required for this feature');
        // Try simpler fallback
        return _fetchSimpleFallback(pageSize);
      } else if (response.statusCode == 429) {
        print('❌ API Error: Rate limit exceeded');
        throw Exception('Rate limit exceeded. Please try again later.');
      } else {
        print('❌ API Error: ${response.statusCode}');
        print('Response: ${response.body}');
        throw Exception('Failed to load news: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching news: $e');
      throw Exception('Failed to fetch news: $e');
    }
  }

  /// Get category-specific search keywords
  String _getCategoryKeywords(String category) {
    switch (category.toLowerCase()) {
      case 'general':
        return 'government politics senate congress';
      case 'business':
        return 'business economy PSE stock market trade BPO';
      case 'entertainment':
        return 'entertainment showbiz celebrity ABS-CBN GMA movies';
      case 'health':
        return 'health medical hospital DOH healthcare';
      case 'science':
        return 'science research technology DOST innovation';
      case 'sports':
        return 'sports basketball PBA Gilas Pilipinas boxing Pacquiao';
      case 'technology':
        return 'technology tech digital startup innovation IT';
      default:
        return 'news latest';
    }
  }

  /// Filter: Check if article is actually about Philippines
  bool _isPhilippineRelated(NewsArticle article) {
    final text = '${article.title} ${article.description ?? ''}'.toLowerCase();

    // Must contain at least one Philippine-related keyword
    final keywords = [
      'philippines',
      'philippine',
      'manila',
      'filipino',
      'filipina',
      'duterte',
      'marcos',
      'bongbong',
      'sara',
      'quezon',
      'cebu',
      'davao',
      'senate',
      'congress',
      'ph ',
      ' ph,',
      'pba',
      'gilas',
      'manny pacquiao',
      'pacman',
      'peso',
      'doh',
      'dost',
    ];

    return keywords.any((keyword) => text.contains(keyword));
  }

  /// Simple fallback for when complex queries don't work
  Future<List<NewsArticle>> _fetchSimpleFallback(int pageSize) async {
    try {
      final endpoint =
          '$_baseUrl/everything?q=Philippines&language=en&sortBy=publishedAt&pageSize=$pageSize&apiKey=$_apiKey';

      print('🔄 Using fallback search: Philippines');

      final response = await http.get(Uri.parse(endpoint));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'ok' && data['articles'] != null) {
          final articles = (data['articles'] as List)
              .map((article) => NewsArticle.fromNewsApiJson(article))
              .toList();

          print('✅ Loaded ${articles.length} articles from fallback');
          return articles;
        }
      }

      print('⚠️ Fallback returned no results');
      return [];
    } catch (e) {
      print('❌ Fallback failed: $e');
      return [];
    }
  }

  /// Fetch top headlines (uses same logic as fetchNews)
  Future<List<NewsArticle>> fetchTopHeadlines({
    String country = 'ph',
    String? category,
  }) async {
    return fetchNews(category: category);
  }

  /// Search news by keyword
  Future<List<NewsArticle>> searchNews(String query) async {
    return fetchNews(query: query);
  }
}

/// News Article Model
class NewsArticle {
  final String? author;
  final String title;
  final String? description;
  final String url;
  final String? urlToImage;
  final DateTime publishedAt;
  final String? content;
  final String? sourceName;

  NewsArticle({
    this.author,
    required this.title,
    this.description,
    required this.url,
    this.urlToImage,
    required this.publishedAt,
    this.content,
    this.sourceName,
  });

  /// Factory for NewsAPI format
  factory NewsArticle.fromNewsApiJson(Map<String, dynamic> json) {
    return NewsArticle(
      author: json['author'],
      title: json['title'] ?? 'No Title',
      description: json['description'],
      url: json['url'] ?? '',
      urlToImage: json['urlToImage'],
      publishedAt: json['publishedAt'] != null
          ? DateTime.parse(json['publishedAt'])
          : DateTime.now(),
      content: json['content'],
      sourceName: json['source']?['name'],
    );
  }

  /// Get time ago string
  String getTimeAgo() {
    final now = DateTime.now();
    final difference = now.difference(publishedAt);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
