import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/tts_service.dart';
import '../dashboardsidebar.dart';

class GoogleMeetCrosswordPuzzle extends StatefulWidget {
  const GoogleMeetCrosswordPuzzle({super.key});

  @override
  State<GoogleMeetCrosswordPuzzle> createState() =>
      _GoogleMeetCrosswordPuzzleState();
}

class _GoogleMeetCrosswordPuzzleState extends State<GoogleMeetCrosswordPuzzle> {
  final supabase = Supabase.instance.client;
  bool _isTtsEnabled = false;
  String _currentLanguage = 'English';
  
  // Track completion
  DateTime? puzzleStartTime;
  int hintsUsed = 0;
  bool puzzleCompleted = false;

  // Grid size - UPDATED to match your grid (5 rows x 13 columns)
// Grid size - UPDATED to 8 rows x 14 columns
final int gridRows = 8;
final int gridCols = 14;

  
  // Selected cell for input
  int? selectedRow;
  int? selectedCol;
  String selectedDirection = 'across'; // 'across' or 'down'
  
  // Focus node for keyboard input
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _textController = TextEditingController();


// Crossword grid (8x14)
List<List<String>> grid = [];

  // Answer key
  final Map<String, String> answers = {
    '2-across': 'MIC',
    '6-across': 'CAMERA',
    '8-across': 'CALL',
    '9-across': 'FRIEND',
    '10-across': 'LINK',
    '1-down': 'VIDEO',
    '2-down': 'MUTE',
    '3-down': 'SCREEN',
    '4-down': 'FAMILY',
    '5-down': 'START',
    '7-down': 'JOIN',
  };

  // Crossword structure with EXACT positions from your Python grid
 final Map<String, CrosswordWord> words = {
  '1-down': CrosswordWord(
    number: 1,
    word: 'VIDEO',
    row: 0,
    col: 8,
    direction: 'down',
    clue: 'Moving pictures on the screen',
    clueTagalog: 'Gumagalaw na larawan sa screen',
  ),
  
  '2-across': CrosswordWord(
    number: 2,
    word: 'MIC',
    row: 1,
    col: 1,
    direction: 'across',
    clue: 'Used so others can hear your voice',
    clueTagalog: 'Ginagamit para marinig ng iba ang iyong tinig',
  ),
  
  '2-down': CrosswordWord(
    number: 2,
    word: 'MUTE',
    row: 1,
    col: 1,
    direction: 'down',
    clue: 'Turns off your voice',
    clueTagalog: 'I-off ang iyong tinig',
  ),
  
  '3-down': CrosswordWord(
    number: 3,
    word: 'SCREEN',
    row: 2,
    col: 1,
    direction: 'down',
    clue: 'What you look at on the computer or phone',
    clueTagalog: 'Ano ang tinitingnan mo sa computer o phone',
  ),
  
  '4-down': CrosswordWord(
    number: 4,
    word: 'FAMILY',
    row: 3,
    col: 12,
    direction: 'down',
    clue: 'People related to you',
    clueTagalog: 'Mga taong may kaugnayan sa iyo',
  ),
  
  '5-down': CrosswordWord(
    number: 5,
    word: 'START',
    row: 2,
    col: 5,
    direction: 'down',
    clue: 'Begin the meeting',
    clueTagalog: 'Simulan ang meeting',
  ),
  
  '6-across': CrosswordWord(
    number: 6,
    word: 'CAMERA',
    row: 3,
    col: 5,
    direction: 'across',
    clue: 'Shows your face during the meeting',
    clueTagalog: 'Nagpapakita ng iyong mukha sa meeting',
  ),
  
  '7-down': CrosswordWord(
    number: 7,
    word: 'JOIN',
    row: 4,
    col: 12,
    direction: 'down',
    clue: 'Enter an online meeting',
    clueTagalog: 'Pumasok sa online meeting',
  ),
  
  '8-across': CrosswordWord(
    number: 8,
    word: 'CALL',
    row: 4,
    col: 0,
    direction: 'across',
    clue: 'Talk to someone using a phone or computer',
    clueTagalog: 'Makipag-usap sa phone o computer',
  ),
  
  '9-across': CrosswordWord(
    number: 9,
    word: 'FRIEND',
    row: 6,
    col: 2,
    direction: 'across',
    clue: 'A person you enjoy talking to',
    clueTagalog: 'Taong masaya kang kausapin',
  ),
  
  '10-across': CrosswordWord(
    number: 10,
    word: 'LINK',
    row: 6,
    col: 10,
    direction: 'across',
    clue: 'Click this to join the meeting',
    clueTagalog: 'I-click ito para sumali sa meeting',
  ),
};

