import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'providers/font_size_provider.dart';
import 'providers/language_provider.dart';
import 'dashboardsidebar.dart';
import 'services/tts_service.dart';
import 'services/translation_service.dart';

class AchievementLeaderboardPage extends StatefulWidget {
  const AchievementLeaderboardPage({super.key});

  @override
  State<AchievementLeaderboardPage> createState() => _AchievementLeaderboardPageState();
}

class _AchievementLeaderboardPageState extends State<AchievementLeaderboardPage> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final supabase = Supabase.instance.client;
  bool _isTtsEnabled = false;

  String t(String key) {
    return TranslationService.translate(
      key,
      Provider.of<LanguageProvider>(context, listen: false).language,
    );
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUserPreferences();
  }

  Future<void> _loadUserPreferences() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final response = await supabase
            .from('users')
            .select('tts_enabled, preferred_language')
            .eq('id', user.id)
            .single();

        setState(() {
          _isTtsEnabled = response['tts_enabled'] ?? false;
        });

        String fetchedLanguage = response['preferred_language'] ?? 'English';
        if (fetchedLanguage != 'English' && fetchedLanguage != 'Tagalog') {
          fetchedLanguage = 'English';
        }

        if (mounted) {
          await Provider.of<LanguageProvider>(context, listen: false)
              .setLanguage(fetchedLanguage);
        }
      }
    } catch (e) {
      print('Error loading user preferences: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return SidebarLayoutWrapper(
          currentPage: '/achievements',
          pageTitle: t('Achievements & Leaderboard'),
          child: Column(
            children: [
              // Tab Bar
              Container(
                color: Colors.white,
                child: TabBar(
                  controller: _tabController,
                  labelColor: Color(0xFF27445D),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Color(0xFF27445D),
                  indicatorWeight: 3,
                  labelStyle: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  tabs: [
                    Tab(
                      icon: Icon(Icons.emoji_events),
                      text: t('Achievements'),
                    ),
                    Tab(
                      icon: Icon(Icons.leaderboard),
                      text: t('Leaderboard'),
                    ),
                  ],
                ),
              ),
              
              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    AchievementsTab(isTtsEnabled: _isTtsEnabled),
                    LeaderboardTab(isTtsEnabled: _isTtsEnabled),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ACHIEVEMENTS TAB
class AchievementsTab extends StatefulWidget {
  final bool isTtsEnabled;

  const AchievementsTab({super.key, required this.isTtsEnabled});

  @override
  State<AchievementsTab> createState() => _AchievementsTabState();
}

class _AchievementsTabState extends State<AchievementsTab> {
  final supabase = Supabase.instance.client;
  List<Achievement> achievements = [];
  bool isLoading = true;
  String? errorMessage;

  String t(String key) {
    return TranslationService.translate(
      key,
      Provider.of<LanguageProvider>(context, listen: false).language,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  Future<void> _speakText(String text) async {
    if (widget.isTtsEnabled && text.isNotEmpty) {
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
                      '${t('Reading: ')}${text.length > 30 ? text.substring(0, 30) + "..." : text}',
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
    }
  }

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

  Future<void> _loadAchievements() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final user = supabase.auth.currentUser;
      Map<String, dynamic> stats = {};

      if (user != null) {
        final gameProgressResponse = await supabase
            .from('game_progress')
            .select('*')
            .eq('user_id', user.id)
            .eq('game_type', 'Google Meet Adventure')
            .maybeSingle();

        final achievementsResponse = await supabase
            .from('user_achievements')
            .select('achievement_id')
            .eq('user_id', user.id);

        final unlockedAchievements = Set<String>.from(
          (achievementsResponse as List).map((a) => a['achievement_id']),
        );

        stats = _calculateGameStats(gameProgressResponse, unlockedAchievements);
      }

      achievements = [
        Achievement(
          id: 'hello_emma',
          title: t('Hello, Emma!'),
          description: t('Successfully joined your first Google Meet call'),
          imagePath: 'assets/images/badges/badge1.png',
          unlocked: stats['unlockedAchievements']?.contains('hello_emma') ?? false,
          requirement: 1,
          currentProgress: stats['levelsCompleted'] >= 1 ? 1 : 0,
          type: AchievementType.levelsCompleted,
        ),
        Achievement(
          id: 'camera_ready',
          title: t('I Can See You!'),
          description: t('Successfully turned on your camera for the first time'),
          imagePath: 'assets/images/badges/badge2.png',
          unlocked: stats['unlockedAchievements']?.contains('camera_ready') ?? false,
          requirement: 2,
          currentProgress: stats['levelsCompleted'] >= 2 ? 2 : (stats['levelsCompleted'] ?? 0),
          type: AchievementType.levelsCompleted,
        ),
        Achievement(
          id: 'voice_activated',
          title: t('Can You Hear Me Now?'),
          description: t('Successfully turned on your microphone'),
          imagePath: 'assets/images/badges/badge3.png',
          unlocked: stats['unlockedAchievements']?.contains('voice_activated') ?? false,
          requirement: 3,
          currentProgress: stats['levelsCompleted'] >= 3 ? 3 : (stats['levelsCompleted'] ?? 0),
          type: AchievementType.levelsCompleted,
        ),
        Achievement(
          id: 'family_reunion',
          title: t('Family Reunion Host'),
          description: t('Added family members to a Google Meet call'),
          imagePath: 'assets/images/badges/badge4.png',
          unlocked: stats['unlockedAchievements']?.contains('family_reunion') ?? false,
          requirement: 4,
          currentProgress: stats['levelsCompleted'] >= 4 ? 4 : (stats['levelsCompleted'] ?? 0),
          type: AchievementType.levelsCompleted,
        ),
        Achievement(
          id: 'photo_sharer',
          title: t('Memory Keeper'),
          description: t('Successfully shared your screen to show photos'),
          imagePath: 'assets/images/badges/badge5.png',
          unlocked: stats['unlockedAchievements']?.contains('photo_sharer') ?? false,
          requirement: 5,
          currentProgress: stats['levelsCompleted'] >= 5 ? 5 : (stats['levelsCompleted'] ?? 0),
          type: AchievementType.levelsCompleted,
        ),
        Achievement(
          id: 'social_butterfly',
          title: t('Grandparents\' Club Member'),
          description: t('Joined a scheduled meeting using a meeting link'),
          imagePath: 'assets/images/badges/badge6.png',
          unlocked: stats['unlockedAchievements']?.contains('social_butterfly') ?? false,
          requirement: 6,
          currentProgress: stats['levelsCompleted'] >= 6 ? 6 : (stats['levelsCompleted'] ?? 0),
          type: AchievementType.levelsCompleted,
        ),
        Achievement(
          id: 'google_meet_graduate',
          title: t('Google Meet Graduate'),
          description: t('Completed all levels of the Google Meet Adventure'),
          imagePath: 'assets/images/badges/badge7.png',
          unlocked: stats['unlockedAchievements']?.contains('google_meet_graduate') ?? false,
          requirement: 6,
          currentProgress: stats['levelsCompleted'] >= 6 ? 6 : (stats['levelsCompleted'] ?? 0),
          type: AchievementType.gameCompletion,
        ),
        Achievement(
          id: 'star_collector',
          title: t('Star Collector'),
          description: t('Earned 10 or more stars in the adventure game'),
          imagePath: 'assets/images/badges/badge8.png',
          unlocked: stats['unlockedAchievements']?.contains('star_collector') ?? false,
          requirement: 10,
          currentProgress: stats['totalStars'] ?? 0,
          type: AchievementType.starsEarned,
        ),
        Achievement(
          id: 'family_connector',
          title: t('Family Bridge Builder'),
          description: t('Connected with all available family members'),
          imagePath: 'assets/images/badges/badge9.png',
          unlocked: stats['unlockedAchievements']?.contains('family_connector') ?? false,
          requirement: 5,
          currentProgress: stats['familyMembersUnlocked'] ?? 1,
          type: AchievementType.familyConnections,
        ),
        Achievement(
          id: 'tech_explorer',
          title: t('Digital Pioneer'),
          description: t('Completed the adventure game without hints'),
          imagePath: 'assets/images/badges/badge10.png',
          unlocked: stats['unlockedAchievements']?.contains('tech_explorer') ?? false,
          requirement: 1,
          currentProgress: stats['completedWithoutHints'] == true ? 1 : 0,
          type: AchievementType.expertCompletion,
        ),
      ];

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = '${t('Failed to load achievements: ')}${e.toString()}';
        isLoading = false;
      });
    }
  }

  Map<String, dynamic> _calculateGameStats(
    Map<String, dynamic>? gameProgress,
    Set<String> unlockedAchievements,
  ) {
    if (gameProgress == null) {
      return {
        'levelsCompleted': 0,
        'gameCompleted': false,
        'totalStars': 0,
        'familyMembersUnlocked': 1,
        'completedWithoutHints': false,
        'unlockedAchievements': unlockedAchievements,
      };
    }

    int levelsCompleted = gameProgress['current_level'] ?? 0;
    bool gameCompleted = gameProgress['game_completed'] ?? false;
    int totalStars = gameProgress['total_stars'] ?? 0;

    int familyMembersUnlocked = 1;
    if (gameProgress['unlocked_family_members'] != null) {
      final familyData = gameProgress['unlocked_family_members'] as String;
      if (familyData.isNotEmpty) {
        familyMembersUnlocked =
            familyData.split(',').where((s) => s.trim().isNotEmpty).length;
      }
    }

    bool completedWithoutHints = gameProgress['completed_without_hints'] ?? false;

    return {
      'levelsCompleted': levelsCompleted,
      'gameCompleted': gameCompleted,
      'totalStars': totalStars,
      'familyMembersUnlocked': familyMembersUnlocked,
      'completedWithoutHints': completedWithoutHints,
      'unlockedAchievements': unlockedAchievements,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Stack(
          children: [
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildAchievementsList(),
            if (widget.isTtsEnabled)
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
                        t('TTS On'),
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
        );
      },
    );
  }

  Widget _buildAchievementsList() {
    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[600]),
            const SizedBox(height: 16),
            _buildLongPressText(
              text: errorMessage!,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onLongPress: () => _speakText(t('Retry')),
              child: ElevatedButton(
                onPressed: _loadAchievements,
                child: Text(t('Retry')),
              ),
            ),
          ],
        ),
      );
    }

    int unlockedCount = achievements.where((a) => a.unlocked).length;
    int totalCount = achievements.length;
    double completionPercentage = (unlockedCount / totalCount) * 100;

    return RefreshIndicator(
      onRefresh: _loadAchievements,
      child: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          _buildLongPressText(
            text: t('Achievements'),
            style: const TextStyle(
              fontSize: 45,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
              color: Color(0xFF27445D),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onLongPress: () => _speakText(
              '${t('You have unlocked ')}$unlockedCount${t(' out of ')}$totalCount${t(' achievements. That is ')}${completionPercentage.toStringAsFixed(1)}${t(' percent complete.')}',
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.emoji_events, color: Colors.blue[700], size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLongPressText(
                          text: '$unlockedCount ${t('of')} $totalCount ${t('Achievements')}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                        _buildLongPressText(
                          text: '${completionPercentage.toStringAsFixed(1)}% ${t('Complete')}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blue[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onLongPress: () => _speakText(
                      '${t('Progress: ')}${completionPercentage.toStringAsFixed(1)}${t(' percent complete')}',
                    ),
                    child: CircularProgressIndicator(
                      value: completionPercentage / 100,
                      backgroundColor: Colors.blue[200],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[700]!),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ...achievements.map((achievement) => AchievementBadge(
                achievement: achievement,
                isTtsEnabled: widget.isTtsEnabled,
                onTtsSpeak: _speakText,
              )),
        ],
      ),
    );
  }
}

