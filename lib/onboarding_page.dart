//File: onboarding_page.dart - Enhanced comprehensive onboarding for seniors
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'providers/font_size_provider.dart';
import 'services/tts_service.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({Key? key}) : super(key: key);

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int currentPage = 0;
  bool _isTtsEnabled = false;
  bool _isLoading = false;

  final List<OnboardingStep> onboardingSteps = [
    OnboardingStep(
      title: "Welcome to Senior Surfers! 🌊",
      description: "Your friendly guide to technology",
      content:
          "We're here to help you navigate the digital world with confidence. This app is designed just for you - with large text, simple navigation, and helpful audio. Let's take a tour together. Don't worry, you can't break anything!",
      icon: Icons.waving_hand,
      color: Colors.blue.shade600,
    ),
    OnboardingStep(
      title: "Adjusting Text Size 🔍",
      description: "Make text comfortable to read",
      content:
          "Look for the 'Aa' icon in the top corner of most screens. Tap it to make text bigger or smaller. Choose what feels comfortable for your eyes. You can change this anytime!",
      icon: Icons.text_fields,
      color: Colors.indigo.shade600,
    ),
    OnboardingStep(
      title: "Choosing Your Language 🌐",
      description: "English or Tagalog - it's your choice",
      content:
          "You can switch between English and Tagalog anytime. Look for the language selector in your settings. Everything in the app - buttons, tutorials, and voice - will change to your chosen language.",
      icon: Icons.language,
      color: Colors.teal.shade600,
    ),
    OnboardingStep(
      title: "Audio Help 🔊",
      description: "Hear text read aloud to you",
      content:
          "Long press (press and hold) on any text to hear it read aloud. This works throughout the app! You can also enable text-to-speech in settings to have content automatically read to you. Perfect for when your eyes are tired!",
      icon: Icons.volume_up,
      color: Colors.purple.shade600,
    ),
    OnboardingStep(
      title: "Your Homepage 🏠",
      description: "Everything you need in one place",
      content:
          "Your homepage shows: Tutorials to learn new skills, Practice Modes to try apps safely, Games to make learning fun, Community to connect with others, and Glossary for tech terms. Each section has its own icon - we'll show you where everything is!",
      icon: Icons.home,
      color: Colors.blue.shade600,
    ),
    OnboardingStep(
      title: "Learning Tutorials 📚",
      description: "Step-by-step guides made simple",
      content:
          "Our tutorials break everything into small, easy steps. Learn Google Meet, WhatsApp, online banking, and more. Each tutorial has pictures, clear instructions, and you can repeat any step as many times as you need. There's no rush!",
      icon: Icons.school,
      color: Colors.green.shade600,
    ),
    OnboardingStep(
      title: "Practice Modes 🛡️",
      description: "Try without worry - it's all practice!",
      content:
          "Practice modes let you try apps in a safe space. Nothing you do here is real - you can't send messages or make actual calls. It's just for learning! Make mistakes, explore, and build confidence before using the real apps.",
      icon: Icons.security,
      color: Colors.orange.shade600,
    ),
    OnboardingStep(
      title: "Learning Games 🎮",
      description: "Make learning fun and engaging",
      content:
          "Play games that teach you tech skills! Match terms with meanings, complete challenges, and earn rewards. Games help you remember what you've learned. Don't worry about scores - it's all about having fun while learning!",
      icon: Icons.games,
      color: Colors.pink.shade600,
    ),
    OnboardingStep(
      title: "Getting Help 🤝",
      description: "You're never alone",
      content:
          "Stuck? Tap the question mark icon (?) to get help. Access the community forum to ask questions and share experiences. Check the glossary to understand tech terms. Everything is explained in simple language - no confusing jargon!",
      icon: Icons.help_center,
      color: Colors.purple.shade600,
    ),
    OnboardingStep(
      title: "Community Support 👥",
      description: "Connect with other learners",
      content:
          "Join our community of seniors learning together! Share your experiences, ask questions, and help others. Everyone here started where you are now. Remember: there are no silly questions - we're all learning together!",
      icon: Icons.people,
      color: Colors.cyan.shade600,
    ),
    OnboardingStep(
      title: "Tech Glossary 📖",
      description: "Understand technology words",
      content:
          "Confused by tech terms like 'Wi-Fi', 'App', or 'Notification'? Our glossary explains everything in simple English. Look up any word you don't understand. We'll explain it clearly, without complicated language.",
      icon: Icons.book,
      color: Colors.amber.shade700,
    ),
    OnboardingStep(
      title: "Navigation Tips 🧭",
      description: "Finding your way around",
      content:
          "Look for the menu at the bottom or side of the screen - it shows icons for Home, Tutorials, Practice, Games, and More. Tap any icon to go there. Stuck? The Home icon always brings you back to the start. You can't get lost!",
      icon: Icons.explore,
      color: Colors.brown.shade600,
    ),
    OnboardingStep(
      title: "Important Reminder! 💡",
      description: "You can't break anything",
      content:
          "Don't be afraid to tap and explore! You can't break the app or your phone by tapping buttons. If something unexpected happens, just press the back arrow or Home button. Making mistakes is how we learn - so experiment freely!",
      icon: Icons.lightbulb,
      color: Colors.yellow.shade700,
    ),
    OnboardingStep(
      title: "Take Your Time ⏰",
      description: "There's no rush to finish",
      content:
          "Go at your own speed. Repeat tutorials as many times as you need. Take breaks when you're tired. The app saves your progress automatically. Come back anytime - everything will be right where you left it!",
      icon: Icons.schedule,
      color: Colors.deepPurple.shade600,
    ),
    OnboardingStep(
      title: "Ready to Begin! 🚀",
      description: "Your learning adventure starts now",
      content:
          "You're all set! Remember: Start with tutorials that interest you, use practice modes to build confidence, ask for help anytime, and most importantly - have fun learning! Tap 'Get Started' below to go to your homepage.",
      icon: Icons.rocket_launch,
      color: Colors.teal.shade600,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadTtsPreference();
  }

  Future<void> _loadTtsPreference() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final response = await Supabase.instance.client
            .from('users')
            .select('tts_enabled')
            .eq('id', user.id)
            .single();
        if (mounted) {
          setState(() {
            _isTtsEnabled = response['tts_enabled'] ?? false;
          });
        }
      }
    } catch (e) {
      print('Error loading TTS preference: $e');
    }
  }

  Future<void> _speakText(String text) async {
    if (_isTtsEnabled && text.isNotEmpty) {
      try {
        await TTSService().speak(text);
      } catch (e) {
        print('TTS Error: $e');
      }
    }
  }

  Future<void> _markOnboardingComplete() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        await Supabase.instance.client
            .from('users')
            .update({'onboarding_completed': true}).eq('id', user.id);

        print('✅ Onboarding marked as complete');
      }
    } catch (e) {
      print('Error marking onboarding complete: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _nextPage() {
    if (currentPage < onboardingSteps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    if (currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeOnboarding() async {
    await _markOnboardingComplete();
    if (mounted) {
      context.go('/home1');
    }
  }

  void _skipOnboarding() async {
    await _markOnboardingComplete();
    if (mounted) {
      context.go('/home1');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FontSizeProvider>(
      builder: (context, fontProvider, child) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isMobile = screenWidth < 600;
        final fontSize = fontProvider.fontSize;

        return Scaffold(
          backgroundColor: Colors.grey.shade50,
          body: SafeArea(
            child: Column(
              children: [
                // Header with skip button and progress info
                Container(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Senior Surfers',
                            style: TextStyle(
                              fontSize: fontSize * 1.2,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF27445D),
                            ),
                          ),
                          Text(
                            'Step ${currentPage + 1} of ${onboardingSteps.length}',
                            style: TextStyle(
                              fontSize: fontSize * 0.8,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: _isLoading ? null : _skipOnboarding,
                        child: Text(
                          'Skip Tour',
                          style: TextStyle(
                            fontSize: fontSize * 0.9,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Progress indicator with better visibility
                Container(
                  margin: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: (currentPage + 1) / onboardingSteps.length,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          onboardingSteps[currentPage].color,
                        ),
                        minHeight: 6,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${((currentPage + 1) / onboardingSteps.length * 100).round()}% Complete',
                        style: TextStyle(
                          fontSize: fontSize * 0.75,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                // Main content
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      if (mounted) {
                        setState(() {
                          currentPage = index;
                        });

                        // Auto-speak if TTS is enabled
                        if (_isTtsEnabled) {
                          final step = onboardingSteps[index];
                          _speakText(
                            '${step.title}. ${step.description}. ${step.content}',
                          );
                        }
                      }
                    },
                    itemCount: onboardingSteps.length,
                    itemBuilder: (context, index) => _buildOnboardingPage(
                      onboardingSteps[index],
                      isMobile,
                      fontSize,
                    ),
                  ),
                ),

                // Navigation buttons
                Container(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  child: Column(
                    children: [
                      // Page indicators - centered independently
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          onboardingSteps.length,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: currentPage == index ? 12 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: currentPage == index
                                  ? onboardingSteps[currentPage].color
                                  : Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Navigation buttons - properly balanced
                      Row(
                        children: [
                          // Previous button or spacer
                          Expanded(
                            flex: 1,
                            child: currentPage > 0
                                ? Align(
                                    alignment: Alignment.centerLeft,
                                    child: SizedBox(
                                      width: isMobile ? 100 : 120,
                                      height: 56,
                                      child: ElevatedButton.icon(
                                        onPressed:
                                            _isLoading ? null : _previousPage,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.grey.shade600,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        icon: const Icon(Icons.arrow_back),
                                        label: Text(
                                          'Back',
                                          style: TextStyle(
                                            fontSize: fontSize * 0.9,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),

                          // Center space
                          const Expanded(flex: 1, child: SizedBox()),

                          // Next/Complete button
                          Expanded(
                            flex: 1,
                            child: Align(
                              alignment:
                                  currentPage == onboardingSteps.length - 1
                                      ? Alignment.center
                                      : Alignment.centerRight,
                              child: SizedBox(
                                width: currentPage == onboardingSteps.length - 1
                                    ? (isMobile ? 160 : 180)
                                    : (isMobile ? 100 : 120),
                                height: 56,
                                child: ElevatedButton.icon(
                                  onPressed: _isLoading ? null : _nextPage,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        onboardingSteps[currentPage].color,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 2,
                                  ),
                                  icon: _isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                          ),
                                        )
                                      : Icon(
                                          currentPage ==
                                                  onboardingSteps.length - 1
                                              ? Icons.check_circle
                                              : Icons.arrow_forward,
                                        ),
                                  label: Text(
                                    currentPage == onboardingSteps.length - 1
                                        ? 'Get Started'
                                        : 'Next',
                                    style: TextStyle(
                                      fontSize: fontSize * 0.95,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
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
      },
    );
  }

  Widget _buildOnboardingPage(
    OnboardingStep step,
    bool isMobile,
    double fontSize,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 20 : 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),

          // Icon with enhanced visual appeal
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: step.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: step.color.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Icon(
              step.icon,
              size: isMobile ? 72 : 96,
              color: step.color,
            ),
          ),

          const SizedBox(height: 32),

          // Title
          GestureDetector(
            onLongPress: () => _speakText(step.title),
            child: Text(
              step.title,
              style: TextStyle(
                fontSize: fontSize * 1.8,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF27445D),
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 16),

          // Description
          GestureDetector(
            onLongPress: () => _speakText(step.description),
            child: Text(
              step.description,
              style: TextStyle(
                fontSize: fontSize * 1.15,
                fontWeight: FontWeight.w600,
                color: step.color,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 24),

          // Content with better readability
          GestureDetector(
            onLongPress: () => _speakText(step.content),
            child: Container(
              padding: EdgeInsets.all(isMobile ? 24 : 28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: step.color.withOpacity(0.2), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: step.color.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                step.content,
                style: TextStyle(
                  fontSize: fontSize * 1.05,
                  height: 1.7,
                  color: Colors.black87,
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // TTS indicator and helpful tip
          Column(
            children: [
              if (_isTtsEnabled)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: step.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: step.color.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.volume_up, size: 20, color: step.color),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Long press any text to hear it read aloud',
                          style: TextStyle(
                            color: step.color,
                            fontSize: fontSize * 0.85,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),

              // Helpful reminder
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: Colors.blue.shade700,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Take your time - you can always come back',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontSize: fontSize * 0.8,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Data model
class OnboardingStep {
  final String title;
  final String description;
  final String content;
  final IconData icon;
  final Color color;

  OnboardingStep({
    required this.title,
    required this.description,
    required this.content,
    required this.icon,
    required this.color,
  });
}