  // Translation maps
  final Map<String, Map<String, String>> _translations = {
    'puzzle_title': {
      'English': 'Google Meet Crossword Puzzle',
      'Tagalog': 'Google Meet Crossword Puzzle'
    },
    'instructions': {
      'English': 'Tap a cell and type to fill in the crossword puzzle!',
      'Tagalog': 'I-tap ang cell at mag-type para punan ang puzzle!'
    },
    'across': {'English': 'ACROSS', 'Tagalog': 'PAHALANG'},
    'down': {'English': 'DOWN', 'Tagalog': 'PABABA'},
    'clues': {'English': 'Clues', 'Tagalog': 'Mga Clue'},
    'hint': {'English': 'Show Hint', 'Tagalog': 'Ipakita ang Hint'},
    'check': {'English': 'Check Answers', 'Tagalog': 'Tingnan ang Sagot'},
    'clear': {'English': 'Clear All', 'Tagalog': 'Burahin Lahat'},
    'reveal': {'English': 'Reveal Answer', 'Tagalog': 'Ipakita ang Sagot'},
    'congratulations': {
      'English': '🎉 Congratulations! 🎉',
      'Tagalog': '🎉 Binabati Kita! 🎉'
    },
    'puzzle_complete': {
      'English': 'You\'ve completed the crossword puzzle!',
      'Tagalog': 'Natapos mo na ang crossword puzzle!'
    },
    'your_score': {'English': 'Your Score', 'Tagalog': 'Iyong Puntos'},
    'points': {'English': 'points', 'Tagalog': 'puntos'},
    'hints_used': {'English': 'Hints Used', 'Tagalog': 'Ginamit na Hints'},
    'time_taken': {'English': 'Time Taken', 'Tagalog': 'Oras na Ginugol'},
    'seconds': {'English': 'seconds', 'Tagalog': 'segundo'},
    'play_again': {'English': 'Play Again', 'Tagalog': 'Laruin Muli'},
    'back_to_games': {'English': 'Back to Games', 'Tagalog': 'Bumalik sa Games'},
    'correct': {'English': 'Correct!', 'Tagalog': 'Tama!'},
    'incorrect': {'English': 'Some answers are incorrect', 'Tagalog': 'May mga maling sagot'},
    'hint_revealed': {'English': 'Hint revealed!', 'Tagalog': 'Ipinakita ang hint!'},
    'tap_to_select': {
      'English': 'Tap a cell to start typing',
      'Tagalog': 'I-tap ang cell para magsimulang mag-type'
    },
    'tts_on': {'English': 'TTS On', 'Tagalog': 'TTS Naka-on'},
    'reading': {'English': 'Reading:', 'Tagalog': 'Binabasa:'},
    'switch_direction': {
      'English': 'Tap again to switch direction',
      'Tagalog': 'I-tap muli para lumipat ng direksyon'
    },
    'view_leaderboard': {
      'English': 'View Leaderboard',
      'Tagalog': 'Tingnan ang Leaderboard'
    },
    'new_high_score': {
      'English': 'New high score: {score} points!',
      'Tagalog': 'Bagong mataas na puntos: {score}!'
    },
  };