// LEADERBOARD TAB
class LeaderboardTab extends StatefulWidget {
  final bool isTtsEnabled;
  
  const LeaderboardTab({Key? key, required this.isTtsEnabled}) : super(key: key);

  @override
  State<LeaderboardTab> createState() => _LeaderboardTabState();
}

class _LeaderboardTabState extends State<LeaderboardTab> {
  final supabase = Supabase.instance.client;
  List<LeaderboardEntry> topScores = [];
  LeaderboardEntry? userEntry;
  bool isLoading = true;
  String selectedGame = 'Google Meet Adventure';

  String t(String key) {
    return TranslationService.translate(
      key,
      Provider.of<LanguageProvider>(context, listen: false).language,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _speakText(String text) async {
    if (widget.isTtsEnabled && text.isNotEmpty) {
      try {
        await TTSService().speak(text);
      } catch (e) {
        print('Error in TTS: $e');
      }
    }
  }

Future<void> _loadLeaderboard() async {
  setState(() => isLoading = true);
  
  try {
    final user = supabase.auth.currentUser;
    
    print('📊 Loading leaderboard for: $selectedGame');
    
    final leaderboardData = await supabase
        .from('leaderboard')
        .select('user_id, score, completion_time, hints_used')
        .eq('game_name', selectedGame)
        .order('score', ascending: false)
        .limit(20);
    
    print('Found ${(leaderboardData as List).length} entries');
    
    List<LeaderboardEntry> entries = [];
    for (var data in leaderboardData as List) {
      // Get first_name and last_name from users table
      final userData = await supabase
          .from('users')
          .select('first_name, last_name')
          .eq('id', data['user_id'])
          .maybeSingle();
      
      // Combine first and last name, or use Anonymous
      String displayName = 'Anonymous';
      if (userData != null) {
        final firstName = userData['first_name'] ?? '';
        final lastName = userData['last_name'] ?? '';
        displayName = '$firstName $lastName'.trim();
        if (displayName.isEmpty) {
          displayName = 'Anonymous';
        }
      }
      
      entries.add(LeaderboardEntry(
        userId: data['user_id'],
        username: displayName,
        score: data['score'] ?? 0,
        completionTime: data['completion_time'] ?? 0,
        hintsUsed: data['hints_used'] ?? 0,
      ));
    }
    
    print('✅ Loaded ${entries.length} leaderboard entries');
    
    setState(() {
      topScores = entries;
    });
    
    // Find user's entry
    if (user != null) {
      final userResponse = await supabase
          .from('leaderboard')
          .select('user_id, score, completion_time, hints_used')
          .eq('game_name', selectedGame)
          .eq('user_id', user.id)
          .maybeSingle();
      
      if (userResponse != null) {
        // Get user's name
        final userData = await supabase
            .from('users')
            .select('first_name, last_name')
            .eq('id', user.id)
            .maybeSingle();
        
        String displayName = 'You';
        if (userData != null) {
          final firstName = userData['first_name'] ?? '';
          final lastName = userData['last_name'] ?? '';
          displayName = '$firstName $lastName'.trim();
          if (displayName.isEmpty) {
            displayName = 'You';
          }
        }
        
        // Calculate rank
        final rankResponse = await supabase
            .from('leaderboard')
            .select('score')
            .eq('game_name', selectedGame)
            .gt('score', userResponse['score']);
        
        setState(() {
          userEntry = LeaderboardEntry(
            userId: userResponse['user_id'],
            username: displayName,
            score: userResponse['score'] ?? 0,
            completionTime: userResponse['completion_time'] ?? 0,
            hintsUsed: userResponse['hints_used'] ?? 0,
            rank: rankResponse.length + 1,
          );
        });
      }
    }
    
  } catch (e) {
    print('❌ Error loading leaderboard: $e');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading leaderboard: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } finally {
    setState(() => isLoading = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        final isMobile = MediaQuery.of(context).size.width < 600;
        
        if (isLoading) {
          return Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: _loadLeaderboard,
          child: ListView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            children: [
              _buildHeader(isMobile),
              SizedBox(height: 24),
              
              if (userEntry != null) ...[
                _buildUserRankCard(isMobile),
                SizedBox(height: 24),
              ],
              
              _buildLeaderboardList(isMobile),
              SizedBox(height: 80),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isMobile) {
    return GestureDetector(
      onLongPress: () => _speakText(t('Leaderboard for') + ' ' + selectedGame),
      child: Container(
        padding: EdgeInsets.all(isMobile ? 20 : 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.amber.shade400, Colors.orange.shade500],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.amber.withOpacity(0.3),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.emoji_events, size: isMobile ? 48 : 64, color: Colors.white),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('Leaderboard'),
                    style: TextStyle(
                      fontSize: isMobile ? 24 : 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    selectedGame,
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserRankCard(bool isMobile) {
    final rankText = '#${userEntry!.rank}';
    final scoreText = '${userEntry!.score}';
    
    return GestureDetector(
      onLongPress: () => _speakText(
        '${t('Your Rank:')} $rankText. ${t('Score:')} $scoreText ${t('points')}'
      ),
      child: Container(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blue.shade300, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade600,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person, color: Colors.white, size: isMobile ? 24 : 32),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('Your Rank'),
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    rankText,
                    style: TextStyle(
                      fontSize: isMobile ? 24 : 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  t('Score'),
                  style: TextStyle(
                    fontSize: isMobile ? 12 : 14,
                    color: Colors.black54,
                  ),
                ),
                Text(
                  scoreText,
                  style: TextStyle(
                    fontSize: isMobile ? 20 : 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardList(bool isMobile) {
    if (topScores.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.emoji_events_outlined, size: 64, color: Colors.grey.shade400),
              SizedBox(height: 16),
              Text(
                t('No scores yet'),
                style: TextStyle(
                  fontSize: isMobile ? 18 : 20,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 8),
              Text(
                t('Be the first to complete a tutorial!'),
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: isMobile ? 50 : 60,
                  child: Text(
                    t('Rank'),
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    t('Player'),
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                SizedBox(
                  width: isMobile ? 70 : 80,
                  child: Text(
                    t('Score'),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: topScores.length,
            itemBuilder: (context, index) {
              final entry = topScores[index];
              final rank = index + 1;
              return _buildLeaderboardEntry(entry, rank, isMobile);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardEntry(LeaderboardEntry entry, int rank, bool isMobile) {
    final isTopThree = rank <= 3;
    final medalColors = [Colors.amber, Colors.grey.shade400, Colors.orange.shade700];
    final isCurrentUser = entry.userId == supabase.auth.currentUser?.id;
    
    return GestureDetector(
      onLongPress: () => _speakText(
        '${t('Rank')} $rank. ${entry.username}. ${t('Score:')} ${entry.score}'
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 20,
          vertical: isMobile ? 12 : 16,
        ),
        decoration: BoxDecoration(
          color: isCurrentUser
              ? Colors.blue.shade50
              : (isTopThree ? Colors.amber.shade50 : Colors.white),
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade200),
            left: isCurrentUser
                ? BorderSide(color: Colors.blue.shade600, width: 4)
                : BorderSide.none,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: isMobile ? 50 : 60,
              child: Row(
                children: [
                  if (isTopThree)
                    Icon(
                      Icons.emoji_events,
                      color: medalColors[rank - 1],
                      size: isMobile ? 24 : 28,
                    )
                  else
                    Text(
                      '$rank',
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                ],
              ),
            ),
            
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.username,
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: isTopThree || isCurrentUser
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isCurrentUser
                            ? Colors.blue.shade700
                            : Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isCurrentUser)
                    Container(
                      margin: EdgeInsets.only(left: 8),
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade600,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        t('You'),
                        style: TextStyle(
                          fontSize: isMobile ? 10 : 12,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            SizedBox(
              width: isMobile ? 70 : 80,
              child: Text(
                '${entry.score}',
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: isTopThree
                      ? Colors.amber.shade700
                      : (isCurrentUser ? Colors.blue.shade700 : Colors.black87),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// DATA MODELS
enum AchievementType {
  levelsCompleted,
  gameCompletion,
  starsEarned,
  familyConnections,
  expertCompletion,
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final bool unlocked;
  final int requirement;
  final int currentProgress;
  final AchievementType type;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.unlocked,
    required this.requirement,
    required this.currentProgress,
    required this.type,
  });
}

class LeaderboardEntry {
  final String userId;
  final String username;
  final int score;
  final int completionTime;
  final int hintsUsed;
  final int rank;

  LeaderboardEntry({
    required this.userId,
    required this.username,
    required this.score,
    required this.completionTime,
    required this.hintsUsed,
    this.rank = 0,
  });
}

class AchievementBadge extends StatelessWidget {
  final Achievement achievement;
  final bool isTtsEnabled;
  final Function(String) onTtsSpeak;

  const AchievementBadge({
    super.key,
    required this.achievement,
    required this.isTtsEnabled,
    required this.onTtsSpeak,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        String t(String key) {
          return TranslationService.translate(key, languageProvider.language);
        }

        String achievementTts = '${achievement.title}. ${achievement.description}.';
        if (achievement.unlocked) {
          achievementTts += ' ${t('This achievement is unlocked!')}';
        } else {
          String progressText = _getProgressText(t);
          achievementTts += ' ${t('Progress: ')}$progressText. ${t('Not yet unlocked.')}';
        }

        return GestureDetector(
          onLongPress: () => onTtsSpeak(achievementTts),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            decoration: BoxDecoration(
              color: achievement.unlocked ? Colors.white : Colors.grey[100],
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color: achievement.unlocked ? Colors.green : Colors.grey[400]!,
                width: 2,
              ),
              boxShadow: achievement.unlocked
                  ? [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Stack(
                    children: [
                      GestureDetector(
                        onLongPress: () => onTtsSpeak(
                          '${t('Achievement badge for ')}${achievement.title}',
                        ),
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: achievement.unlocked
                                ? Colors.transparent
                                : Colors.grey[300],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              achievement.imagePath,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              color: achievement.unlocked
                                  ? null
                                  : Colors.grey.withOpacity(0.6),
                              colorBlendMode: achievement.unlocked
                                  ? null
                                  : BlendMode.modulate,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: achievement.unlocked
                                        ? Colors.blue[100]
                                        : Colors.grey[300],
                                  ),
                                  child: Icon(
                                    Icons.emoji_events,
                                    color: achievement.unlocked
                                        ? Colors.blue[700]
                                        : Colors.grey[500],
                                    size: 30,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      if (achievement.unlocked)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onLongPress: () =>
                                onTtsSpeak(t('Achievement unlocked checkmark')),
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onLongPress: () => onTtsSpeak(achievement.title),
                          child: Text(
                            achievement.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: achievement.unlocked
                                  ? Colors.black
                                  : Colors.grey[600],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onLongPress: () => onTtsSpeak(achievement.description),
                          child: Text(
                            achievement.description,
                            style: TextStyle(
                              fontSize: 14,
                              color: achievement.unlocked
                                  ? Colors.grey[700]
                                  : Colors.grey[500],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (!achievement.unlocked) ...[
                          GestureDetector(
                            onLongPress: () => onTtsSpeak(
                                '${t('Progress: ')}${_getProgressText(t)}'),
                            child: Row(
                              children: [
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: achievement.currentProgress /
                                        achievement.requirement,
                                    backgroundColor: Colors.grey[300],
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.blue[400]!),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _getProgressText(t),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          GestureDetector(
                            onLongPress: () =>
                                onTtsSpeak(t('This achievement is unlocked!')),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green[600],
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  t('Unlocked!'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.green[600],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getProgressText(String Function(String) t) {
    switch (achievement.type) {
      case AchievementType.expertCompletion:
        return achievement.currentProgress > 0
            ? t('Completed!')
            : t('Not yet achieved');
      default:
        return '${achievement.currentProgress}/${achievement.requirement}';
    }
  }
}