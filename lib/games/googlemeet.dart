import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/tts_service.dart';

class GoogleMeetAdventureGame extends StatefulWidget {
  const GoogleMeetAdventureGame({super.key});

  @override
  State<GoogleMeetAdventureGame> createState() =>
      _GoogleMeetAdventureGameState();
}

class _GoogleMeetAdventureGameState extends State<GoogleMeetAdventureGame>
    with TickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  int currentLevel = 0;
  int totalStars = 0;
  bool isAudioOn = true;
  bool isVideoOn = true;
  bool isScreenSharing = false;
  bool _isTtsEnabled = false;
  String _currentLanguage = 'English';
  List<String> unlockedFamilyMembers = ['Grandma Rose'];
  
  // NEW: Score tracking for leaderboard
  DateTime? gameStartTime;
  int hintsUsed = 0;

  late AnimationController _celebrationController;
  late AnimationController _pulseController;
  late FlutterTts flutterTts;

  // Translation maps
  final Map<String, Map<String, String>> _translations = {
    // Game title and UI
    'game_title': {
      'English': 'Google Meet Family Adventure',
      'Tagalog': 'Google Meet Pamilyang Pakikipagsapalaran'
    },
    'tts_on': {'English': 'TTS On', 'Tagalog': 'TTS Naka-on'},
    'reading': {'English': 'Reading:', 'Tagalog': 'Binabasa:'},
    'settings': {'English': 'Settings', 'Tagalog': 'Mga Setting'},

    // Instructions
    'tts_tooltip_on': {
      'English': 'Turn off voice (currently: long press text to hear)',
      'Tagalog':
          'I-off ang tinig (kasalukuyan: long press sa teksto para marinig)'
    },
    'tts_tooltip_off': {
      'English': 'Turn on voice (will allow long press to hear text)',
      'Tagalog': 'I-on ang tinig (makakapag-long press sa teksto para marinig)'
    },
    'stars_earned': {
      'English': 'You have earned {stars} stars',
      'Tagalog': 'Nakakuha ka ng {stars} bituin'
    },
    'long_press_hint': {
      'English': '💡 Long press any text to hear it read aloud!',
      'Tagalog': '💡 Long press sa kahit anong teksto para marinig!'
    },
    'enable_tts_message': {
      'English': 'Enable "Read Text Aloud" in Settings to use this feature',
      'Tagalog':
          'I-enable ang "Basahin ang Teksto" sa Settings para magamit ito'
    },
    'tts_on_message': {
      'English':
          'Text to speech is now on. Long press any text to hear it read aloud.',
      'Tagalog':
          'Naka-on na ang text to speech. Long press sa kahit anong teksto para marinig.'
    },

    // Progress
    'level_progress': {
      'English': 'Level {current} of {total}',
      'Tagalog': 'Level {current} ng {total}'
    },
    'progress_description': {
      'English':
          'You are on level {current} of {total}. Progress: {percent} percent complete.',
      'Tagalog':
          'Nasa level {current} ka ng {total}. Progress: {percent} porsyento na.'
    },

    // Level content
    'your_task': {'English': 'Your Task:', 'Tagalog': 'Ang Iyong Gawain:'},
    'tip': {'English': 'Tip:', 'Tagalog': 'Tip:'},

    // Mock interface
    'camera_on': {
      'English': 'Grandma Rose is visible on camera',
      'Tagalog': 'Nakikita si Lola Rose sa camera'
    },
    'camera_off': {
      'English': 'Camera is turned off. Grandma Rose is not visible',
      'Tagalog': 'Naka-off ang camera. Hindi nakikita si Lola Rose'
    },
    'grandma_rose': {'English': 'Grandma Rose', 'Tagalog': 'Lola Rose'},
    'camera_is_off': {
      'English': 'Camera is off',
      'Tagalog': 'Naka-off ang camera'
    },

    // Control buttons
    'mute': {'English': 'Mute', 'Tagalog': 'Mute'},
    'unmute': {'English': 'Unmute', 'Tagalog': 'Unmute'},
    'stop_video': {'English': 'Stop Video', 'Tagalog': 'Stop Video'},
    'start_video': {'English': 'Start Video', 'Tagalog': 'Start Video'},
    'present': {'English': 'Present', 'Tagalog': 'Present'},
    'add_people': {'English': 'Add People', 'Tagalog': 'Add People'},
    'button': {'English': 'button', 'Tagalog': 'button'},

    // Join meeting
    'join_meeting': {'English': 'Join Meeting', 'Tagalog': 'Sumali sa Meeting'},
    'join_meeting_description': {
      'English': 'Join Meeting - Tap this button to connect with Emma',
      'Tagalog': 'Sumali sa Meeting - I-tap ang button para kumonekta kay Emma'
    },

    // Meeting link
    'meeting_link_from': {
      'English': 'Meeting link from Margaret:',
      'Tagalog': 'Meeting link mula kay Margaret:'
    },
    'join_with_link': {
      'English': 'Join with Link',
      'Tagalog': 'Sumali gamit ang Link'
    },
    'join_with_link_instruction': {
      'English': 'Meeting link from Margaret. Tap Join with Link to connect.',
      'Tagalog':
          'Meeting link mula kay Margaret. I-tap ang Sumali gamit ang Link para kumonekta.'
    },

    // Success dialog
    'wonderful_job': {'English': 'Wonderful Job!', 'Tagalog': 'Napakagaling!'},
    'next_level': {'English': 'Next Level', 'Tagalog': 'Susunod na Level'},
    'celebrate': {'English': 'Celebrate!', 'Tagalog': 'Ipagdiwang!'},
    'review': {'English': 'Review', 'Tagalog': 'Ulitin'},

    // Game completion
    'congratulations': {
      'English': '🎉 Congratulations! 🎉',
      'Tagalog': '🎉 Binabati Kita! 🎉'
    },
    'google_meet_expert': {
      'English':
          "You're now a Google Meet expert!\nYour family is so proud of you!",
      'Tagalog':
          'Google Meet expert ka na!\nNapakatalino mo sa paningin ng iyong pamilya!'
    },
    'completed_all_levels': {
      'English':
          "You've completed all levels!\nYou're now a Google Meet expert!",
      'Tagalog': 'Natapos mo na ang lahat ng level!\nGoogle Meet expert ka na!'
    },
    'total_stars_earned': {
      'English': 'Total Stars Earned: {stars}',
      'Tagalog': 'Kabuuang Bituin: {stars}'
    },
    'family_members_connected': {
      'English': 'Family Members Connected: {count}',
      'Tagalog': 'Miyembro ng Pamilyang Nakonekta: {count}'
    },
    'stats_description': {
      'English':
          'You earned {stars} total stars and connected with {count} family members',
      'Tagalog':
          'Nakakuha ka ng {stars} bituin at nakakonekta sa {count} miyembro ng pamilya'
    },
    'return_home': {'English': 'Return Home', 'Tagalog': 'Bumalik sa Home'},
    'your_score': {'English': 'Your Score', 'Tagalog': 'Iyong Puntos'},
    'points': {'English': 'points', 'Tagalog': 'puntos'},
    'view_leaderboard': {
      'English': 'View Leaderboard',
      'Tagalog': 'Tingnan ang Leaderboard'
    },
    'new_high_score': {
      'English': 'New high score: {score} points!',
      'Tagalog': 'Bagong mataas na puntos: {score}!'
    },

    // Family section
    'family_connections': {
      'English': 'Your Family Connections',
      'Tagalog': 'Ang Iyong Koneksyon sa Pamilya'
    },
    'connected_with': {
      'English': 'Connected with {member}',
      'Tagalog': 'Nakakonekta kay {member}'
    },

    // Achievements
    'achievement_unlocked': {
      'English': 'Achievement Unlocked!',
      'Tagalog': 'Nakuha ang Achievement!'
    },

    // Level 0
    'level_0_title': {
      'English': 'Welcome to the Family Café!',
      'Tagalog': 'Maligayang Pagdating sa Family Café!'
    },
    'level_0_description': {
      'English':
          'Grandma Rose wants to connect with her family. Help her learn Google Meet!',
      'Tagalog':
          'Gusto ni Lola Rose na kumonekta sa kanyang pamilya. Tulungan siya na matuto ng Google Meet!'
    },
    'level_0_scenario': {
      'English':
          "Your granddaughter Emma just moved to college and misses your famous cookies. Let's learn how to video call her!",
      'Tagalog':
          'Lumipat na sa kolehiyo si Emma at na-miss niya ang iyong mga cookies. Matuto tayo kung paano mag-video call sa kanya!'
    },
    'level_0_task': {
      'English': "Find and tap the 'Join Meeting' button",
      'Tagalog': 'Hanapin at i-tap ang button na "Sumali sa Meeting"'
    },
    'level_0_instruction': {
      'English': "Look for the large green button that says 'Join Meeting'",
      'Tagalog':
          'Hanapin ang malaking berdeng button na nagsasabing "Sumali sa Meeting"'
    },
    'level_0_family': {
      'English': 'Emma (Granddaughter)',
      'Tagalog': 'Emma (Apo)'
    },
    'level_0_reward': {
      'English': "You've unlocked Emma! She's so happy to see you!",
      'Tagalog': 'Naka-unlock mo na si Emma! Masayang-masaya siyang makita ka!'
    },

    // Level 1
    'level_1_title': {
      'English': 'Getting Ready for the Call',
      'Tagalog': 'Paghahanda para sa Tawag'
    },
    'level_1_description': {
      'English': "Before joining, let's make sure you look and sound great!",
      'Tagalog':
          'Bago sumali, siguraduhin nating maganda ang itsura at tunog mo!'
    },
    'level_1_scenario': {
      'English':
          "Emma can't wait to see your face! But first, let's check your camera and microphone.",
      'Tagalog':
          'Hindi na makapaghintay si Emma na makita ka! Pero una, tingnan natin ang camera at microphone mo.'
    },
    'level_1_task': {
      'English': 'Turn your camera ON',
      'Tagalog': 'I-ON ang iyong camera'
    },
    'level_1_instruction': {
      'English':
          'Tap the camera button to make sure Emma can see your beautiful smile',
      'Tagalog':
          'I-tap ang camera button para makita ni Emma ang magandang ngiti mo'
    },
    'level_1_family': {
      'English': 'Emma (Granddaughter)',
      'Tagalog': 'Emma (Apo)'
    },
    'level_1_reward': {
      'English': 'Perfect! Emma says you look wonderful today!',
      'Tagalog': 'Perpekto! Sabi ni Emma napakaganda mo ngayong araw!'
    },

    // Level 2
    'level_2_title': {
      'English': 'Finding Your Voice',
      'Tagalog': 'Paghanap ng Iyong Tinig'
    },
    'level_2_description': {
      'English': "Now let's make sure Emma can hear your voice clearly",
      'Tagalog':
          'Ngayon, siguraduhin nating marinig ni Emma ang iyong boses nang malinaw'
    },
    'level_2_scenario': {
      'English': 'Emma is waving at the camera but can\'t hear you yet!',
      'Tagalog': 'Kumakaway si Emma sa camera pero hindi ka pa niya naririnig!'
    },
    'level_2_task': {
      'English': 'Turn your microphone ON',
      'Tagalog': 'I-ON ang iyong microphone'
    },
    'level_2_instruction': {
      'English': 'Tap the microphone button so Emma can hear your voice',
      'Tagalog': 'I-tap ang microphone button para marinig ni Emma ang boses mo'
    },
    'level_2_family': {
      'English': 'Emma (Granddaughter)',
      'Tagalog': 'Emma (Apo)'
    },
    'level_2_reward': {
      'English': '"Hi Grandma! I can hear you perfectly now!" - Emma',
      'Tagalog': '"Hi Lola! Marinig na kita nang malinaw!" - Emma'
    },

    // Level 3
    'level_3_title': {
      'English': 'Sunday Family Brunch',
      'Tagalog': 'Sunday na Pamilyang Almusal'
    },
    'level_3_description': {
      'English': 'The whole family wants to join for Sunday brunch!',
      'Tagalog': 'Gusto ng buong pamilya na sumali sa Sunday brunch!'
    },
    'level_3_scenario': {
      'English':
          'Your son David and daughter-in-law Sarah want to join the call with their kids.',
      'Tagalog':
          'Gusto ng anak mong si David at manugang na si Sarah na sumali sa tawag kasama ang kanilang mga anak.'
    },
    'level_3_task': {
      'English': 'Add family members to the call',
      'Tagalog': 'Magdagdag ng mga miyembro ng pamilya sa tawag'
    },
    'level_3_instruction': {
      'English': "Tap 'Add People' and invite David's family",
      'Tagalog':
          'I-tap ang "Magdagdag ng Tao" at imbitahan ang pamilya ni David'
    },
    'level_3_family': {
      'English': "David's Family",
      'Tagalog': 'Pamilya ni David'
    },
    'level_3_reward': {
      'English': 'The whole family is here! Time for virtual brunch!',
      'Tagalog': 'Nandito na ang buong pamilya! Oras na para sa virtual brunch!'
    },

    // Level 4
    'level_4_title': {
      'English': 'Sharing Precious Memories',
      'Tagalog': 'Pagbabahagi ng Mahalagang Alaala'
    },
    'level_4_description': {
      'English': 'Show everyone your new photo album from the garden',
      'Tagalog': 'Ipakita sa lahat ang bagong photo album mo mula sa hardin'
    },
    'level_4_scenario': {
      'English':
          'You took beautiful photos of your roses and want to share them with everyone!',
      'Tagalog':
          'Kumuha ka ng magagandang larawan ng iyong mga rosas at gusto mong ibahagi sa lahat!'
    },
    'level_4_task': {
      'English': 'Share your screen to show photos',
      'Tagalog': 'I-share ang iyong screen para ipakita ang mga larawan'
    },
    'level_4_instruction': {
      'English': "Tap 'Present Now' to share your photo album",
      'Tagalog': 'I-tap ang "Magpresenta" para ibahagi ang photo album mo'
    },
    'level_4_family': {'English': 'Whole Family', 'Tagalog': 'Buong Pamilya'},
    'level_4_reward': {
      'English':
          '"Your garden looks amazing, Mom!" - The whole family loves your photos!',
      'Tagalog':
          '"Ang ganda ng hardin mo, Nanay!" - Gustung-gusto ng buong pamilya ang mga larawan mo!'
    },

    // Level 5
    'level_5_title': {
      'English': "Grandparents' Game Night",
      'Tagalog': 'Game Night ng mga Lolo at Lola'
    },
    'level_5_description': {
      'English': 'Connect with other grandparents for weekly game night',
      'Tagalog':
          'Kumonekta sa ibang mga lolo at lola para sa lingguhang game night'
    },
    'level_5_scenario': {
      'English':
          'Your friend Margaret invited you to the weekly virtual game night with other grandparents.',
      'Tagalog':
          'Inimbitahan ka ng kaibigan mong si Margaret sa lingguhang virtual game night kasama ang ibang mga lolo at lola.'
    },
    'level_5_task': {
      'English': 'Join a scheduled meeting',
      'Tagalog': 'Sumali sa naka-schedule na meeting'
    },
    'level_5_instruction': {
      'English': 'Use the meeting link Margaret sent you',
      'Tagalog': 'Gamitin ang meeting link na ipinadala ni Margaret'
    },
    'level_5_family': {
      'English': 'Margaret & Friends',
      'Tagalog': 'Margaret at mga Kaibigan'
    },
    'level_5_reward': {
      'English': "You've joined the Grandparents' Club! New friends unlocked!",
      'Tagalog': 'Sumali ka na sa Grandparents\' Club! May mga bagong kaibigan!'
    },
  };

  // Dynamic levels based on language
  List<GameLevel> get levels => [
        GameLevel(
          id: 0,
          title: _t('level_0_title'),
          description: _t('level_0_description'),
          scenario: _t('level_0_scenario'),
          task: _t('level_0_task'),
          instruction: _t('level_0_instruction'),
          familyMember: _t('level_0_family'),
          reward: _t('level_0_reward'),
          difficulty: 1,
        ),
        GameLevel(
          id: 1,
          title: _t('level_1_title'),
          description: _t('level_1_description'),
          scenario: _t('level_1_scenario'),
          task: _t('level_1_task'),
          instruction: _t('level_1_instruction'),
          familyMember: _t('level_1_family'),
          reward: _t('level_1_reward'),
          difficulty: 1,
        ),
        GameLevel(
          id: 2,
          title: _t('level_2_title'),
          description: _t('level_2_description'),
          scenario: _t('level_2_scenario'),
          task: _t('level_2_task'),
          instruction: _t('level_2_instruction'),
          familyMember: _t('level_2_family'),
          reward: _t('level_2_reward'),
          difficulty: 1,
        ),
        GameLevel(
          id: 3,
          title: _t('level_3_title'),
          description: _t('level_3_description'),
          scenario: _t('level_3_scenario'),
          task: _t('level_3_task'),
          instruction: _t('level_3_instruction'),
          familyMember: _t('level_3_family'),
          reward: _t('level_3_reward'),
          difficulty: 2,
        ),
        GameLevel(
          id: 4,
          title: _t('level_4_title'),
          description: _t('level_4_description'),
          scenario: _t('level_4_scenario'),
          task: _t('level_4_task'),
          instruction: _t('level_4_instruction'),
          familyMember: _t('level_4_family'),
          reward: _t('level_4_reward'),
          difficulty: 3,
        ),
        GameLevel(
          id: 5,
          title: _t('level_5_title'),
          description: _t('level_5_description'),
          scenario: _t('level_5_scenario'),
          task: _t('level_5_task'),
          instruction: _t('level_5_instruction'),
          familyMember: _t('level_5_family'),
          reward: _t('level_5_reward'),
          difficulty: 2,
        ),
      ];

  @override
  void initState() {
    super.initState();
    gameStartTime = DateTime.now(); // Track start time
    
    _celebrationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);

    _initTts();
    _loadLanguagePreference();
    _loadTtsPreference();
    _loadGameProgress();
  }

  // Translation helper method
  String _t(String key, {Map<String, String>? params}) {
    String translation = _translations[key]?[_currentLanguage] ?? key;

    // Replace parameters if provided
    if (params != null) {
      params.forEach((key, value) {
        translation = translation.replaceAll('{$key}', value);
      });
    }

    return translation;
  }

  Future<void> _initTts() async {
    flutterTts = FlutterTts();
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);
  }

  // Load language preference from user settings
  Future<void> _loadLanguagePreference() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final response = await supabase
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

  // Load existing game progress from database
  Future<void> _loadGameProgress() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final response = await supabase
            .from('game_progress')
            .select('*')
            .eq('user_id', user.id)
            .eq('game_type', 'Google Meet Adventure')
            .maybeSingle();

        if (response != null) {
          setState(() {
            currentLevel = response['current_level'] ?? 0;
            totalStars = response['total_stars'] ?? 0;

            // Parse unlocked family members
            final familyData = response['unlocked_family_members'];
            if (familyData != null && familyData is String) {
              unlockedFamilyMembers =
                  familyData.split(',').where((s) => s.isNotEmpty).toList();
            } else {
              unlockedFamilyMembers = ['Grandma Rose'];
            }

            if (unlockedFamilyMembers.isEmpty) {
              unlockedFamilyMembers = ['Grandma Rose'];
            }
          });
        }
      }
    } catch (e) {
      print('No existing game progress found or error loading: $e');
    }
  }

  // Save game progress to database
  Future<void> _saveGameProgress() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final existingRecord = await supabase
            .from('game_progress')
            .select('id')
            .eq('user_id', user.id)
            .eq('game_type', 'Google Meet Adventure')
            .maybeSingle();

        final gameData = {
          'user_id': user.id,
          'game_type': 'Google Meet Adventure',
          'current_level': currentLevel,
          'total_stars': totalStars,
          'unlocked_family_members': unlockedFamilyMembers.join(','),
          'game_completed': currentLevel >= levels.length,
          'completed_without_hints': hintsUsed < 5,
          'updated_at': DateTime.now().toIso8601String(),
        };

        if (existingRecord != null) {
          await supabase
              .from('game_progress')
              .update(gameData)
              .eq('user_id', user.id)
              .eq('game_type', 'Google Meet Adventure');
        } else {
          gameData['created_at'] = DateTime.now().toIso8601String();
          await supabase.from('game_progress').insert(gameData);
        }

        await _checkAndUnlockAchievements();
      }
    } catch (e) {
      print('Error saving game progress: $e');
    }
  }

  // NEW: Calculate score based on performance
  int _calculateScore() {
    if (gameStartTime == null) return 0;
    
    final completionTime = DateTime.now().difference(gameStartTime!).inSeconds;
    
    int score = 1000; // Base score
    
    // Add bonus for stars earned (100 per star)
    score += (totalStars * 100);
    
    // Deduct points for hints used (20 points per hint)
    score -= (hintsUsed * 20);
    
    // Bonus for quick completion (under 10 minutes = 300 bonus)
    if (completionTime < 600) {
      score += 300;
    } else if (completionTime < 900) { // under 15 minutes = 150 bonus
      score += 150;
    }
    
    // Bonus for completing without heavy hint usage
    if (hintsUsed < 5) {
      score += 200;
    }
    
    return score.clamp(0, 3000); // Max 3000 points
  }

  // NEW: Save score to leaderboard
  Future<void> _saveScoreToLeaderboard() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;
      
      final score = _calculateScore();
      final completionTime = DateTime.now().difference(gameStartTime!).inSeconds;
      
      // Check if user already has a score
      final existingScore = await supabase
          .from('leaderboard')
          .select('score')
          .eq('user_id', user.id)
          .eq('game_name', 'Google Meet Adventure')
          .maybeSingle();
      
      // Only update if new score is higher
      if (existingScore == null || score > (existingScore['score'] ?? 0)) {
        await supabase.from('leaderboard').upsert({
          'user_id': user.id,
          'game_name': 'Google Meet Adventure',
          'score': score,
          'completion_time': completionTime,
          'hints_used': hintsUsed,
          'updated_at': DateTime.now().toIso8601String(),
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.emoji_events, color: Colors.amber),
                  SizedBox(width: 8),
                  Text(_t('new_high_score', params: {'score': score.toString()})),
                ],
              ),
              backgroundColor: Colors.green.shade700,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
      
    } catch (e) {
      print('Error saving score: $e');
    }
  }

  // Check for new achievements and unlock them
  Future<void> _checkAndUnlockAchievements() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final achievementChecks = [
        {'id': 'hello_emma', 'level': 1},
        {'id': 'camera_ready', 'level': 2},
        {'id': 'voice_activated', 'level': 3},
        {'id': 'family_reunion', 'level': 4},
        {'id': 'photo_sharer', 'level': 5},
        {'id': 'social_butterfly', 'level': 6},
      ];

      if (totalStars >= 10) {
        await _unlockAchievement('star_collector');
      }

      for (final achievement in achievementChecks) {
        if (currentLevel >= (achievement['level'] as int)) {
          await _unlockAchievement(achievement['id'] as String);
        }
      }

      if (currentLevel >= levels.length) {
        await _unlockAchievement('google_meet_graduate');
      }

      if (unlockedFamilyMembers.length >= 5) {
        await _unlockAchievement('family_connector');
      }
    } catch (e) {
      print('Error checking achievements: $e');
    }
  }

  // Unlock individual achievement
  Future<void> _unlockAchievement(String achievementId) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final existing = await supabase
          .from('user_achievements')
          .select('id')
          .eq('user_id', user.id)
          .eq('achievement_id', achievementId)
          .maybeSingle();

      if (existing == null) {
        await supabase.from('user_achievements').insert({
          'user_id': user.id,
          'achievement_id': achievementId,
          'unlocked_at': DateTime.now().toIso8601String(),
        });

        if (mounted) {
          _showAchievementUnlocked(achievementId);
        }
      }
    } catch (e) {
      print('Error unlocking achievement $achievementId: $e');
    }
  }

  // Show achievement unlocked notification
  void _showAchievementUnlocked(String achievementId) {
    final achievementNames = {
      'hello_emma': 'Hello, Emma!',
      'camera_ready': 'I Can See You!',
      'voice_activated': 'Can You Hear Me Now?',
      'family_reunion': 'Family Reunion Host',
      'photo_sharer': 'Memory Keeper',
      'social_butterfly': 'Grandparents\' Club Member',
      'google_meet_graduate': 'Google Meet Graduate',
      'star_collector': 'Star Collector',
      'family_connector': 'Family Bridge Builder',
    };

    final achievementName =
        achievementNames[achievementId] ?? 'New Achievement';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _t('achievement_unlocked'),
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(achievementName),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade700,
        duration: Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
      ),
    );

    if (_isTtsEnabled) {
      _speakText('${_t('achievement_unlocked')}: $achievementName');
    }
  }

  // Enhanced TTS function with hint tracking
  Future<void> _speakText(String text) async {
    if (_isTtsEnabled && text.isNotEmpty) {
      try {
        hintsUsed++; // Count as hint usage
        await TTSService().speak(text);
        HapticFeedback.lightImpact();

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
                    _t('enable_tts_message'),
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

  void _toggleTts() {
    setState(() {
      _isTtsEnabled = !_isTtsEnabled;
    });

    if (_isTtsEnabled) {
      _speakText(_t('tts_on_message'));
    } else {
      flutterTts.stop();
    }
  }

  // Helper widget for long-press text-to-speech
  Widget _buildTtsText(
    String text, {
    required TextStyle style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return GestureDetector(
      onLongPress: () => _speakText(text),
      child: Container(
        decoration: _isTtsEnabled
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: Colors.blue.withOpacity(0.3),
                  width: 1,
                ),
              )
            : null,
        padding: _isTtsEnabled ? const EdgeInsets.all(2) : null,
        child: Text(
          text,
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    _pulseController.dispose();
    flutterTts.stop();
    super.dispose();
  }

  // Load TTS preference from user settings
  Future<void> _loadTtsPreference() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final response = await supabase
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

  void _completeLevel() {
    setState(() {
      totalStars += levels[currentLevel].difficulty;
      if (!unlockedFamilyMembers.contains(levels[currentLevel].familyMember)) {
        unlockedFamilyMembers.add(levels[currentLevel].familyMember);
      }
      if (currentLevel < levels.length - 1) {
        currentLevel++;
      }
    });

    _saveGameProgress();

    _celebrationController.forward().then((_) {
      _celebrationController.reset();
    });

    HapticFeedback.lightImpact();
    _showSuccessDialog();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _celebrationController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + (_celebrationController.value * 0.3),
                    child: const Icon(
                      Icons.star,
                      size: 60,
                      color: Colors.amber,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildTtsText(
                _t('wonderful_job'),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              _buildTtsText(
                levels[currentLevel].reward,
                style: const TextStyle(fontSize: 16, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (currentLevel < levels.length - 1)
                    GestureDetector(
                      onLongPress: () => _speakText(_t('next_level')),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          setState(() {
                            currentLevel++;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(_t('next_level')),
                      ),
                    ),
                  if (currentLevel >= levels.length - 1)
                    GestureDetector(
                      onLongPress: () => _speakText(_t('celebrate')),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _showGameCompletionDialog();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        icon: const Icon(Icons.celebration),
                        label: Text(_t('celebrate')),
                      ),
                    ),
                  GestureDetector(
                    onLongPress: () => _speakText(_t('review')),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: Text(_t('review')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showGameCompletionDialog() {
    final score = _calculateScore();
    _saveScoreToLeaderboard(); // Save score when game completes
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.celebration, size: 80, color: Colors.purple.shade700),
              const SizedBox(height: 16),
              _buildTtsText(
                _t('congratulations'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF27445D),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              _buildTtsText(
                _t('google_meet_expert'),
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Score Display
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade50, Colors.purple.shade50],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade300, width: 2),
                ),
                child: Column(
                  children: [
                    Text(
                      _t('your_score'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '$score',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    Text(
                      _t('points'),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              GestureDetector(
                onLongPress: () => _speakText(
                  _t(
                    'stats_description',
                    params: {
                      'stars': totalStars.toString(),
                      'count': unlockedFamilyMembers.length.toString(),
                    },
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 8),
                          _buildTtsText(
                            _t(
                              'total_stars_earned',
                              params: {'stars': totalStars.toString()},
                            ),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildTtsText(
                        _t(
                          'family_members_connected',
                          params: {
                            'count': unlockedFamilyMembers.length.toString()
                          },
                        ),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // View Leaderboard Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                    Navigator.pushNamed(context, '/achievements');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  icon: const Icon(Icons.leaderboard),
                  label: Text(_t('view_leaderboard')),
                ),
              ),
              
              SizedBox(height: 8),
              
              // Return Home Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.green.shade700,
                    side: BorderSide(color: Colors.green.shade700, width: 2),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  icon: const Icon(Icons.home),
                  label: Text(_t('return_home')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        title: GestureDetector(
          onLongPress: () => _speakText(_t('game_title')),
          child: Text(
            _t('game_title'),
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          // TTS Toggle Button with tooltip
          Tooltip(
            message:
                _isTtsEnabled ? _t('tts_tooltip_on') : _t('tts_tooltip_off'),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              child: IconButton(
                onPressed: _toggleTts,
                icon: Icon(
                  _isTtsEnabled ? Icons.volume_up : Icons.volume_off,
                  size: 28,
                  color: _isTtsEnabled ? Colors.amber : Colors.white,
                ),
                style: IconButton.styleFrom(
                  backgroundColor:
                      _isTtsEnabled ? Colors.white.withOpacity(0.2) : null,
                ),
              ),
            ),
          ),
          // Stars Counter
          GestureDetector(
            onLongPress: () => _speakText(
              _t('stars_earned', params: {'stars': totalStars.toString()}),
            ),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    "$totalStars",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Instructions for TTS
                if (_isTtsEnabled)
                  GestureDetector(
                    onLongPress: () => _speakText(_t('long_press_hint')),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue.shade700,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _t('long_press_hint'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1565C0),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Progress indicator
                _buildProgressIndicator(),

                const SizedBox(height: 24),

                // Current level content
                _buildLevelContent(),

                const SizedBox(height: 32),

                // Mock Google Meet interface
                _buildMockGoogleMeetInterface(),

                const SizedBox(height: 24),

                // Family members section
                _buildFamilyMembersSection(),
              ],
            ),
          ),
          // TTS Indicator when enabled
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
  }

  Widget _buildProgressIndicator() {
    return GestureDetector(
      onLongPress: () => _speakText(
        _t(
          'progress_description',
          params: {
            'current': (currentLevel + 1).toString(),
            'total': levels.length.toString(),
            'percent':
                ((currentLevel + 1) / levels.length * 100).round().toString(),
          },
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade700, Colors.green.shade500],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.3),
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
                const Icon(Icons.map, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTtsText(
                    _t(
                      'level_progress',
                      params: {
                        'current': (currentLevel + 1).toString(),
                        'total': levels.length.toString(),
                      },
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (currentLevel + 1) / levels.length,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 6,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelContent() {
    if (currentLevel >= levels.length) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.celebration, size: 80, color: Colors.purple.shade700),
            const SizedBox(height: 16),
            _buildTtsText(
              _t('congratulations'),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF27445D),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            _buildTtsText(
              _t('completed_all_levels'),
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final level = levels[currentLevel];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
          _buildTtsText(
            level.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF27445D),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onLongPress: () => _speakText(level.scenario),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb, color: Colors.blue.shade700, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTtsText(
                      level.scenario,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blue.shade800,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildTtsText(
            _t('your_task'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade700,
            ),
          ),
          const SizedBox(height: 8),
          _buildTtsText(
            level.task,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF27445D),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onLongPress: () => _speakText('${_t('tip')} ${level.instruction}'),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.tips_and_updates,
                    color: Colors.amber,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTtsText(
                      level.instruction,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMockGoogleMeetInterface() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Mock video area
          GestureDetector(
            onLongPress: () => _speakText(
              isVideoOn ? _t('camera_on') : _t('camera_off'),
            ),
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade900, Colors.purple.shade900],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.green.shade700,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _t('grandma_rose'),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (!isVideoOn)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _t('camera_is_off'),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Control buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildControlButton(
                icon: isAudioOn ? Icons.mic : Icons.mic_off,
                label: isAudioOn ? _t('mute') : _t('unmute'),
                color: isAudioOn ? Colors.grey.shade600 : Colors.red,
                onTap: () {
                  setState(() {
                    isAudioOn = !isAudioOn;
                  });
                  if (currentLevel == 2 && isAudioOn) {
                    _completeLevel();
                  }
                },
                shouldPulse: currentLevel == 2 && !isAudioOn,
              ),
              _buildControlButton(
                icon: isVideoOn ? Icons.videocam : Icons.videocam_off,
                label: isVideoOn ? _t('stop_video') : _t('start_video'),
                color: isVideoOn ? Colors.grey.shade600 : Colors.red,
                onTap: () {
                  setState(() {
                    isVideoOn = !isVideoOn;
                  });
                  if (currentLevel == 1 && isVideoOn) {
                    _completeLevel();
                  }
                },
                shouldPulse: currentLevel == 1 && !isVideoOn,
              ),
              _buildControlButton(
                icon: Icons.present_to_all,
                label: _t('present'),
                color: isScreenSharing ? Colors.green : Colors.grey.shade600,
                onTap: () {
                  setState(() {
                    isScreenSharing = !isScreenSharing;
                  });
                  if (currentLevel == 4) {
                    _completeLevel();
                  }
                },
                shouldPulse: currentLevel == 4,
              ),
              _buildControlButton(
                icon: Icons.person_add,
                label: _t('add_people'),
                color: Colors.grey.shade600,
                onTap: () {
                  if (currentLevel == 3) {
                    _completeLevel();
                  }
                },
                shouldPulse: currentLevel == 3,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Join meeting button for first level
          if (currentLevel == 0)
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + (_pulseController.value * 0.1),
                  child: SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onLongPress: () =>
                          _speakText(_t('join_meeting_description')),
                      child: ElevatedButton.icon(
                        onPressed: _completeLevel,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 8,
                        ),
                        icon: const Icon(Icons.video_call, size: 24),
                        label: Text(
                          _t('join_meeting'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

          // Meeting link for level 5
          if (currentLevel == 5)
            GestureDetector(
              onLongPress: () => _speakText(_t('join_with_link_instruction')),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  children: [
                    _buildTtsText(
                      _t('meeting_link_from'),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: _buildTtsText(
                        "meet.google.com/abc-defg-hij",
                        style: const TextStyle(
                          fontSize: 16,
                          fontFamily: 'monospace',
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onLongPress: () => _speakText(_t('join_with_link')),
                      child: ElevatedButton.icon(
                        onPressed: _completeLevel,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: const Icon(Icons.link),
                        label: Text(_t('join_with_link')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool shouldPulse = false,
  }) {
    Widget button = GestureDetector(
      onLongPress: () => _speakText('$label ${_t('button')}'),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(30),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );

    if (shouldPulse) {
      return AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 + (_pulseController.value * 0.15),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withOpacity(0.6),
                    blurRadius: 20 * _pulseController.value,
                    spreadRadius: 5 * _pulseController.value,
                  ),
                ],
              ),
              child: button,
            ),
          );
        },
      );
    }

    return button;
  }

  Widget _buildFamilyMembersSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
                Icons.family_restroom,
                color: Colors.purple.shade700,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTtsText(
                  _t('family_connections'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF27445D),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ...unlockedFamilyMembers.map(
                (member) => _buildFamilyMemberChip(member, true),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyMemberChip(String member, bool isUnlocked) {
    return GestureDetector(
      onLongPress: () =>
          _speakText(_t('connected_with', params: {'member': member})),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isUnlocked ? Colors.green.shade100 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnlocked ? Colors.green.shade300 : Colors.grey.shade400,
          ),
          boxShadow: _isTtsEnabled
              ? [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.1),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isUnlocked ? Icons.check_circle : Icons.lock,
              size: 16,
              color: isUnlocked ? Colors.green.shade700 : Colors.grey.shade600,
            ),
            const SizedBox(width: 8),
            Text(
              member,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color:
                    isUnlocked ? Colors.green.shade800 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GameLevel {
  final int id;
  final String title;
  final String description;
  final String scenario;
  final String task;
  final String instruction;
  final String familyMember;
  final String reward;
  final int difficulty;

  GameLevel({
    required this.id,
    required this.title,
    required this.description,
    required this.scenario,
    required this.task,
    required this.instruction,
    required this.familyMember,
    required this.reward,
    required this.difficulty,
  });
}