  @override
  void initState() {
    super.initState();
    puzzleStartTime = DateTime.now();
    _loadLanguagePreference();
    _loadTtsPreference();
    _initializeGrid();
    
    // Listen to keyboard input
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && selectedRow != null && selectedCol != null) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _textController.dispose();
    super.dispose();
  }

  String _t(String key) {
    return _translations[key]?[_currentLanguage] ?? key;
  }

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

  Future<void> _speakText(String text) async {
    if (_isTtsEnabled && text.isNotEmpty) {
      try {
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
    }
  }

  void _initializeGrid() {
  // Initialize grid with proper dimensions - 8 rows x 14 columns
  grid = List.generate(
    8,
    (i) => List.generate(14, (j) => ''),
  );

  // Define the exact grid pattern (1 = white cell, 0 = black cell)
  List<List<int>> gridPattern = [
    [0,0,0,0,0,0,0,0,1,0,0,0,0,0],  // Row 0
    [0,1,1,1,0,0,0,0,1,0,0,0,0,0],  // Row 1
    [0,1,0,0,0,1,0,0,1,0,1,0,0,0],  // Row 2
    [0,1,0,1,0,1,1,1,1,1,1,0,1,0],  // Row 3
    [1,1,1,1,0,1,0,0,1,0,1,0,1,0],  // Row 4
    [0,0,0,1,0,1,0,0,0,0,1,0,1,0],  // Row 5
    [0,0,1,1,1,1,1,1,0,0,1,1,1,1],  // Row 6
    [0,0,0,1,0,1,0,0,0,0,1,0,0,0],  // Row 7
  ];

  // Apply the pattern (1 = white/empty cell, 0 = black cell)
  for (int row = 0; row < 8; row++) {
    for (int col = 0; col < 14; col++) {
      if (gridPattern[row][col] == 1) {
        grid[row][col] = ''; // White cell - can be filled
      } else {
        grid[row][col] = '#'; // Black cell
      }
    }
  }
}

  void _selectCell(int row, int col) {
    if (grid[row][col] != '#') {
      final wasSelected = selectedRow == row && selectedCol == col;
      
      setState(() {
        selectedRow = row;
        selectedCol = col;
        
        if (wasSelected) {
          // Toggle direction if tapping same cell
          bool hasAcross = _hasAcrossWordAt(row, col);
          bool hasDown = _hasDownWordAt(row, col);
          
          if (hasAcross && hasDown) {
            selectedDirection = selectedDirection == 'across' ? 'down' : 'across';
          }
        } else {
          // Auto-detect direction based on available words
          bool hasAcross = _hasAcrossWordAt(row, col);
          bool hasDown = _hasDownWordAt(row, col);
          
          if (hasAcross && !hasDown) {
            selectedDirection = 'across';
          } else if (hasDown && !hasAcross) {
            selectedDirection = 'down';
          }
        }
      });
      
      // Request focus for keyboard input
      _focusNode.requestFocus();
    }
  }

  bool _hasAcrossWordAt(int row, int col) {
    return words.values.any((word) =>
        word.direction == 'across' &&
        word.row == row &&
        col >= word.col &&
        col < word.col + word.word.length);
  }

  bool _hasDownWordAt(int row, int col) {
    return words.values.any((word) =>
        word.direction == 'down' &&
        word.col == col &&
        row >= word.row &&
        row < word.row + word.word.length);
  }

  void _handleKeyPress(String key) {
    if (selectedRow == null || selectedCol == null) return;

    setState(() {
      if (key == 'Backspace' || key == '\u0008') {
        grid[selectedRow!][selectedCol!] = '';
        _moveToPrevious();
      } else if (key.length == 1 && RegExp(r'[A-Za-z]').hasMatch(key)) {
        grid[selectedRow!][selectedCol!] = key.toUpperCase();
        _moveToNext();
      }
    });
  }

  void _moveToNext() {
    if (selectedDirection == 'across') {
      if (selectedCol! < gridCols - 1 && grid[selectedRow!][selectedCol! + 1] != '#') {
        selectedCol = selectedCol! + 1;
      }
    } else {
      if (selectedRow! < gridRows - 1 && grid[selectedRow! + 1][selectedCol!] != '#') {
        selectedRow = selectedRow! + 1;
      }
    }
  }

  void _moveToPrevious() {
    if (selectedDirection == 'across') {
      if (selectedCol! > 0 && grid[selectedRow!][selectedCol! - 1] != '#') {
        selectedCol = selectedCol! - 1;
      }
    } else {
      if (selectedRow! > 0 && grid[selectedRow! - 1][selectedCol!] != '#') {
        selectedRow = selectedRow! - 1;
      }
    }
  }

  void _showHint(String wordKey) {
    final word = words[wordKey]!;
    hintsUsed++;
    
    // Reveal first letter
    if (word.direction == 'across') {
      setState(() {
        grid[word.row][word.col] = word.word[0];
      });
    } else {
      setState(() {
        grid[word.row][word.col] = word.word[0];
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_t('hint_revealed')),
        backgroundColor: Colors.orange.shade600,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _checkAnswers() {
    bool allCorrect = true;

    words.forEach((key, word) {
      String userAnswer = '';
      
      if (word.direction == 'across') {
        for (int i = 0; i < word.word.length; i++) {
          userAnswer += grid[word.row][word.col + i];
        }
      } else {
        for (int i = 0; i < word.word.length; i++) {
          userAnswer += grid[word.row + i][word.col];
        }
      }

      if (userAnswer != word.word) {
        allCorrect = false;
      }
    });

    if (allCorrect) {
      _showCompletionDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t('incorrect')),
          backgroundColor: Colors.red.shade600,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showCompletionDialog() {
    setState(() {
      puzzleCompleted = true;
    });

    final score = _calculateScore();
    final timeTaken = DateTime.now().difference(puzzleStartTime!).inSeconds;
    
    // Save score to leaderboard
    _saveScoreToLeaderboard(score, timeTaken);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.celebration, size: 80, color: Colors.amber.shade700),
                SizedBox(height: 16),
                Text(
                  _t('congratulations'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF27445D),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12),
                Text(
                  _t('puzzle_complete'),
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(16),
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
                        style: TextStyle(fontSize: 14, color: Colors.black87),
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
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      SizedBox(height: 12),
                      Text(
                        '${_t('hints_used')}: $hintsUsed',
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        '${_t('time_taken')}: $timeTaken ${_t('seconds')}',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                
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
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(Icons.leaderboard),
                    label: Text(_t('view_leaderboard')),
                  ),
                ),
                
                SizedBox(height: 8),
                
                // Play Again Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _resetPuzzle();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(Icons.refresh),
                    label: Text(_t('play_again')),
                  ),
                ),
                
                SizedBox(height: 8),
                
                // Back to Games Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue.shade700,
                      side: BorderSide(color: Colors.blue.shade700, width: 2),
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(Icons.arrow_back),
                    label: Text(_t('back_to_games')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int _calculateScore() {
    int score = 1000; // Base score
    score -= (hintsUsed * 50); // -50 per hint
    
    final timeTaken = DateTime.now().difference(puzzleStartTime!).inSeconds;
    if (timeTaken < 300) {
      score += 300; // Bonus for under 5 minutes
    } else if (timeTaken < 600) {
      score += 150; // Bonus for under 10 minutes
    }
    
    return score.clamp(0, 1500);
  }

  // Save score to leaderboard
  Future<void> _saveScoreToLeaderboard(int score, int timeTaken) async {
    print('');
    print('═══════════════════════════════════════');
    print('💾 SAVING CROSSWORD SCORE TO LEADERBOARD');
    print('═══════════════════════════════════════');
    
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        print('❌ ERROR: No user logged in!');
        return;
      }
      
      print('✅ User logged in: ${user.id}');
      print('   Email: ${user.email}');
      print('📊 Calculated Stats:');
      print('   Score: $score');
      print('   Completion Time: $timeTaken seconds');
      print('   Hints Used: $hintsUsed');
      
      // Check if user already has a score for crossword
      print('🔍 Checking for existing crossword score...');
      final existingScore = await supabase
          .from('leaderboard')
          .select('score')
          .eq('user_id', user.id)
          .eq('game_name', 'Google Meet Crossword')
          .maybeSingle();
      
      if (existingScore != null) {
        print('   Found existing score: ${existingScore['score']}');
        print('   New score: $score');
        print('   Is new score higher? ${score > (existingScore['score'] ?? 0)}');
      } else {
        print('   No existing score found - this will be first entry');
      }
      
      // Only update if new score is higher
      if (existingScore == null || score > (existingScore['score'] ?? 0)) {
        print('💾 Attempting to save to database...');
        
        final dataToSave = {
          'user_id': user.id,
          'game_name': 'Google Meet Crossword',
          'score': score,
          'completion_time': timeTaken,
          'hints_used': hintsUsed,
          'updated_at': DateTime.now().toIso8601String(),
        };
        
        print('   Data to upsert: $dataToSave');
        
        await supabase.from('leaderboard').upsert(dataToSave);
        
        print('✅ SUCCESS! Crossword score saved to database');
        print('═══════════════════════════════════════');
        print('');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.emoji_events, color: Colors.amber),
                  SizedBox(width: 8),
                  Text(_t('new_high_score').replaceAll('{score}', score.toString())),
                ],
              ),
              backgroundColor: Colors.green.shade700,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        print('ℹ️ Score ($score) not higher than existing (${existingScore['score']})');
        print('   Not saving to database');
        print('═══════════════════════════════════════');
        print('');
      }
      
    } catch (e) {
      print('❌ ERROR saving crossword score!');
      print('   Error: $e');
      print('   Error type: ${e.runtimeType}');
      print('═══════════════════════════════════════');
      print('');
    }
  }

  void _resetPuzzle() {
    setState(() {
      puzzleStartTime = DateTime.now();
      hintsUsed = 0;
      puzzleCompleted = false;
      selectedRow = null;
      selectedCol = null;
      _initializeGrid();
    });
  }

  void _clearAll() {
    setState(() {
      _initializeGrid();
      selectedRow = null;
      selectedCol = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SidebarLayoutWrapper(
      currentPage: '/crossword',
      pageTitle: _t('puzzle_title'),
      child: RawKeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKey: (RawKeyEvent event) {
          if (event is RawKeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.backspace) {
              _handleKeyPress('Backspace');
            } else if (event.character != null) {
              _handleKeyPress(event.character!);
            }
          }
        },
        child: GestureDetector(
          onTap: () {
            _focusNode.requestFocus();
          },
          child: _buildContent(context),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth < 1024;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade600, Colors.purple.shade400],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withOpacity(0.3),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.grid_on, color: Colors.white, size: isMobile ? 24 : 32),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _t('puzzle_title'),
                        style: TextStyle(
                          fontSize: isMobile ? 18 : 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  _t('instructions'),
                  style: TextStyle(
                    fontSize: isMobile ? 12 : 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: isMobile ? 16 : 24),

          // Crossword Grid
          _buildCrosswordGrid(isMobile, isTablet),

          SizedBox(height: isMobile ? 16 : 24),

          // Direction indicator
          if (selectedRow != null && selectedCol != null)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${selectedDirection == 'across' ? _t('across') : _t('down')} • ${_t('switch_direction')}',
                style: TextStyle(
                  fontSize: isMobile ? 12 : 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900,
                ),
              ),
            ),

          SizedBox(height: isMobile ? 16 : 24),

          // Clues
          _buildClues(isMobile),

          SizedBox(height: isMobile ? 16 : 24),

          // Action Buttons
          _buildActionButtons(isMobile),
          
          SizedBox(height: 80), // Extra padding for bottom
        ],
      ),
    );
  }

  Widget _buildCrosswordGrid(bool isMobile, bool isTablet) {
    // Responsive cell size based on screen
    double cellSize;
    if (isMobile) {
      cellSize = 45.0;
    } else if (isTablet) {
      cellSize = 55.0;
    } else {
      cellSize = 60.0;
    }

    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.all(isMobile ? 4 : 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(gridRows, (row) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(gridCols, (col) {
                  final isBlack = grid[row][col] == '#';
                  final isSelected = selectedRow == row && selectedCol == col;
                  final cellNumber = _getCellNumber(row, col);

                  return GestureDetector(
                    onTap: () => _selectCell(row, col),
                    child: Container(
                      width: cellSize,
                      height: cellSize,
                      margin: EdgeInsets.all(0.5),
                      decoration: BoxDecoration(
                        color: isBlack
                            ? Colors.black
                            : isSelected
                                ? Colors.blue.shade200
                                : Colors.white,
                        border: Border.all(
                          color: isBlack ? Colors.black : Colors.grey.shade400,
                          width: 1.5,
                        ),
                      ),
                      child: Stack(
                        children: [
                          if (cellNumber != null && !isBlack)
                            Positioned(
                              top: 2,
                              left: 3,
                              child: Text(
                                '$cellNumber',
                                style: TextStyle(
                                  fontSize: isMobile ? 8 : 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          if (!isBlack)
                            Center(
                              child: Text(
                                grid[row][col],
                                style: TextStyle(
                                  fontSize: isMobile ? 20 : 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            }),
          ),
        ),
      ),
    );
  }

  int? _getCellNumber(int row, int col) {
    for (var entry in words.entries) {
      final word = entry.value;
      if (word.row == row && word.col == col) {
        return word.number;
      }
    }
    return null;
  }

  Widget _buildClues(bool isMobile) {
    final acrossWords =
        words.entries.where((e) => e.value.direction == 'across').toList();
    final downWords =
        words.entries.where((e) => e.value.direction == 'down').toList();

    if (isMobile) {
      // Stack clues vertically on mobile
      return Column(
        children: [
          _buildClueSection(_t('across'), acrossWords, isMobile),
          SizedBox(height: 16),
          _buildClueSection(_t('down'), downWords, isMobile),
        ],
      );
    } else {
      // Side by side on larger screens
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _buildClueSection(_t('across'), acrossWords, isMobile),
          ),
          SizedBox(width: 16),
          Expanded(
            child: _buildClueSection(_t('down'), downWords, isMobile),
          ),
        ],
      );
    }
  }

  Widget _buildClueSection(
    String title,
    List<MapEntry<String, CrosswordWord>> wordsList,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isMobile ? 16 : 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF27445D),
            ),
          ),
          SizedBox(height: isMobile ? 8 : 12),
          ...wordsList.map((entry) {
            final word = entry.value;
            final clue = _currentLanguage == 'English'
                ? word.clue
                : word.clueTagalog;
            
            return GestureDetector(
              onLongPress: () => _speakText(clue),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: isMobile ? 6 : 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: isMobile ? 20 : 24,
                      height: isMobile ? 20 : 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${word.number}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: isMobile ? 10 : 12,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        clue,
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 16,
                          height: 1.3,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.lightbulb_outline, size: isMobile ? 16 : 20),
                      color: Colors.orange.shade600,
                      onPressed: () => _showHint(entry.key),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(
                        minWidth: isMobile ? 32 : 40,
                        minHeight: isMobile ? 32 : 40,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isMobile) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: _checkAnswers,
          icon: Icon(Icons.check_circle, size: isMobile ? 18 : 20),
          label: Text(
            _t('check'),
            style: TextStyle(fontSize: isMobile ? 14 : 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade600,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 24,
              vertical: isMobile ? 12 : 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: _clearAll,
          icon: Icon(Icons.clear_all, size: isMobile ? 18 : 20),
          label: Text(
            _t('clear'),
            style: TextStyle(fontSize: isMobile ? 14 : 16),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red.shade600,
            side: BorderSide(color: Colors.red.shade600, width: 2),
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 24,
              vertical: isMobile ? 12 : 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}

class CrosswordWord {
  final int number;
  final String word;
  final int row;
  final int col;
  final String direction;
  final String clue;
  final String clueTagalog;

  CrosswordWord({
    required this.number,
    required this.word,
    required this.row,
    required this.col,
    required this.direction,
    required this.clue,
    required this.clueTagalog,
  });
}