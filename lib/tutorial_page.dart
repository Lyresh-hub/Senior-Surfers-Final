import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'providers/font_size_provider.dart';
import 'dashboardsidebar.dart';
import 'services/tts_service.dart';

class TutorialPage extends StatefulWidget {
  const TutorialPage({super.key});

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage>
    with SingleTickerProviderStateMixin {
  final _supabase = Supabase.instance.client;
  
  List<Map<String, dynamic>> tutorials = [];
  bool isLoading = true;
  String? selectedPlatform;
  bool _isTtsEnabled = false;
  String _currentLanguage = 'English';

  late TabController _tabController;
  int _selectedCategoryIndex = 0;

  final Map<String, String> platformImages = {
    'google_meet': 'assets/images/practice/gmeet.png',
    'zoom': 'assets/images/practice/zoom.png',
    'gmail': 'assets/images/practice/gmail.png',
    'viber': 'assets/images/practice/viber.png',
    'whatsapp': 'assets/images/practice/whatsapp.png',
    'cliqq': 'assets/images/practice/cliqq.png',
    'facebook': 'assets/images/practice/facebook.png',
    'general': 'assets/images/practice/document.png',
  };

  final Map<String, Map<String, String>> _translations = {
    'tutorials': {'English': 'Tutorials', 'Tagalog': 'Mga Tutorial'},
    'interactive_tutorials': {'English': 'Interactive Tutorials', 'Tagalog': 'Mga Interactive na Tutorial'},
    'interactive_tutorials_desc': {'English': 'Step-by-step guided tutorials', 'Tagalog': 'Hakbang-hakbang na gabay'},
    'all': {'English': 'All', 'Tagalog': 'Lahat'},
    'google_meet': {'English': 'Google Meet', 'Tagalog': 'Google Meet'},
    'zoom': {'English': 'Zoom', 'Tagalog': 'Zoom'},
    'gmail': {'English': 'Gmail', 'Tagalog': 'Gmail'},
    'viber': {'English': 'Viber', 'Tagalog': 'Viber'},
    'whatsapp': {'English': 'WhatsApp', 'Tagalog': 'WhatsApp'},
    'cliqq': {'English': 'CliQQ', 'Tagalog': 'CliQQ'},
    'facebook': {'English': 'Facebook', 'Tagalog': 'Facebook'},
    'general': {'English': 'General', 'Tagalog': 'Pangkalahatan'},
    'no_tutorials': {'English': 'No tutorials available', 'Tagalog': 'Walang available na tutorial'},
    'check_back': {'English': 'Check back later for new content', 'Tagalog': 'Bumalik mamaya para sa bagong content'},
    'steps': {'English': 'steps', 'Tagalog': 'hakbang'},
    'start_tutorial': {'English': 'Start Tutorial', 'Tagalog': 'Simulan ang Tutorial'},
    'watch_video': {'English': 'Watch Video', 'Tagalog': 'Manood ng Video'},
    'error_loading': {'English': 'Error loading tutorials', 'Tagalog': 'May error sa pag-load'},
    'tts_on': {'English': 'TTS On', 'Tagalog': 'TTS Naka-on'},
  };

  List<CategoryTab> get categories => [
    CategoryTab(title: _t('all'), key: null, color: const Color(0xFF27445D)),
    CategoryTab(title: _t('google_meet'), key: 'google_meet', color: Colors.green.shade700),
    CategoryTab(title: _t('zoom'), key: 'zoom', color: Colors.blue.shade700),
    CategoryTab(title: _t('gmail'), key: 'gmail', color: Colors.red.shade700),
    CategoryTab(title: _t('viber'), key: 'viber', color: Colors.purple.shade700),
    CategoryTab(title: _t('whatsapp'), key: 'whatsapp', color: Colors.green.shade600),
    CategoryTab(title: _t('facebook'), key: 'facebook', color: Colors.blue.shade800),
    CategoryTab(title: _t('cliqq'), key: 'cliqq', color: Colors.orange.shade700),
    CategoryTab(title: _t('general'), key: 'general', color: Colors.grey.shade700),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: categories.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadPreferences();
    _fetchTutorials();
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _selectedCategoryIndex = _tabController.index;
        selectedPlatform = categories[_selectedCategoryIndex].key;
      });
      _fetchTutorials();
    }
  }

  String _t(String key) => _translations[key]?[_currentLanguage] ?? key;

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

  Future<void> _fetchTutorials() async {
    setState(() => isLoading = true);

    try {
      var query = _supabase
          .from('tutorials')
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: false);

      if (selectedPlatform != null) {
        query = _supabase
            .from('tutorials')
            .select()
            .eq('is_active', true)
            .eq('platform', selectedPlatform!)
            .order('created_at', ascending: false);
      }

      final response = await query;

      setState(() {
        tutorials = List<Map<String, dynamic>>.from(response);
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching tutorials: $e');
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_t('error_loading')}: $e')),
        );
      }
    }
  }

  Future<void> _speakText(String text) async {
    if (_isTtsEnabled && text.isNotEmpty) {
      await TTSService().speak(text);
    }
  }

  double _getFontSize(BuildContext context, {double multiplier = 1.0}) {
    try {
      return Provider.of<FontSizeProvider>(context, listen: false).fontSize * multiplier;
    } catch (e) {
      return 16.0 * multiplier;
    }
  }

  Color _getPlatformColor(String? platform) {
    switch (platform) {
      case 'google_meet': return Colors.green.shade700;
      case 'zoom': return Colors.blue.shade700;
      case 'gmail': return Colors.red.shade700;
      case 'viber': return Colors.purple.shade700;
      case 'whatsapp': return Colors.green.shade600;
      case 'facebook': return Colors.blue.shade800;
      case 'cliqq': return Colors.orange.shade700;
      default: return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FontSizeProvider>(
      builder: (context, fontProvider, child) {
        return SidebarLayoutWrapper(
          currentPage: '/tutorials',
          pageTitle: _t('tutorials'),
          child: Stack(
            children: [
              Column(
                children: [
                  _buildCategoryTabs(),
                  Expanded(child: _buildTutorialsList()),
                ],
              ),
              if (_isTtsEnabled) _buildTtsIndicator(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTtsIndicator() {
    return Positioned(
      top: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF27445D),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.volume_up, size: 16, color: Colors.white),
            const SizedBox(width: 4),
            Text(_t('tts_on'), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: List.generate(categories.length, (index) {
            final category = categories[index];
            final isSelected = index == _selectedCategoryIndex;
            return GestureDetector(
              onTap: () => _tabController.animateTo(index),
              onLongPress: () => _speakText(category.title),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: CustomPaint(
                  painter: BookmarkPainter(color: category.color, isSelected: isSelected),
                  child: Container(
                    width: 90,
                    height: 44,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      category.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildTutorialsList() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (tutorials.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.school_outlined, size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(_t('no_tutorials'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey.shade600)),
              const SizedBox(height: 8),
              Text(_t('check_back'), style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchTutorials,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tutorials.length + 1, // +1 for header
        itemBuilder: (context, index) {
          if (index == 0) return _buildSectionHeader();
          return _buildTutorialCard(tutorials[index - 1]);
        },
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue.shade50, Colors.green.shade50]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.school, color: Colors.blue.shade700, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_t('interactive_tutorials'), style: TextStyle(fontSize: _getFontSize(context, multiplier: 1.2), fontWeight: FontWeight.bold, color: const Color(0xFF27445D))),
                const SizedBox(height: 4),
                Text(_t('interactive_tutorials_desc'), style: TextStyle(fontSize: _getFontSize(context, multiplier: 0.85), color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTutorialCard(Map<String, dynamic> tutorial) {
    final platform = tutorial['platform'] as String?;
    final platformColor = _getPlatformColor(platform);
    final title = _currentLanguage == 'Tagalog' ? (tutorial['title_tl'] ?? tutorial['title_en']) : tutorial['title_en'];
    final description = _currentLanguage == 'Tagalog' ? (tutorial['description_tl'] ?? tutorial['description_en']) : tutorial['description_en'];
    final totalSteps = tutorial['total_steps'] ?? 0;
    final hasVideo = tutorial['video_url'] != null && tutorial['video_url'].toString().isNotEmpty;
    final thumbnailUrl = tutorial['thumbnail_url'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: platformColor.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          // Main card content
          InkWell(
            onTap: () => _openTutorial(tutorial),
            onLongPress: () => _speakText('$title. $description'),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Thumbnail
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: platformColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: platformColor.withOpacity(0.3)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: thumbnailUrl != null && thumbnailUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: thumbnailUrl,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => _buildPlatformIcon(platform, platformColor),
                              errorWidget: (_, __, ___) => _buildPlatformIcon(platform, platformColor),
                            )
                          : _buildPlatformIcon(platform, platformColor),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title ?? 'Untitled',
                          style: TextStyle(fontSize: _getFontSize(context, multiplier: 1.1), fontWeight: FontWeight.bold, color: const Color(0xFF27445D)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        if (description != null && description.isNotEmpty)
                          Text(
                            description,
                            style: TextStyle(fontSize: _getFontSize(context, multiplier: 0.85), color: Colors.grey.shade600),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        const SizedBox(height: 10),

                        // Badges row
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            // Platform badge
                            _buildBadge(
                              platform?.replaceAll('_', ' ').toUpperCase() ?? 'GENERAL',
                              platformColor,
                            ),
                            // Steps badge
                            if (totalSteps > 0)
                              _buildBadge('$totalSteps ${_t('steps')}', Colors.blue.shade700),
                            // Video badge
                            if (hasVideo)
                              _buildBadge('🎬 Video', Colors.purple.shade700),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Play button
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: platformColor, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.play_arrow, color: Colors.white, size: 24),
                  ),
                ],
              ),
            ),
          ),

          // Video option (if available)
          if (hasVideo) ...[
            Divider(height: 1, color: Colors.grey.shade200),
            InkWell(
              onTap: () => _openVideoPlayer(tutorial),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.purple.shade100, borderRadius: BorderRadius.circular(8)),
                      child: Icon(Icons.play_circle_fill, color: Colors.purple.shade700, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_t('watch_video'), style: TextStyle(fontSize: _getFontSize(context, multiplier: 0.9), fontWeight: FontWeight.w600, color: const Color(0xFF27445D))),
                          Text('Video walkthrough available', style: TextStyle(fontSize: _getFontSize(context, multiplier: 0.75), color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlatformIcon(String? platform, Color color) {
    final imagePath = platformImages[platform] ?? platformImages['general']!;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Image.asset(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(Icons.school, color: color, size: 32),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  void _openTutorial(Map<String, dynamic> tutorial) {
    final tutorialId = tutorial['id'];
    context.push('/tutorial-viewer/$tutorialId');
  }

  void _openVideoPlayer(Map<String, dynamic> tutorial) {
    final videoUrl = tutorial['video_url'];
    if (videoUrl != null && videoUrl.isNotEmpty) {
      context.push('/video-player', extra: {'videoUrl': videoUrl, 'title': tutorial['title_en']});
    }
  }
}

// Data model
class CategoryTab {
  final String title;
  final String? key;
  final Color color;
  CategoryTab({required this.title, required this.key, required this.color});
}

// Bookmark painter
class BookmarkPainter extends CustomPainter {
  final Color color;
  final bool isSelected;
  BookmarkPainter({required this.color, required this.isSelected});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - 12)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(0, size.height - 12)
      ..close();

    if (isSelected) {
      canvas.drawPath(path, Paint()..color = Colors.black.withOpacity(0.2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    }
    canvas.drawPath(path, paint);
    if (isSelected) {
      canvas.drawPath(path, Paint()..color = Colors.white.withOpacity(0.2));
    }
  }

  @override
  bool shouldRepaint(covariant BookmarkPainter oldDelegate) => oldDelegate.color != color || oldDelegate.isSelected != isSelected;
}