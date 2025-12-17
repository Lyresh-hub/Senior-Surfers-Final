import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'services/tts_service.dart';
import 'services/news_service.dart';
import 'dart:ui' as ui;
// Conditional import for web
import 'dart:html' as html show IFrameElement, window;
import 'utils/platform_view_registry.dart';

class NewsArticleView extends StatefulWidget {
  final NewsArticle article;

  const NewsArticleView({super.key, required this.article});

  @override
  State<NewsArticleView> createState() => _NewsArticleViewState();
}

class _NewsArticleViewState extends State<NewsArticleView> {
  final _supabase = Supabase.instance.client;
  bool _isTtsEnabled = false;
  String _currentLanguage = 'English';
  late WebViewController _webViewController;
  bool _isLoading = true;
  bool _showWebView = false;
  String? _viewId;

  // Translation maps
  final Map<String, Map<String, String>> _translations = {
    'back_to_news': {'English': 'Back to News', 'Tagalog': 'Bumalik sa Balita'},
    'published': {'English': 'Published', 'Tagalog': 'Nai-publish'},
    'source': {'English': 'Source', 'Tagalog': 'Pinagmulan'},
    'read_full_article': {
      'English': 'Read Full Article',
      'Tagalog': 'Basahin ang Buong Artikulo'
    },
    'view_summary': {'English': 'View Summary', 'Tagalog': 'Tingnan ang Buod'},
    'loading_article': {
      'English': 'Loading article...',
      'Tagalog': 'Naglo-load ng artikulo...'
    },
    'share': {'English': 'Share', 'Tagalog': 'I-share'},
    'reading': {'English': 'Reading:', 'Tagalog': 'Binabasa:'},
    'tts_on': {'English': 'TTS On', 'Tagalog': 'TTS Naka-on'},
    'enable_tts': {
      'English': 'Enable "Read Text Aloud" in Settings to use this feature',
      'Tagalog':
          'I-enable ang "Basahin ang Teksto" sa Settings para magamit ito'
    },
    'settings': {'English': 'Settings', 'Tagalog': 'Mga Setting'},
    'long_press_to_listen': {
      'English': 'Long press text to listen',
      'Tagalog': 'Pindutin ng matagal ang teksto para pakinggan'
    },
  };

  @override
  void initState() {
    super.initState();
    _loadPreferences();

    // Initialize based on platform
    if (kIsWeb) {
      _initializeWebIframe();
    } else {
      _initializeMobileWebView();
    }
  }

  // Initialize iframe for web platform
  void _initializeWebIframe() {
    _viewId = 'news-article-${widget.article.url.hashCode}';

    // Register the iframe view factory for web
    PlatformViewRegistryFix.registerViewFactory(
      _viewId!,
      (int viewId) {
        final iframe = html.IFrameElement()
          ..src = widget.article.url
          ..style.border = 'none'
          ..style.height = '100%'
          ..style.width = '100%';

        // Listen for iframe load completion
        iframe.onLoad.listen((event) {
          if (mounted) {
            setState(() => _isLoading = false);
          }
        });

        iframe.onError.listen((event) {
          if (mounted) {
            setState(() => _isLoading = false);
          }
        });

        return iframe;
      },
    );
  }

  // Initialize WebView for mobile platforms
  void _initializeMobileWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            print('WebView error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.article.url));
  }

  Future<void> _loadPreferences() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final response = await _supabase
            .from('users')
            .select('preferred_language, tts_enabled')
            .eq('id', user.id)
            .single();

        if (mounted) {
          setState(() {
            _currentLanguage = response['preferred_language'] ?? 'English';
            _isTtsEnabled = response['tts_enabled'] ?? false;
          });
        }
      }
    } catch (e) {
      print('Error loading preferences: $e');
    }
  }

  String _t(String key) {
    return _translations[key]?[_currentLanguage] ?? key;
  }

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
          ),
        );
      }
    }
  }

  Widget _buildLongPressText({
    required String text,
    required TextStyle style,
    TextAlign? textAlign,
    int? maxLines,
  }) {
    return GestureDetector(
      onLongPress: () => _speakText(text),
      child: Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xFF27445D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.article.sourceName ?? 'Article',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        actions: [
          // Toggle between summary and full article
          IconButton(
            icon: Icon(
              _showWebView ? Icons.article : Icons.web,
              color: Colors.white,
            ),
            tooltip:
                _showWebView ? _t('view_summary') : _t('read_full_article'),
            onPressed: () {
              setState(() {
                _showWebView = !_showWebView;
              });
            },
          ),
          if (_isTtsEnabled)
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.volume_up, size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        _t('tts_on'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _showWebView ? _buildWebView() : _buildSummaryView(),
    );
  }

  Widget _buildWebView() {
    return Stack(
      children: [
        // Platform-specific web view
        if (kIsWeb)
          HtmlElementView(viewType: _viewId!)
        else
          WebViewWidget(controller: _webViewController),

        // Loading indicator
        if (_isLoading)
          Container(
            color: Colors.white,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFF27445D)),
                  ),
                  SizedBox(height: 16),
                  Text(
                    _t('loading_article'),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSummaryView() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header image
          if (widget.article.urlToImage != null)
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: widget.article.urlToImage!,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 250,
                    color: Colors.grey.shade300,
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Color(0xFF27445D)),
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 250,
                    color: Colors.grey.shade300,
                    child: Icon(Icons.image_not_supported,
                        size: 64, color: Colors.grey.shade500),
                  ),
                ),
                // Gradient overlay
                Container(
                  height: 250,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.3),
                      ],
                    ),
                  ),
                ),
              ],
            ),

          // Content
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Source and time
                Row(
                  children: [
                    if (widget.article.sourceName != null) ...[
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Color(0xFF27445D),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.newspaper,
                                size: 14, color: Colors.white),
                            SizedBox(width: 6),
                            Text(
                              widget.article.sourceName!,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12),
                    ],
                    Icon(Icons.schedule, size: 14, color: Colors.grey.shade600),
                    SizedBox(width: 4),
                    Text(
                      widget.article.getTimeAgo(),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),

                // TTS hint
                if (_isTtsEnabled)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.touch_app,
                            size: 18, color: Colors.amber.shade700),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _t('long_press_to_listen'),
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.amber.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Title
                _buildLongPressText(
                  text: widget.article.title,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a1a1a),
                    height: 1.3,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 20),

                // Description/Content
                if (widget.article.description != null &&
                    widget.article.description!.isNotEmpty) ...[
                  _buildLongPressText(
                    text: widget.article.description!,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade800,
                      height: 1.6,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 24),
                ],

                // Content section (if available)
                if (widget.article.content != null &&
                    widget.article.content!.isNotEmpty) ...[
                  _buildLongPressText(
                    text: widget.article.content!,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                      height: 1.7,
                    ),
                  ),
                  SizedBox(height: 24),
                ],

                // Info banner
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Color(0xFF27445D).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Color(0xFF27445D).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: Color(0xFF27445D), size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tap the web icon (${_showWebView ? '📄' : '🌐'}) above to view the complete article',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF27445D),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24),

                // Action button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _showWebView = true;
                      });
                    },
                    icon: Icon(Icons.web, size: 20),
                    label: Text(
                      _t('read_full_article'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF27445D),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}