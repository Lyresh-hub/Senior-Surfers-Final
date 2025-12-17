import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'providers/font_size_provider.dart';
import 'providers/language_provider.dart';
import 'dashboardsidebar.dart';
import 'services/tts_service.dart';
import 'services/news_service.dart';
import 'news_article_view.dart';

class NewsPagee extends StatefulWidget {
  const NewsPagee({super.key});

  @override
  State<NewsPagee> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPagee>
    with SingleTickerProviderStateMixin {
  final _supabase = Supabase.instance.client;
  final _newsService = NewsService();
  final _searchController = TextEditingController();

  List<NewsArticle> _articles = [];
  bool _isLoading = true;
  bool _isTtsEnabled = false;
  String _currentLanguage = 'English';
  String _selectedCategory = 'all';
  String? _errorMessage;

  late TabController _tabController;

  // Translation maps
  final Map<String, Map<String, String>> _translations = {
    // Page title and headers
    'news': {'English': 'News', 'Tagalog': 'Balita'},
    'local_news': {'English': 'Local News', 'Tagalog': 'Lokal na Balita'},
    'philippines_news': {
      'English': 'Philippines News',
      'Tagalog': 'Balita sa Pilipinas'
    },
    'news_description': {
      'English': 'Stay updated with the latest news from the Philippines',
      'Tagalog': 'Manatiling updated sa pinakabagong balita mula Pilipinas'
    },

    // Search tooltip
    'search_tooltip': {
      'English': 'Search for latest news',
      'Tagalog': 'Maghanap ng pinakabagong balita'
    },

    // Categories
    'all': {'English': 'All', 'Tagalog': 'Lahat'},
    'general': {'English': 'General', 'Tagalog': 'Pangkalahatan'},
    'business': {'English': 'Business', 'Tagalog': 'Negosyo'},
    'entertainment': {'English': 'Entertainment', 'Tagalog': 'Libangan'},
    'health': {'English': 'Health', 'Tagalog': 'Kalusugan'},
    'science': {'English': 'Science', 'Tagalog': 'Agham'},
    'sports': {'English': 'Sports', 'Tagalog': 'Palakasan'},
    'technology': {'English': 'Technology', 'Tagalog': 'Teknolohiya'},

    // Search and actions
    'search_news': {
      'English': 'Search news...',
      'Tagalog': 'Maghanap ng balita...'
    },
    'search': {'English': 'Search', 'Tagalog': 'Maghanap'},
    'refresh': {'English': 'Refresh', 'Tagalog': 'I-refresh'},
    'read_more': {'English': 'Read More', 'Tagalog': 'Magbasa Pa'},
    'share': {'English': 'Share', 'Tagalog': 'I-share'},
    'open_article': {
      'English': 'Open Article',
      'Tagalog': 'Buksan ang Artikulo'
    },

    // Status messages
    'loading': {
      'English': 'Loading news...',
      'Tagalog': 'Naglo-load ng balita...'
    },
    'no_news': {
      'English': 'No news available',
      'Tagalog': 'Walang available na balita'
    },
    'no_news_message': {
      'English': 'Try refreshing or changing the category',
      'Tagalog': 'Subukan mag-refresh o palitan ang kategorya'
    },
    'error_loading': {
      'English': 'Error loading news',
      'Tagalog': 'May error sa pag-load ng balita'
    },
    'try_again': {'English': 'Try Again', 'Tagalog': 'Subukan Muli'},
    'pull_to_refresh': {
      'English': 'Pull to refresh',
      'Tagalog': 'I-pull para mag-refresh'
    },

    // Article details
    'published': {'English': 'Published', 'Tagalog': 'Nai-publish'},
    'by': {'English': 'by', 'Tagalog': 'ni'},
    'source': {'English': 'Source:', 'Tagalog': 'Pinagmulan:'},

    // TTS messages
    'reading': {'English': 'Reading:', 'Tagalog': 'Binabasa:'},
    'tts_on': {'English': 'TTS On', 'Tagalog': 'TTS Naka-on'},
    'enable_tts': {
      'English': 'Enable "Read Text Aloud" in Settings to use this feature',
      'Tagalog':
          'I-enable ang "Basahin ang Teksto" sa Settings para magamit ito'
    },
    'settings': {'English': 'Settings', 'Tagalog': 'Mga Setting'},
  };

  final List<String> _categories = [
    'all',
    'general',
    'business',
    'entertainment',
    'health',
    'science',
    'sports',
    'technology',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _selectedCategory = _categories[_tabController.index];
        });
        _loadNews();
      }
    });
    _loadLanguagePreference();
    _loadTtsPreference();
    _loadNews();

    // Add listener to search controller for clear button visibility
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Translation helper
  String _t(String key) {
    return _translations[key]?[_currentLanguage] ?? key;
  }

  // Load language preference
  Future<void> _loadLanguagePreference() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final response = await _supabase
            .from('users')
            .select('preferred_language')
            .eq('id', user.id)
            .single();

        if (mounted) {
          setState(() {
            _currentLanguage = response['preferred_language'] ?? 'English';
          });
        }
      }
    } catch (e) {
      print('Error loading language preference: $e');
    }
  }

  // Load TTS preference
  Future<void> _loadTtsPreference() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final response = await _supabase
            .from('users')
            .select('tts_enabled')
            .eq('id', user.id)
            .single();

        setState(() {
          _isTtsEnabled = response['tts_enabled'] ?? false;
        });
      }
    } catch (e) {
      print('Error loading TTS preference: $e');
    }
  }

  // Load news articles
  Future<void> _loadNews() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      List<NewsArticle> articles;

      // Load Philippines headlines for all categories
      if (_selectedCategory == 'all') {
        articles = await _newsService.fetchTopHeadlines();
      } else {
        articles = await _newsService.fetchTopHeadlines(
          category: _selectedCategory,
        );
      }

      setState(() {
        _articles = articles;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Search news
  Future<void> _searchNews(String query) async {
    if (query.isEmpty) {
      _loadNews();
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final articles = await _newsService.searchNews(query);
      setState(() {
        _articles = articles;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Speak text
  Future<void> _speakText(String text) async {
    if (_isTtsEnabled && text.isNotEmpty) {
      await TTSService().speak(text);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.volume_up, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_t('reading')} ${text.length > 30 ? text.substring(0, 30) + "..." : text}',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: Color(0xFF27445D),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else if (!_isTtsEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.volume_off, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _t('enable_tts'),
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.orange.shade600,
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: _t('settings'),
              textColor: Colors.white,
              onPressed: () => context.go('/settingsD'),
            ),
          ),
        );
      }
    }
  }

  // Open article in internal viewer
  void _openArticle(NewsArticle article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NewsArticleView(article: article),
      ),
    );
  }

  // Long press text widget
  Widget _buildLongPressText({
    required String text,
    required TextStyle style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return GestureDetector(
      onLongPress: () => _speakText(text),
      child: Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FontSizeProvider>(
      builder: (context, fontProvider, child) {
        return SidebarLayoutWrapper(
          currentPage: '/news',
          pageTitle: _t('news'),
          child: Stack(
            children: [
              Column(
                children: [
                  // Header with search
                  _buildHeader(),

                  // Category tabs
                  _buildCategoryTabs(),

                  // News content
                  Expanded(
                    child: _buildContent(),
                  ),
                ],
              ),

              // TTS Indicator
              if (_isTtsEnabled)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(0xFF27445D),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.volume_up, size: 16, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          _t('tts_on'),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Tooltip(
        message: _t('search_tooltip'),
        child: TextField(
          controller: _searchController,
          onSubmitted: _searchNews,
          style: TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: _t('search_news'),
            hintStyle: TextStyle(color: Colors.grey.shade500),
            prefixIcon: Icon(Icons.search, color: Color(0xFF27445D), size: 24),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear, color: Colors.grey.shade600),
                    onPressed: () {
                      _searchController.clear();
                      _loadNews();
                      setState(() {});
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Color(0xFF27445D), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorColor: Color(0xFF27445D),
        labelColor: Color(0xFF27445D),
        unselectedLabelColor: Colors.grey,
        tabs: _categories.map((category) => Tab(text: _t(category))).toList(),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(_t('loading')),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text(
              _t('error_loading'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(_errorMessage!, textAlign: TextAlign.center),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadNews,
              icon: Icon(Icons.refresh),
              label: Text(_t('try_again')),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF27445D),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (_articles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.newspaper, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              _t('no_news'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(_t('no_news_message')),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadNews,
              icon: Icon(Icons.refresh),
              label: Text(_t('refresh')),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF27445D),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNews,
      color: Color(0xFF27445D),
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        itemCount: _articles.length,
        itemBuilder: (context, index) {
          final article = _articles[index];
          return _buildNewsCard(article);
        },
      ),
    );
  }

  Widget _buildNewsCard(NewsArticle article) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _openArticle(article),
        onLongPress: () =>
            _speakText('${article.title}. ${article.description ?? ""}'),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with overlay gradient
            if (article.urlToImage != null)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                    child: CachedNetworkImage(
                      imageUrl: article.urlToImage!,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 220,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.grey.shade200,
                              Colors.grey.shade300
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF27445D)),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 220,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.grey.shade200,
                              Colors.grey.shade300
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_not_supported,
                                size: 48, color: Colors.grey.shade400),
                            SizedBox(height: 8),
                            Text(
                              'No Image',
                              style: TextStyle(
                                  color: Colors.grey.shade600, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Source badge on image
                  if (article.sourceName != null)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Color(0xFF27445D).withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.newspaper,
                                size: 14, color: Colors.white),
                            SizedBox(width: 6),
                            Text(
                              article.sourceName!,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // TTS indicator badge
                  if (_isTtsEnabled)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(Icons.volume_up,
                            size: 16, color: Colors.white),
                      ),
                    ),
                ],
              ),

            // No image fallback
            if (article.urlToImage == null)
              Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF27445D).withOpacity(0.1),
                      Color(0xFF27445D).withOpacity(0.05)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.article,
                          size: 40, color: Color(0xFF27445D).withOpacity(0.5)),
                      SizedBox(height: 8),
                      if (article.sourceName != null)
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Color(0xFF27445D),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            article.sourceName!,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

            // Content section
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time and TTS indicator
                  Row(
                    children: [
                      Icon(Icons.schedule,
                          size: 14, color: Colors.grey.shade600),
                      SizedBox(width: 4),
                      Text(
                        article.getTimeAgo(),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Spacer(),
                      if (_isTtsEnabled)
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.shade200),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.touch_app,
                                  size: 12, color: Colors.amber.shade700),
                              SizedBox(width: 4),
                              Text(
                                'Long press to listen',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.amber.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 12),

                  // Title with better typography
                  _buildLongPressText(
                    text: article.title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1a1a1a),
                      height: 1.3,
                      letterSpacing: -0.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Description with better styling
                  if (article.description != null &&
                      article.description!.isNotEmpty) ...[
                    SizedBox(height: 12),
                    _buildLongPressText(
                      text: article.description!,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  SizedBox(height: 16),

                  // Divider
                  Divider(color: Colors.grey.shade200, thickness: 1),

                  SizedBox(height: 12),

                  // Read more button with better design
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Source badge (if image didn't have it)
                      if (article.urlToImage == null &&
                          article.sourceName != null)
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Color(0xFF27445D).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.newspaper,
                                  size: 12, color: Color(0xFF27445D)),
                              SizedBox(width: 6),
                              Text(
                                article.sourceName!,
                                style: TextStyle(
                                  color: Color(0xFF27445D),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (article.urlToImage == null &&
                          article.sourceName == null)
                        SizedBox(),

                      // Read more button
                      ElevatedButton.icon(
                        onPressed: () => _openArticle(article),
                        icon: Icon(Icons.arrow_forward, size: 18),
                        label: Text(
                          _t('read_more'),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF27445D),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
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
}
