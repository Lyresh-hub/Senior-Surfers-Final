import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'games/googlemeet.dart';
import 'interactivegames/crossword_puzzle_gmeet.dart';
import 'dashboardsidebar.dart';
import 'providers/font_size_provider.dart';
import 'providers/language_provider.dart';
import 'widgets/scaled_text.dart';
import 'services/tts_service.dart';
import 'services/translation_service.dart';

class GamesPage extends StatefulWidget {
  const GamesPage({super.key});

  @override
  State<GamesPage> createState() => _GamesPageState();
}

class _GamesPageState extends State<GamesPage> {
  final _supabase = Supabase.instance.client;
  bool _isTtsEnabled = false;
  String _currentLanguage = 'English';
  Map<String, dynamic>? gameProgress;
  bool isLoadingProgress = true;

  // Translation maps
  final Map<String, Map<String, String>> _translations = {
    'games': {'English': 'Games', 'Tagalog': 'Mga Laro'},
    'practice_games': {
      'English': 'Practice Games',
      'Tagalog': 'Mga Larong Pagsasanay'
    },
    'practice_games_desc': {
      'English':
          'Learn by playing! Practice your video calling skills with these quiz games.',
      'Tagalog':
          'Matuto sa pamamagitan ng paglalaro! Magsanay sa iyong mga kasanayan sa video calling gamit ang mga quiz games.'
    },
    'available_games': {
      'English': 'Available Games',
      'Tagalog': 'Mga Available na Laro'
    },
    'google_meet_title': {'English': 'Google Meet', 'Tagalog': 'Google Meet'},
    'google_meet_desc': {
      'English': 'Practice using Google Meet',
      'Tagalog': 'Magsanay sa paggamit ng Google Meet'
    },
    'play_game': {'English': 'Play Game', 'Tagalog': 'Laruin'},
    'settings': {'English': 'Settings', 'Tagalog': 'Mga Setting'},
    'reading_text': {'English': 'Reading:', 'Tagalog': 'Binabasa:'},
    'tts_on': {'English': 'TTS On', 'Tagalog': 'TTS Naka-on'},
    'enable_tts': {
      'English': 'Enable "Read Text Aloud" in Settings to use this feature',
      'Tagalog':
          'I-enable ang "Basahin ang Teksto" sa Settings para magamit ito'
    },
    'error_tts': {
      'English': 'Error with text-to-speech:',
      'Tagalog': 'May error sa text-to-speech:'
    },
    
    // NEW TRANSLATIONS
    'your_progress': {'English': 'Your Progress', 'Tagalog': 'Iyong Progreso'},
    'google_meet_adventure': {
      'English': 'Google Meet Adventure',
      'Tagalog': 'Google Meet Adventure'
    },
    'game_completed': {
      'English': 'Game Completed!',
      'Tagalog': 'Natapos ang Laro!'
    },
    'level': {'English': 'Level', 'Tagalog': 'Level'},
    'stars': {'English': 'Stars', 'Tagalog': 'Bituin'},
    'status': {'English': 'Status', 'Tagalog': 'Katayuan'},
    'complete': {'English': 'Complete', 'Tagalog': 'Tapos na'},
    'in_progress': {'English': 'In Progress', 'Tagalog': 'Ginagawa'},
    'top_players': {'English': 'Top Players', 'Tagalog': 'Nangungunang Manlalaro'},
    'view_all': {'English': 'View All', 'Tagalog': 'Tingnan Lahat'},
    'no_scores_yet': {
      'English': 'No scores yet',
      'Tagalog': 'Walang scores pa'
    },
    'be_first': {
      'English': 'Be the first to complete a game!',
      'Tagalog': 'Maging una na makapagtapos ng laro!'
    },
    'rank': {'English': 'Rank', 'Tagalog': 'Ranggo'},
    'player': {'English': 'Player', 'Tagalog': 'Manlalaro'},
    'score': {'English': 'Score', 'Tagalog': 'Puntos'},
    'of': {'English': 'of', 'Tagalog': 'sa'},
    
    // Game selection dialog
    'choose_game': {
      'English': 'Choose Your Game',
      'Tagalog': 'Pumili ng Laro'
    },
    'choose_game_desc': {
      'English': 'Select which Google Meet game you want to play',
      'Tagalog': 'Pumili kung aling Google Meet laro ang gusto mong laruin'
    },
    'adventure_game': {
      'English': 'Adventure Game',
      'Tagalog': 'Larong Adventure'
    },
    'adventure_desc': {
      'English': 'Interactive story-based game with 6 levels',
      'Tagalog': 'Interactive na laro na may kuwento at 6 na level'
    },
    'crossword_puzzle': {
      'English': 'Crossword Puzzle',
      'Tagalog': 'Crossword Puzzle'
    },
    'crossword_desc': {
      'English': 'Word puzzle game using video call terms',
      'Tagalog': 'Word puzzle game gamit ang mga salita sa video call'
    },
    'cancel': {'English': 'Cancel', 'Tagalog': 'Kanselahin'},
  };

  List<GameInfo> get games => [
        GameInfo(
          title: _t('google_meet_title'),
          description: _t('google_meet_desc'),
          imagePath: 'assets/images/practice/gmeet.png',
          route: '/googlemeet',
          page: const GoogleMeetAdventureGame(),
          color: Colors.green.shade700,
          hasMultipleGames: true, // NEW: Flag to show selection dialog
        ),
      ];

  @override
  void initState() {
    super.initState();
    _loadLanguagePreference();
    _loadTtsPreference();
    _loadGameProgress();
  }

  String _t(String key) {
    return _translations[key]?[_currentLanguage] ?? key;
  }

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

  Future<void> _loadGameProgress() async {
    setState(() => isLoadingProgress = true);
    
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final response = await _supabase
            .from('game_progress')
            .select('*')
            .eq('user_id', user.id)
            .eq('game_type', 'Google Meet Adventure')
            .maybeSingle();

        setState(() {
          gameProgress = response;
        });
      }
    } catch (e) {
      print('Error loading game progress: $e');
    } finally {
      setState(() => isLoadingProgress = false);
    }
  }

  Future<void> _speakText(String text) async {
    if (_isTtsEnabled && text.isNotEmpty) {
      try {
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
                      '${_t('reading_text')} ${text.length > 30 ? text.substring(0, 30) + "..." : text}',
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
      } catch (e) {
        print('Error in TTS: $e');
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
              onPressed: () => Navigator.pushNamed(context, '/settingsD'),
            ),
          ),
        );
      }
    }
  }

  // NEW: Show game selection dialog
  void _showGameSelectionDialog(BuildContext context, bool isMobile) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Column(
            children: [
              Icon(
                Icons.videocam,
                size: isMobile ? 48 : 60,
                color: Colors.green.shade700,
              ),
              SizedBox(height: 12),
              Text(
                _t('choose_game'),
                style: TextStyle(
                  fontSize: isMobile ? 20 : 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF27445D),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                _t('choose_game_desc'),
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Adventure Game Option
              _buildGameOption(
                context: dialogContext,
                icon: Icons.videogame_asset,
                title: _t('adventure_game'),
                description: _t('adventure_desc'),
                color: Colors.blue.shade600,
                isMobile: isMobile,
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GoogleMeetAdventureGame(),
                    ),
                  );
                },
              ),
              
              SizedBox(height: 16),
              
              // Crossword Puzzle Option
              _buildGameOption(
                context: dialogContext,
                icon: Icons.grid_on,
                title: _t('crossword_puzzle'),
                description: _t('crossword_desc'),
                color: Colors.purple.shade600,
                isMobile: isMobile,
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GoogleMeetCrosswordPuzzle(),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                _t('cancel'),
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGameOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required bool isMobile,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: () => _speakText('$title. $description'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 12 : 16),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: isMobile ? 28 : 32,
                ),
              ),
              SizedBox(width: isMobile ? 12 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF27445D),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: isMobile ? 12 : 14,
                        color: Colors.grey[700],
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: color,
                size: isMobile ? 16 : 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLongPressText({
    required String text,
    required double baseFontSize,
    FontWeight? fontWeight,
    Color? color,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    double? height,
  }) {
    return Consumer<FontSizeProvider>(
      builder: (context, fontProvider, child) {
        return GestureDetector(
          onLongPress: () => _speakText(text),
          child: Container(
            child: ScaledText(
              text,
              baseFontSize: baseFontSize,
              fontWeight: fontWeight,
              color: color,
              textAlign: textAlign,
              maxLines: maxLines,
              overflow: overflow,
              height: height,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FontSizeProvider>(
      builder: (context, fontProvider, child) {
        return SidebarLayoutWrapper(
          currentPage: '/games',
          pageTitle: _t('games'),
          child: Stack(
            children: [
              _buildContent(context, fontProvider),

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

  Widget _buildContent(BuildContext context, FontSizeProvider fontProvider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final isTablet = constraints.maxWidth < 1024;

        return RefreshIndicator(
          onRefresh: () async {
            await _loadLanguagePreference();
            await _loadTtsPreference();
            await _loadGameProgress();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Page Header
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(isMobile ? 20 : 24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF27445D),
                          const Color(0xFF27445D).withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.games,
                              color: Colors.amber,
                              size: isMobile ? 32 : 40,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildLongPressText(
                                text: _t('practice_games'),
                                baseFontSize: isMobile ? 24 : 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildLongPressText(
                          text: _t('practice_games_desc'),
                          baseFontSize: isMobile ? 16 : 18,
                          color: Colors.white.withOpacity(0.9),
                          height: 1.4,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Game Progress Card
                  if (gameProgress != null && !isLoadingProgress)
                    _buildProgressCard(isMobile),

                  if (gameProgress != null && !isLoadingProgress)
                    const SizedBox(height: 24),

                  // Games Grid
                  _buildGamesGrid(context, isMobile, isTablet, fontProvider),

                  const SizedBox(height: 32),

                  // Leaderboard Preview
                  _buildLeaderboardPreview(isMobile),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressCard(bool isMobile) {
    final currentLevel = gameProgress!['current_level'] ?? 0;
    final totalStars = gameProgress!['total_stars'] ?? 0;
    final gameCompleted = gameProgress!['game_completed'] ?? false;

    return GestureDetector(
      onLongPress: () => _speakText(
        '${_t('your_progress')}: ${_t('level')} $currentLevel ${_t('of')} 6. $totalStars ${_t('stars')}',
      ),
      child: Container(
        padding: EdgeInsets.all(isMobile ? 20 : 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple.shade400, Colors.purple.shade600],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withOpacity(0.3),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  gameCompleted ? Icons.emoji_events : Icons.videogame_asset,
                  color: Colors.white,
                  size: isMobile ? 32 : 40,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ScaledText(
                        gameCompleted ? _t('game_completed') : _t('your_progress'),
                        baseFontSize: isMobile ? 20 : 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      ScaledText(
                        _t('google_meet_adventure'),
                        baseFontSize: isMobile ? 14 : 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.flag,
                    label: _t('level'),
                    value: '$currentLevel/6',
                    isMobile: isMobile,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.star,
                    label: _t('stars'),
                    value: '$totalStars',
                    isMobile: isMobile,
                  ),
                ),
              ],
            ),

            if (!gameCompleted) ...[
              SizedBox(height: 16),
              LinearProgressIndicator(
                value: currentLevel / 6,
                backgroundColor: Colors.white.withOpacity(0.3),
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                minHeight: 8,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required bool isMobile,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: isMobile ? 20 : 24),
          SizedBox(height: 8),
          ScaledText(
            value,
            baseFontSize: isMobile ? 18 : 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          ScaledText(
            label,
            baseFontSize: isMobile ? 12 : 14,
            color: Colors.white.withOpacity(0.9),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardPreview(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLongPressText(
              text: _t('top_players'),
              baseFontSize: isMobile ? 20 : 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF27445D),
            ),
            TextButton.icon(
              onPressed: () => context.go('/achievements'),
              icon: Icon(Icons.leaderboard),
              label: ScaledText(_t('view_all'), baseFontSize: 14),
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue.shade600,
              ),
            ),
          ],
        ),

        SizedBox(height: 16),

        FutureBuilder<List<Map<String, dynamic>>>(
          future: _fetchTopPlayers(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _buildEmptyLeaderboard(isMobile);
            }

            final topPlayers = snapshot.data!.take(5).toList();

            return Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: topPlayers.asMap().entries.map((entry) {
                  final index = entry.key;
                  final player = entry.value;
                  return _buildLeaderboardPreviewItem(
                    rank: index + 1,
                    username: player['username'] ?? 'Anonymous',
                    score: player['score'] ?? 0,
                    isMobile: isMobile,
                    isLast: index == topPlayers.length - 1,
                  );
                }).toList(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyLeaderboard(bool isMobile) {
    return GestureDetector(
      onLongPress: () => _speakText(
        '${_t('no_scores_yet')}. ${_t('be_first')}'
      ),
      child: Container(
        padding: EdgeInsets.all(isMobile ? 32 : 40),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: isMobile ? 64 : 80,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16),
            ScaledText(
              _t('no_scores_yet'),
              baseFontSize: isMobile ? 20 : 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
            SizedBox(height: 8),
            ScaledText(
              _t('be_first'),
              baseFontSize: isMobile ? 14 : 16,
              color: Colors.grey.shade500,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardPreviewItem({
    required int rank,
    required String username,
    required int score,
    required bool isMobile,
    required bool isLast,
  }) {
    final isTopThree = rank <= 3;
    final medalColors = [
      Colors.amber,
      Colors.grey.shade400,
      Colors.orange.shade700
    ];

    return GestureDetector(
      onLongPress: () => _speakText(
        '${_t('rank')} $rank. $username. ${_t('score')}: $score'
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 20,
          vertical: isMobile ? 12 : 16,
        ),
        decoration: BoxDecoration(
          color: isTopThree ? Colors.amber.shade50 : Colors.white,
          border: Border(
            bottom: isLast
                ? BorderSide.none
                : BorderSide(color: Colors.grey.shade200),
          ),
          borderRadius: isLast
              ? BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                )
              : (rank == 1
                  ? BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    )
                  : BorderRadius.zero),
        ),
        child: Row(
          children: [
            SizedBox(
              width: isMobile ? 40 : 50,
              child: isTopThree
                  ? Icon(
                      Icons.emoji_events,
                      color: medalColors[rank - 1],
                      size: isMobile ? 24 : 28,
                    )
                  : ScaledText(
                      '$rank',
                      baseFontSize: isMobile ? 16 : 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                    ),
            ),
            Expanded(
              child: ScaledText(
                username,
                baseFontSize: isMobile ? 16 : 18,
                fontWeight: isTopThree ? FontWeight.bold : FontWeight.normal,
                color: Colors.black87,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ScaledText(
              '$score',
              baseFontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: isTopThree
                  ? Colors.amber.shade700
                  : Colors.grey.shade700,
            ),
          ],
        ),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchTopPlayers() async {
    try {
      final leaderboardData = await _supabase
          .from('leaderboard')
          .select('user_id, score')
          .eq('game_name', 'Google Meet Adventure')
          .order('score', ascending: false)
          .limit(5);
      
      List<Map<String, dynamic>> players = [];
      
      for (var data in leaderboardData as List) {
        final userData = await _supabase
            .from('users')
            .select('first_name, last_name')
            .eq('id', data['user_id'])
            .maybeSingle();
        
        String displayName = 'Anonymous';
        if (userData != null) {
          final firstName = userData['first_name'] ?? '';
          final lastName = userData['last_name'] ?? '';
          displayName = '$firstName $lastName'.trim();
          if (displayName.isEmpty) {
            displayName = 'Anonymous';
          }
        }
        
        players.add({
          'user_id': data['user_id'],
          'username': displayName,
          'score': data['score'] ?? 0,
        });
      }
      
      return players;
    } catch (e) {
      print('Error fetching top players: $e');
      return [];
    }
  }

  Widget _buildGamesGrid(
    BuildContext context,
    bool isMobile,
    bool isTablet,
    FontSizeProvider fontProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLongPressText(
          text: _t('available_games'),
          baseFontSize: isMobile ? 20 : 24,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF27445D),
        ),
        const SizedBox(height: 20),

        LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount;
            double maxCardWidth = 280;
            double spacing = isMobile ? 16 : 24;

            if (constraints.maxWidth < 600) {
              crossAxisCount = 1;
            } else if (constraints.maxWidth < 900) {
              crossAxisCount = 2;
            } else {
              crossAxisCount = (constraints.maxWidth / (maxCardWidth + spacing))
                  .floor()
                  .clamp(2, 4);
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: 0.85,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
              ),
              itemCount: games.length,
              itemBuilder: (context, index) {
                final game = games[index];
                return _buildGameCard(game, isMobile, context, fontProvider);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildGameCard(
    GameInfo game,
    bool isMobile,
    BuildContext context,
    FontSizeProvider fontProvider,
  ) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () {
          // NEW: Show selection dialog if game has multiple options
          if (game.hasMultipleGames) {
            _showGameSelectionDialog(context, isMobile);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => game.page),
            );
          }
        },
        onLongPress: () => _speakText(game.title),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [game.color.withOpacity(0.05), Colors.white],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: isMobile ? 100 : 120,
                height: isMobile ? 100 : 120,
                margin: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: game.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: game.color.withOpacity(0.2),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: game.color.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    game.imagePath,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          color: game.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          Icons.video_call,
                          size: isMobile ? 50 : 60,
                          color: game.color,
                        ),
                      );
                    },
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildLongPressText(
                  text: game.title,
                  baseFontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF27445D),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 8),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildLongPressText(
                  text: game.description,
                  baseFontSize: isMobile ? 14 : 15,
                  color: Colors.grey[600],
                  height: 1.3,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const SizedBox(height: 16),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // NEW: Show selection dialog if game has multiple options
                    if (game.hasMultipleGames) {
                      _showGameSelectionDialog(context, isMobile);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => game.page),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: game.color,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      vertical: isMobile ? 12 : 14,
                      horizontal: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                  ),
                  icon: const Icon(Icons.play_arrow, size: 20),
                  label: ScaledText(
                    _t('play_game'),
                    baseFontSize: isMobile ? 14 : 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class GameInfo {
  final String title;
  final String description;
  final String imagePath;
  final String route;
  final Widget page;
  final Color color;
  final bool hasMultipleGames; // NEW: Flag for multiple game options

  const GameInfo({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.route,
    required this.page,
    required this.color,
    this.hasMultipleGames = false, // Default to false
  });
}