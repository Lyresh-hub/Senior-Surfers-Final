//File: onboarding_page_interactive.dart - Visual UI-based onboarding
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'providers/font_size_provider.dart';
import 'providers/language_provider.dart';
import 'services/tts_service.dart';

class OnboardingPageInteractive extends StatefulWidget {
  const OnboardingPageInteractive({Key? key}) : super(key: key);

  @override
  State<OnboardingPageInteractive> createState() =>
      _OnboardingPageInteractiveState();
}

class _OnboardingPageInteractiveState extends State<OnboardingPageInteractive> {
  final PageController _pageController = PageController();
  int currentPage = 0;
  bool _isTtsEnabled = false;
  bool _isLoading = false;
  bool _showLanguageSelection = true; // Start with language selection
  String _selectedLanguage = 'English'; // Default language

  @override
  void initState() {
    super.initState();
    _initializeTts();
    _loadTtsPreference();
  }

  Future<void> _initializeTts() async {
    try {
      // Initialize TTS service
      await TTSService().initialize();

      // Set default language (will be updated when user selects language)
      await TTSService().setLanguage(_selectedLanguage);
    } catch (e) {
      print('Error initializing TTS: $e');
    }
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

  Future<void> _stopTts() async {
    try {
      await TTSService().stop();
    } catch (e) {
      print('TTS Stop Error: $e');
    }
  }

  // Translation helper
  String t(String key) {
    final translations = {
      'App Tour': {
        'English': 'App Tour',
        'Tagalog': 'Lakbay sa App',
      },
      'Step': {
        'English': 'Step',
        'Tagalog': 'Hakbang',
      },
      'of': {
        'English': 'of',
        'Tagalog': 'ng',
      },
      'Skip Tour': {
        'English': 'Skip Tour',
        'Tagalog': 'Laktawan',
      },
      'Back': {
        'English': 'Back',
        'Tagalog': 'Bumalik',
      },
      'Next': {
        'English': 'Next',
        'Tagalog': 'Susunod',
      },
      'Get Started': {
        'English': 'Get Started',
        'Tagalog': 'Magsimula',
      },
      'Long-press any text to hear it read aloud': {
        'English': 'Long-press any text to hear it read aloud',
        'Tagalog': 'Mahabang-pindutin ang teksto para marinig',
      },
      'Long press text to hear it': {
        'English': 'Long press text to hear it',
        'Tagalog': 'Pindutin nang matagal para marinig',
      },
      'Long press text': {
        'English': 'Long press text',
        'Tagalog': 'Pindutin nang matagal',
      },
    };

    return translations[key]?[_selectedLanguage] ?? key;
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
    // Stop any playing TTS audio
    _stopTts();

    if (currentPage < _getOnboardingSteps().length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    // Stop any playing TTS audio
    _stopTts();

    if (currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeOnboarding() async {
    // Stop any playing TTS audio
    await _stopTts();

    await _markOnboardingComplete();
    if (mounted) {
      context.go('/home1');
    }
  }

  void _skipOnboarding() async {
    // Stop any playing TTS audio
    await _stopTts();

    await _markOnboardingComplete();
    if (mounted) {
      context.go('/home1');
    }
  }

  @override
  void dispose() {
    // Stop any playing TTS audio when leaving the page
    _stopTts();
    _pageController.dispose();
    super.dispose();
  }

  // Comprehensive translation helper for onboarding content
  String tContent(String key) {
    final translations = {
      // Welcome Step
      'welcome_title': {
        'English': 'Welcome to Senior Surfers! 🌊',
        'Tagalog': 'Maligayang pagdating sa Senior Surfers! 🌊',
      },
      'welcome_description': {
        'English': "Let's take a quick tour of your new app",
        'Tagalog': 'Magsimula tayo ng maikling tour ng iyong bagong app',
      },
      'welcome_explanation': {
        'English':
            "We'll show you exactly where everything is and how to use it. This will only take a few minutes!",
        'Tagalog':
            'Ipapakita namin kung nasaan ang lahat at paano ito gamitin. Ilang minuto lang ito!',
      },

      // App Layout - Desktop
      'desktop_layout_title': {
        'English': 'Your App Layout',
        'Tagalog': 'Ang Itsura ng App',
      },
      'desktop_layout_description': {
        'English': "Here's what you'll see when you open the app",
        'Tagalog': 'Ito ang makikita mo kapag binuksan ang app',
      },
      'desktop_layout_explanation': {
        'English':
            'On the left is your navigation sidebar with all the main sections. The large area on the right is where you\'ll see the content.',
        'Tagalog':
            'Sa kaliwa ay ang navigation sidebar na may lahat ng pangunahing seksyon. Ang malaking lugar sa kanan ay kung saan mo makikita ang content.',
      },

      // App Layout - Mobile
      'mobile_layout_title': {
        'English': 'Your App Layout',
        'Tagalog': 'Ang Itsura ng App',
      },
      'mobile_layout_description': {
        'English': "Here's what you'll see on your phone",
        'Tagalog': 'Ito ang makikita mo sa iyong telepono',
      },
      'mobile_layout_explanation': {
        'English':
            'At the top is your header, at the bottom is your navigation menu with the most important buttons.',
        'Tagalog':
            'Sa itaas ay ang header, sa ibaba ay ang navigation menu na may pinakamahalagang mga button.',
      },

      // Navigation Sidebar - Desktop
      'sidebar_title': {
        'English': 'Navigation Sidebar 🧭',
        'Tagalog': 'Sidebar para sa Nabigasyon 🧭',
      },
      'sidebar_description': {
        'English': 'Your main menu on the left',
        'Tagalog': 'Ang iyong pangunahing menu sa kaliwa',
      },
      'sidebar_explanation': {
        'English':
            'Tap any item here to go to that section. The sidebar shows: Settings, Achievements, Home, Tutorials, Games, News, Community, and Tech Glossary.',
        'Tagalog':
            'Pindutin ang kahit anong item dito para pumunta sa seksyon na iyon. Ang sidebar ay nagpapakita ng: Settings, Achievements, Home, Tutorials, Games, News, Community, at Tech Glossary.',
      },

      // Bottom Navigation - Mobile
      'bottom_nav_title': {
        'English': 'Bottom Navigation Menu 🧭',
        'Tagalog': 'Bottom Navigation Menu 🧭',
      },
      'bottom_nav_description': {
        'English': 'Your main menu at the bottom',
        'Tagalog': 'Ang iyong pangunahing menu sa ibaba',
      },
      'bottom_nav_explanation': {
        'English':
            'Tap any icon at the bottom to switch between: Home, Tutorials, Games, News, and Community. The selected page is highlighted.',
        'Tagalog':
            'Pindutin ang kahit anong icon sa ibaba para lumipat sa: Home, Tutorials, Games, News, at Community. Ang napiling page ay naka-highlight.',
      },

      // Home Button
      'home_title': {
        'English': 'Home Button 🏠',
        'Tagalog': 'Home Button 🏠',
      },
      'home_description': {
        'English': 'Your starting point',
        'Tagalog': 'Ang iyong simula',
      },
      'home_explanation': {
        'English':
            'The Home button takes you to your main page where you can see everything available. If you ever feel lost, just tap Home!',
        'Tagalog':
            'Ang Home button ay magdadala sa iyo sa iyong main page kung saan makikita mo ang lahat. Kung naligaw ka, pindutin lang ang Home!',
      },

      // Tutorials Button
      'tutorials_title': {
        'English': 'Tutorials Section 📚',
        'Tagalog': 'Seksyon ng Tutorials 📚',
      },
      'tutorials_description': {
        'English': 'Learn new technology skills',
        'Tagalog': 'Matuto ng mga bagong tech skills',
      },
      'tutorials_explanation': {
        'English':
            "Tap 'Tutorials' to access step-by-step guides for apps like Google Meet, WhatsApp, email, and more. Each tutorial is broken into small, easy steps.",
        'Tagalog':
            "Pindutin ang 'Tutorials' para makita ang step-by-step na gabay para sa apps tulad ng Google Meet, WhatsApp, email, at iba pa. Bawat tutorial ay nahahati sa maliliit at madaling hakbang.",
      },

      // Games Button
      'games_title': {
        'English': 'Games Section 🎮',
        'Tagalog': 'Seksyon ng Games 🎮',
      },
      'games_description': {
        'English': 'Make learning fun',
        'Tagalog': 'Gawing masaya ang pag-aaral',
      },
      'games_explanation': {
        'English':
            "Tap 'Games' to play educational games that teach you tech skills. Match terms, complete challenges, and learn while having fun!",
        'Tagalog':
            "Pindutin ang 'Games' para maglaro ng educational games na nagtuturo ng tech skills. Itugma ang mga salita, kumpletuhin ang mga hamon, at matuto habang nagsasaya!",
      },

      // News Button
      'news_title': {
        'English': 'News Section 📰',
        'Tagalog': 'Seksyon ng Balita 📰',
      },
      'news_description': {
        'English': 'Stay updated with tech news',
        'Tagalog': 'Manatiling updated sa tech news',
      },
      'news_explanation': {
        'English':
            'Tap \'News\' to see the latest technology news articles from the Philippines. Stay informed about tech updates, events, and helpful information!',
        'Tagalog':
            'Pindutin ang \'Balita\' para makita ang pinakabagong technology news articles mula sa Pilipinas. Manatiling informed tungkol sa tech updates, events, at kapaki-pakinabang na impormasyon!',
      },

      // Community Button
      'community_title': {
        'English': 'Community Section 👥',
        'Tagalog': 'Seksyon ng Komunidad 👥',
      },
      'community_description': {
        'English': 'Connect with other learners',
        'Tagalog': 'Makipag-ugnayan sa ibang nag-aaral',
      },
      'community_explanation': {
        'English':
            "Tap 'Community' to join forums where you can ask questions, share experiences, and help others. Everyone here is learning together!",
        'Tagalog':
            "Pindutin ang 'Community' para sumali sa mga forum kung saan maaari kang magtanong, magbahagi ng karanasan, at tumulong sa iba. Lahat dito ay nag-aaral nang magkasama!",
      },

      // Tech Glossary
      'glossary_title': {
        'English': 'Tech Glossary 📖',
        'Tagalog': 'Talasalitaan ng Teknolohiya 📖',
      },
      'glossary_description': {
        'English': 'Understand technology words',
        'Tagalog': 'Maintindihan ang mga salitang teknolohiya',
      },
      'glossary_explanation_mobile': {
        'English':
            "Find 'Tech Glossary' in the Settings menu. It explains tech terms in simple language - like a dictionary for technology!",
        'Tagalog':
            "Hanapin ang 'Tech Glossary' sa Settings menu. Ipinapaliwanag nito ang mga tech terms sa simpleng wika - parang diksyunaryo para sa teknolohiya!",
      },
      'glossary_explanation_desktop': {
        'English':
            "Tap 'Tech Glossary' at the bottom of the sidebar. It explains tech terms in simple language - like a dictionary for technology!",
        'Tagalog':
            "Pindutin ang 'Tech Glossary' sa ibaba ng sidebar. Ipinapaliwanag nito ang mga tech terms sa simpleng wika - parang diksyunaryo para sa teknolohiya!",
      },

      // Settings
      'settings_title': {
        'English': 'Settings ⚙️',
        'Tagalog': 'Mga Setting ⚙️',
      },
      'settings_description': {
        'English': 'Customize your experience',
        'Tagalog': 'I-customize ang iyong karanasan',
      },
      'settings_explanation_mobile': {
        'English':
            'Tap the gear icon (⚙️) at the top right to open Settings. Here you can change text size, language (English/Tagalog), enable audio help, and more.',
        'Tagalog':
            'Pindutin ang gear icon (⚙️) sa itaas na kanan para buksan ang Settings. Dito ay maaari mong baguhin ang laki ng text, wika (English/Tagalog), i-enable ang audio help, at iba pa.',
      },
      'settings_explanation_desktop': {
        'English':
            "Tap 'Settings' at the top of the sidebar to customize your experience. Change text size, language, enable audio help, and more.",
        'Tagalog':
            "Pindutin ang 'Settings' sa itaas ng sidebar para i-customize ang iyong karanasan. Baguhin ang laki ng text, wika, i-enable ang audio help, at iba pa.",
      },

      // Text Size
      'text_size_title': {
        'English': 'Adjust Text Size 🔍',
        'Tagalog': 'Ayusin ang Laki ng Text 🔍',
      },
      'text_size_description': {
        'English': 'Make text comfortable to read',
        'Tagalog': 'Gawing komportable ang pagbasa ng text',
      },
      'text_size_explanation': {
        'English':
            "Look for the 'Aa' icon in Settings or on many pages. Tap it to make text bigger or smaller. Choose what's comfortable for your eyes!",
        'Tagalog':
            "Hanapin ang 'Aa' icon sa Settings o sa maraming pages. Pindutin ito para gawing mas malaki o mas maliit ang text. Pumili ng komportable para sa iyong mga mata!",
      },

      // Language
      'language_title': {
        'English': 'Switch Language 🌐',
        'Tagalog': 'Magpalit ng Wika 🌐',
      },
      'language_description': {
        'English': 'English or Tagalog',
        'Tagalog': 'English o Tagalog',
      },
      'language_explanation': {
        'English':
            'In Settings, you can switch between English and Tagalog. Everything in the app - all text, buttons, and even the voice - will change to your chosen language!',
        'Tagalog':
            'Sa Settings, maaari kang magpalit ng English at Tagalog. Lahat sa app - lahat ng text, buttons, at kahit ang boses - ay magbabago sa iyong napiling wika!',
      },

      // Audio
      'audio_title': {
        'English': 'Audio Help 🔊',
        'Tagalog': 'Tulong sa Audio 🔊',
      },
      'audio_description': {
        'English': 'Hear text read aloud',
        'Tagalog': 'Marinig ang text na binabasa nang malakas',
      },
      'audio_explanation': {
        'English':
            'Long press (press and hold) any text to hear it read aloud. You can also enable automatic text-to-speech in Settings. Perfect when your eyes are tired!',
        'Tagalog':
            'Pindutin nang matagal (pindutin at hawakan) ang kahit anong text para marinig itong binabasa. Maaari mo ring i-enable ang automatic text-to-speech sa Settings. Perpekto kapag pagod ang iyong mga mata!',
      },

      // Reminder
      'reminder_title': {
        'English': 'Important Reminder! 💡',
        'Tagalog': 'Mahalagang Paalala! 💡',
      },
      'reminder_description': {
        'English': "You can't break anything",
        'Tagalog': 'Hindi mo masisira ang kahit ano',
      },
      'reminder_explanation': {
        'English':
            "Don't be afraid to tap buttons and explore! You can't break the app. If something unexpected happens, just tap the Home button or back arrow (←) to return.",
        'Tagalog':
            'Huwag matakot na pindutin ang mga button at mag-explore! Hindi mo masisira ang app. Kung may hindi inaasahang nangyari, pindutin lang ang Home button o back arrow (←) para bumalik.',
      },

      // Complete
      'complete_title': {
        'English': "You're Ready to Start! 🚀",
        'Tagalog': 'Handa ka nang Magsimula! 🚀',
      },
      'complete_description': {
        'English': 'Time to explore',
        'Tagalog': 'Oras na para mag-explore',
      },
      'complete_explanation': {
        'English':
            "That's it! You now know where everything is. Remember: tap Home if you get lost, check Settings to customize, and don't be afraid to explore. Let's begin!",
        'Tagalog':
            'Yan na! Alam mo na kung nasaan ang lahat. Tandaan: pindutin ang Home kung naligaw ka, tingnan ang Settings para mag-customize, at huwag matakot na mag-explore. Magsimula tayo!',
      },

      // Highlights
      'Navigation Menu': {
        'English': 'Navigation Menu',
        'Tagalog': 'Menu para sa Nabigasyon',
      },
      'All your main sections are here': {
        'English': 'All your main sections are here',
        'Tagalog': 'Nandito ang lahat ng iyong pangunahing seksyon',
      },
      'Main Content Area': {
        'English': 'Main Content Area',
        'Tagalog': 'Pangunahing Content Area',
      },
      'This is where everything appears': {
        'English': 'This is where everything appears',
        'Tagalog': 'Dito lumilitaw ang lahat',
      },
      'Top Bar': {
        'English': 'Top Bar',
        'Tagalog': 'Itaas na Bar',
      },
      'App name and settings': {
        'English': 'App name and settings',
        'Tagalog': 'Pangalan ng app at settings',
      },
      'Bottom Menu': {
        'English': 'Bottom Menu',
        'Tagalog': 'Ibabang Menu',
      },
      'Quick access to main sections': {
        'English': 'Quick access to main sections',
        'Tagalog': 'Mabilis na access sa pangunahing seksyon',
      },
      'Menu Button': {
        'English': 'Menu Button',
        'Tagalog': 'Menu Button',
      },
      'Tap to collapse/expand the sidebar': {
        'English': 'Tap to collapse/expand the sidebar',
        'Tagalog': 'Pindutin para tiklupin/palawakin ang sidebar',
      },
      'Navigation Items': {
        'English': 'Navigation Items',
        'Tagalog': 'Mga Item sa Nabigasyon',
      },
      'Tap any item to go there': {
        'English': 'Tap any item to go there',
        'Tagalog': 'Pindutin ang kahit anong item para pumunta doon',
      },
      'Navigation Icons': {
        'English': 'Navigation Icons',
        'Tagalog': 'Mga Icon sa Nabigasyon',
      },
      'Tap to switch between sections': {
        'English': 'Tap to switch between sections',
        'Tagalog': 'Pindutin para lumipat sa mga seksyon',
      },
      'Home': {
        'English': 'Home',
        'Tagalog': 'Home',
      },
      'Tap here anytime to go back to the start': {
        'English': 'Tap here anytime to go back to the start',
        'Tagalog': 'Pindutin ito anumang oras para bumalik sa simula',
      },
      'Tutorials': {
        'English': 'Tutorials',
        'Tagalog': 'Mga Tutorial',
      },
      'Learn how to use different apps': {
        'English': 'Learn how to use different apps',
        'Tagalog': 'Matuto kung paano gumamit ng iba\'t ibang apps',
      },
      'Games': {
        'English': 'Games',
        'Tagalog': 'Mga Laro',
      },
      'Fun learning activities': {
        'English': 'Fun learning activities',
        'Tagalog': 'Masayang pag-aaral na gawain',
      },
      'News': {
        'English': 'News',
        'Tagalog': 'Balita',
      },
      'Read latest tech news and updates': {
        'English': 'Read latest tech news and updates',
        'Tagalog': 'Basahin ang pinakabagong tech news at updates',
      },
      'Community': {
        'English': 'Community',
        'Tagalog': 'Komunidad',
      },
      'Ask questions and share experiences': {
        'English': 'Ask questions and share experiences',
        'Tagalog': 'Magtanong at magbahagi ng karanasan',
      },
      'Tech Glossary': {
        'English': 'Tech Glossary',
        'Tagalog': 'Talasalitaan ng Teknolohiya',
      },
      'Look up any confusing tech words': {
        'English': 'Look up any confusing tech words',
        'Tagalog': 'Hanapin ang kahit anong nakakalitong tech words',
      },
      'Settings': {
        'English': 'Settings',
        'Tagalog': 'Mga Setting',
      },
      'Customize text size, language, and features': {
        'English': 'Customize text size, language, and features',
        'Tagalog': 'I-customize ang laki ng text, wika, at mga feature',
      },
    };

    return translations[key]?[_selectedLanguage] ?? key;
  }

  List<UIOnboardingStep> _getOnboardingSteps() {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return [
      // Welcome
      UIOnboardingStep(
        title: tContent('welcome_title'),
        description: tContent('welcome_description'),
        explanation: tContent('welcome_explanation'),
        uiType: UIType.welcome,
        color: Colors.blue.shade600,
      ),

      // App Layout - Desktop
      if (!isMobile)
        UIOnboardingStep(
          title: tContent('desktop_layout_title'),
          description: tContent('desktop_layout_description'),
          explanation: tContent('desktop_layout_explanation'),
          uiType: UIType.desktopLayout,
          highlights: [
            UIHighlight(
              area: HighlightArea.leftSidebar,
              label: tContent('Navigation Menu'),
              description: tContent('All your main sections are here'),
            ),
            UIHighlight(
              area: HighlightArea.mainContent,
              label: tContent('Main Content Area'),
              description: tContent('This is where everything appears'),
            ),
          ],
          color: Colors.teal.shade600,
        ),

      // App Layout - Mobile
      if (isMobile)
        UIOnboardingStep(
          title: tContent('mobile_layout_title'),
          description: tContent('mobile_layout_description'),
          explanation: tContent('mobile_layout_explanation'),
          uiType: UIType.mobileLayout,
          highlights: [
            UIHighlight(
              area: HighlightArea.topBar,
              label: tContent('Top Bar'),
              description: tContent('App name and settings'),
            ),
            UIHighlight(
              area: HighlightArea.bottomNav,
              label: tContent('Bottom Menu'),
              description: tContent('Quick access to main sections'),
            ),
          ],
          color: Colors.teal.shade600,
        ),

      // Navigation Menu - Desktop
      if (!isMobile)
        UIOnboardingStep(
          title: tContent('sidebar_title'),
          description: tContent('sidebar_description'),
          explanation: tContent('sidebar_explanation'),
          uiType: UIType.sidebarDetail,
          highlights: [
            UIHighlight(
              area: HighlightArea.menuToggle,
              label: tContent('Menu Button'),
              description: tContent('Tap to collapse/expand the sidebar'),
            ),
            UIHighlight(
              area: HighlightArea.navItems,
              label: tContent('Navigation Items'),
              description: tContent('Tap any item to go there'),
            ),
          ],
          color: Colors.indigo.shade600,
        ),

      // Bottom Navigation - Mobile
      if (isMobile)
        UIOnboardingStep(
          title: tContent('bottom_nav_title'),
          description: tContent('bottom_nav_description'),
          explanation: tContent('bottom_nav_explanation'),
          uiType: UIType.bottomNavDetail,
          highlights: [
            UIHighlight(
              area: HighlightArea.bottomNavIcons,
              label: tContent('Navigation Icons'),
              description: tContent('Tap to switch between sections'),
            ),
          ],
          color: Colors.indigo.shade600,
        ),

      // Home Button
      UIOnboardingStep(
        title: tContent('home_title'),
        description: tContent('home_description'),
        explanation: tContent('home_explanation'),
        uiType: UIType.highlightHome,
        highlights: [
          UIHighlight(
            area: HighlightArea.homeButton,
            label: tContent('Home'),
            description: tContent('Tap here anytime to go back to the start'),
          ),
        ],
        color: Colors.blue.shade600,
      ),

      // Tutorials Button
      UIOnboardingStep(
        title: tContent('tutorials_title'),
        description: tContent('tutorials_description'),
        explanation: tContent('tutorials_explanation'),
        uiType: UIType.highlightTutorials,
        highlights: [
          UIHighlight(
            area: HighlightArea.tutorialsButton,
            label: tContent('Tutorials'),
            description: tContent('Learn how to use different apps'),
          ),
        ],
        color: Colors.green.shade600,
      ),

      // Games Button
      UIOnboardingStep(
        title: tContent('games_title'),
        description: tContent('games_description'),
        explanation: tContent('games_explanation'),
        uiType: UIType.highlightGames,
        highlights: [
          UIHighlight(
            area: HighlightArea.gamesButton,
            label: tContent('Games'),
            description: tContent('Fun learning activities'),
          ),
        ],
        color: Colors.pink.shade600,
      ),

      // News Button
      UIOnboardingStep(
        title: tContent('news_title'),
        description: tContent('news_description'),
        explanation: tContent('news_explanation'),
        uiType: UIType.highlightNews,
        highlights: [
          UIHighlight(
            area: HighlightArea.newsButton,
            label: tContent('News'),
            description: tContent('Read latest tech news and updates'),
          ),
        ],
        color: Colors.orange.shade600,
      ),

      // Community Button
      UIOnboardingStep(
        title: tContent('community_title'),
        description: tContent('community_description'),
        explanation: tContent('community_explanation'),
        uiType: UIType.highlightCommunity,
        highlights: [
          UIHighlight(
            area: HighlightArea.communityButton,
            label: tContent('Community'),
            description: tContent('Ask questions and share experiences'),
          ),
        ],
        color: Colors.cyan.shade600,
      ),

      // Tech Glossary
      UIOnboardingStep(
        title: tContent('glossary_title'),
        description: tContent('glossary_description'),
        explanation: isMobile
            ? tContent('glossary_explanation_mobile')
            : tContent('glossary_explanation_desktop'),
        uiType: UIType.highlightGlossary,
        highlights: [
          UIHighlight(
            area: HighlightArea.glossaryButton,
            label: tContent('Tech Glossary'),
            description: tContent('Look up any confusing tech words'),
          ),
        ],
        color: Colors.amber.shade700,
      ),

      // Settings Button
      UIOnboardingStep(
        title: tContent('settings_title'),
        description: tContent('settings_description'),
        explanation: isMobile
            ? tContent('settings_explanation_mobile')
            : tContent('settings_explanation_desktop'),
        uiType: UIType.highlightSettings,
        highlights: [
          UIHighlight(
            area: HighlightArea.settingsButton,
            label: tContent('Settings'),
            description:
                tContent('Customize text size, language, and features'),
          ),
        ],
        color: Colors.purple.shade600,
      ),

      // Text Size Feature
      UIOnboardingStep(
        title: tContent('text_size_title'),
        description: tContent('text_size_description'),
        explanation: tContent('text_size_explanation'),
        uiType: UIType.highlightTextSize,
        color: Colors.orange.shade600,
      ),

      // Language Switching
      UIOnboardingStep(
        title: tContent('language_title'),
        description: tContent('language_description'),
        explanation: tContent('language_explanation'),
        uiType: UIType.highlightLanguage,
        color: Colors.teal.shade600,
      ),

      // Audio Features
      UIOnboardingStep(
        title: tContent('audio_title'),
        description: tContent('audio_description'),
        explanation: tContent('audio_explanation'),
        uiType: UIType.highlightAudio,
        color: Colors.deepPurple.shade600,
      ),

      // Practice Tip
      UIOnboardingStep(
        title: tContent('reminder_title'),
        description: tContent('reminder_description'),
        explanation: tContent('reminder_explanation'),
        uiType: UIType.reminder,
        color: Colors.yellow.shade700,
      ),

      // Ready to start
      UIOnboardingStep(
        title: tContent('complete_title'),
        description: tContent('complete_description'),
        explanation: tContent('complete_explanation'),
        uiType: UIType.complete,
        color: Colors.green.shade600,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Show language selection screen first
    if (_showLanguageSelection) {
      return _buildLanguageSelectionScreen(context);
    }

    // Then show the onboarding
    return Consumer<FontSizeProvider>(
      builder: (context, fontProvider, child) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isMobile = screenWidth < 600;
        final fontSize = fontProvider.fontSize;
        final steps = _getOnboardingSteps();

        return Scaffold(
          backgroundColor: Colors.grey.shade50,
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('App Tour'),
                            style: TextStyle(
                              fontSize: fontSize * 1.2,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF27445D),
                            ),
                          ),
                          Text(
                            '${t('Step')} ${currentPage + 1} ${t('of')} ${steps.length}',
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
                          t('Skip Tour'),
                          style: TextStyle(
                            fontSize: fontSize * 0.9,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Progress
                Container(
                  margin: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: (currentPage + 1) / steps.length,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          steps[currentPage].color,
                        ),
                        minHeight: 6,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${((currentPage + 1) / steps.length * 100).round()}% Complete',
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

                        if (_isTtsEnabled) {
                          final step = steps[index];
                          _speakText(
                            '${step.title}. ${step.description}. ${step.explanation}',
                          );
                        }
                      }
                    },
                    itemCount: steps.length,
                    itemBuilder: (context, index) => _buildOnboardingPage(
                      steps[index],
                      isMobile,
                      fontSize,
                    ),
                  ),
                ),

                // Navigation
                Container(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  child: Column(
                    children: [
                      // Page indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          steps.length,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: currentPage == index ? 12 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: currentPage == index
                                  ? steps[currentPage].color
                                  : Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Navigation buttons
                      Row(
                        children: [
                          // Previous button
                          Expanded(
                            flex: 1,
                            child: currentPage > 0
                                ? Align(
                                    alignment: Alignment.centerLeft,
                                    child: SizedBox(
                                      width: isMobile ? 130 : 140,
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
                                        icon: const Icon(Icons.arrow_back,
                                            size: 20),
                                        label: Text(
                                          t('Back'),
                                          style: TextStyle(
                                            fontSize: fontSize * 0.8,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),

                          const Expanded(flex: 1, child: SizedBox()),

                          // Next button
                          Expanded(
                            flex: 1,
                            child: Align(
                              alignment: currentPage == steps.length - 1
                                  ? Alignment.center
                                  : Alignment.centerRight,
                              child: SizedBox(
                                width: currentPage == steps.length - 1
                                    ? (isMobile ? 180 : 190)
                                    : (isMobile ? 130 : 140),
                                height: 56,
                                child: ElevatedButton.icon(
                                  onPressed: _isLoading ? null : _nextPage,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: steps[currentPage].color,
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
                                          currentPage == steps.length - 1
                                              ? Icons.check_circle
                                              : Icons.arrow_forward,
                                          size: 20,
                                        ),
                                  label: Text(
                                    currentPage == steps.length - 1
                                        ? t('Get Started')
                                        : t('Next'),
                                    style: TextStyle(
                                      fontSize: fontSize * 0.8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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

  // Language Selection Screen
  Widget _buildLanguageSelectionScreen(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: const Color(0xFF27445D),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 24 : 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Logo
                Container(
                  width: isMobile ? 100 : 140,
                  height: isMobile ? 100 : 140,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/seniorsurfersLogoNoName.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.waves,
                        color: Color(0xFF27445D),
                        size: 60,
                      );
                    },
                  ),
                ),

                SizedBox(height: isMobile ? 32 : 48),

                // Welcome Text - English
                Text(
                  'Welcome to Senior Surfers!',
                  style: TextStyle(
                    fontSize: isMobile ? 28 : 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                // Welcome Text - Tagalog
                Text(
                  'Maligayang pagdating sa Senior Surfers!',
                  style: TextStyle(
                    fontSize: isMobile ? 24 : 30,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: isMobile ? 24 : 32),

                // Instruction Text - English
                Text(
                  'Please choose your language',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 22,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                // Instruction Text - Tagalog
                Text(
                  'Mangyaring pumili ng iyong wika',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 20,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: isMobile ? 40 : 56),

                // Language Buttons Container
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    children: [
                      // English Button
                      _buildLanguageButton(
                        context: context,
                        language: 'English',
                        displayText: 'English',
                        subtitle: 'Continue in English',
                        icon: Icons.language,
                        isMobile: isMobile,
                      ),

                      const SizedBox(height: 20),

                      // Tagalog Button
                      _buildLanguageButton(
                        context: context,
                        language: 'Tagalog',
                        displayText: 'Tagalog',
                        subtitle: 'Magpatuloy sa Tagalog',
                        icon: Icons.translate,
                        isMobile: isMobile,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: isMobile ? 32 : 48),

                // Helper Text
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.white.withOpacity(0.9),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'You can change the language anytime in Settings',
                              style: TextStyle(
                                fontSize: isMobile ? 13 : 15,
                                color: Colors.white.withOpacity(0.9),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Maaari mong baguhin ang wika anumang oras sa Settings',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageButton({
    required BuildContext context,
    required String language,
    required String displayText,
    required String subtitle,
    required IconData icon,
    required bool isMobile,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _selectLanguage(language),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF27445D),
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 20,
            vertical: isMobile ? 16 : 20,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(isMobile ? 8 : 12),
              decoration: BoxDecoration(
                color: const Color(0xFF27445D).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: isMobile ? 24 : 36,
                color: const Color(0xFF27445D),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayText,
                    style: TextStyle(
                      fontSize: isMobile ? 20 : 26,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF27445D),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 15,
                      color: const Color(0xFF27445D).withOpacity(0.7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: const Color(0xFF27445D),
              size: isMobile ? 20 : 28,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectLanguage(String language) async {
    setState(() {
      _selectedLanguage = language;
      _isLoading = true;
    });

    try {
      // Update language provider
      final languageProvider =
          Provider.of<LanguageProvider>(context, listen: false);
      await languageProvider.setLanguage(language);

      // Set TTS language for proper pronunciation
      await TTSService().setLanguage(language);
      print('TTS language set to: $language');

      // Try to save to database (optional - won't break if fails)
      try {
        final user = Supabase.instance.client.auth.currentUser;
        if (user != null) {
          await Supabase.instance.client
              .from('users')
              .update({'preferred_language': language}).eq('id', user.id);
          print('✅ Language saved to database');
        }
      } catch (dbError) {
        // Database save failed - continue anyway
        print('⚠️ Could not save language to database: $dbError');
        print('💡 Language still set in app - this is OK!');
      }

      // Wait a bit for the animation
      await Future.delayed(const Duration(milliseconds: 300));

      // Hide language selection and show onboarding
      if (mounted) {
        setState(() {
          _showLanguageSelection = false;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error selecting language: $e');
      // Still proceed even if errors occurred
      if (mounted) {
        setState(() {
          _showLanguageSelection = false;
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildOnboardingPage(
    UIOnboardingStep step,
    bool isMobile,
    double fontSize,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1024;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;

    // Desktop/Tablet: Side-by-side layout
    if (isDesktop || isTablet) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 40 : 24,
          vertical: 20,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left side: Visual mockup
            Expanded(
              flex: isDesktop ? 2 : 1,
              child: Center(
                child: _buildUIVisualization(step, false, fontSize),
              ),
            ),

            SizedBox(width: isDesktop ? 40 : 24),

            // Right side: Text content
            Expanded(
              flex: isDesktop ? 3 : 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  GestureDetector(
                    onLongPress: () => _speakText(step.title),
                    child: Text(
                      step.title,
                      style: TextStyle(
                        fontSize: fontSize * 1.8,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF27445D),
                        height: 1.2,
                      ),
                    ),
                  ),

                  SizedBox(height: isDesktop ? 16 : 12),

                  // Description
                  GestureDetector(
                    onLongPress: () => _speakText(step.description),
                    child: Text(
                      step.description,
                      style: TextStyle(
                        fontSize: fontSize * 1.15,
                        fontWeight: FontWeight.w600,
                        color: step.color,
                        height: 1.3,
                      ),
                    ),
                  ),

                  SizedBox(height: isDesktop ? 20 : 16),

                  // Explanation
                  GestureDetector(
                    onLongPress: () => _speakText(step.explanation),
                    child: Container(
                      padding: EdgeInsets.all(isDesktop ? 24 : 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: step.color.withOpacity(0.2),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: step.color.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        step.explanation,
                        style: TextStyle(
                          fontSize: fontSize * 1.05,
                          height: 1.5,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),

                  if (_isTtsEnabled) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: step.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.volume_up, size: 18, color: step.color),
                          const SizedBox(width: 8),
                          Text(
                            t('Long press text to hear it'),
                            style: TextStyle(
                              color: step.color,
                              fontSize: fontSize * 0.85,
                              fontWeight: FontWeight.w600,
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
      );
    }

    // Mobile: Scrollable vertical layout to prevent overflow
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Title
          GestureDetector(
            onLongPress: () => _speakText(step.title),
            child: Text(
              step.title,
              style: TextStyle(
                fontSize: fontSize * 1.3,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF27445D),
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          const SizedBox(height: 8),

          // Description
          GestureDetector(
            onLongPress: () => _speakText(step.description),
            child: Text(
              step.description,
              style: TextStyle(
                fontSize: fontSize * 0.9,
                fontWeight: FontWeight.w600,
                color: step.color,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          const SizedBox(height: 16),

          // Visual mockup - constrained for mobile
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.25,
            ),
            child: Center(
              child: _buildUIVisualization(step, true, fontSize),
            ),
          ),

          const SizedBox(height: 16),

          // Explanation - compact
          GestureDetector(
            onLongPress: () => _speakText(step.explanation),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: step.color.withOpacity(0.2),
                  width: 2,
                ),
              ),
              child: Text(
                step.explanation,
                style: TextStyle(
                  fontSize: fontSize * 0.85,
                  height: 1.4,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          if (_isTtsEnabled) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: step.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.volume_up, size: 14, color: step.color),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      t('Long press text'),
                      style: TextStyle(
                        color: step.color,
                        fontSize: fontSize * 0.75,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Add bottom padding for better scrolling
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildUIVisualization(
    UIOnboardingStep step,
    bool isMobile,
    double fontSize,
  ) {
    // Get actual screen width to determine real device type
    final screenWidth = MediaQuery.of(context).size.width;

    // Classify device type based on screen width
    final bool isDesktopOrTablet = screenWidth >= 600; // Has sidebar navigation
    final bool isMobileDevice = screenWidth < 600; // Has bottom navigation

    switch (step.uiType) {
      case UIType.welcome:
        return _buildWelcomeVisual(step, isMobile);

      case UIType.desktopLayout:
        // Show sidebar layout for desktop/tablet users, bottom nav for mobile users
        return isDesktopOrTablet
            ? _buildDesktopLayoutVisual(step)
            : _buildMobileLayoutVisual(step);

      case UIType.mobileLayout:
        // Show bottom nav for mobile users, sidebar for desktop/tablet users
        return isMobileDevice
            ? _buildMobileLayoutVisual(step)
            : _buildDesktopLayoutVisual(step);

      case UIType.sidebarDetail:
        // Show sidebar detail for desktop/tablet, bottom nav for mobile
        return isDesktopOrTablet
            ? _buildSidebarDetailVisual(step)
            : _buildBottomNavDetailVisual(step);

      case UIType.bottomNavDetail:
        // Show bottom nav for mobile, sidebar for desktop/tablet
        return isMobileDevice
            ? _buildBottomNavDetailVisual(step)
            : _buildSidebarDetailVisual(step);

      case UIType.highlightHome:
      case UIType.highlightTutorials:
      case UIType.highlightGames:
      case UIType.highlightNews:
      case UIType.highlightCommunity:
      case UIType.highlightGlossary:
      case UIType.highlightSettings:
        // Show highlighted sidebar for desktop/tablet, bottom nav for mobile
        return isDesktopOrTablet
            ? _buildHighlightedSidebar(step)
            : _buildHighlightedMobileNav(step);

      case UIType.highlightTextSize:
        return _buildTextSizeVisual(step);

      case UIType.highlightLanguage:
        return _buildLanguageVisual(step);

      case UIType.highlightAudio:
        return _buildAudioVisual(step);

      case UIType.reminder:
        return _buildReminderVisual(step);

      case UIType.complete:
        return _buildCompleteVisual(step);

      default:
        return const SizedBox.shrink();
    }
  }

  // Visual builders
  Widget _buildWelcomeVisual(UIOnboardingStep step, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      constraints: BoxConstraints(
        maxHeight: isMobile ? 130 : 220,
        maxWidth: isMobile ? 170 : 300,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            step.color.withOpacity(0.1),
            step.color.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.waving_hand,
            size: isMobile ? 44 : 80,
            color: step.color,
          ),
          const SizedBox(height: 8),
          Icon(
            Icons.waves,
            size: isMobile ? 36 : 64,
            color: const Color(0xFF27445D),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayoutVisual(UIOnboardingStep step) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate responsive sizing based on available space
        final availableWidth = constraints.maxWidth;
        final availableHeight = constraints.maxHeight;

        // Determine mockup size - scales to fit available space
        final mockupWidth = availableWidth.isFinite
            ? (availableWidth * 0.9).clamp(250.0, 500.0)
            : 400.0;
        final mockupHeight = availableHeight.isFinite
            ? (availableHeight * 0.9).clamp(200.0, 350.0)
            : 280.0;

        return Center(
          child: Container(
            width: mockupWidth,
            height: mockupHeight,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Sidebar mockup with highlight
                Container(
                  width: mockupWidth * 0.2, // 20% of mockup width
                  decoration: BoxDecoration(
                    color: const Color(0xFF27445D),
                    border: Border.all(color: step.color, width: 3),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      bottomLeft: Radius.circular(14),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      bottomLeft: Radius.circular(14),
                    ),
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SizedBox(height: mockupHeight * 0.03),
                          Icon(Icons.menu,
                              color: Colors.white,
                              size: (mockupHeight * 0.08).clamp(16.0, 24.0)),
                          SizedBox(height: mockupHeight * 0.04),
                          ...List.generate(
                            3,
                            (i) => Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: mockupHeight * 0.02),
                              child: Container(
                                width: mockupWidth * 0.12,
                                height: mockupWidth * 0.12,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: mockupHeight * 0.03),
                        ],
                      ),
                    ),
                  ),
                ),
                // Main content area with highlight
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      border: Border.all(color: step.color, width: 3),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(14),
                        bottomRight: Radius.circular(14),
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.article,
                              size: (mockupHeight * 0.2).clamp(32.0, 56.0),
                              color: Colors.grey.shade400),
                          SizedBox(height: mockupHeight * 0.04),
                          Text(
                            'Content appears here',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: (mockupHeight * 0.05).clamp(11.0, 16.0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileLayoutVisual(UIOnboardingStep step) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate responsive sizing based on available space
        final availableWidth = constraints.maxWidth;
        final availableHeight = constraints.maxHeight;

        // Determine mockup size - scales to fit available space
        // Mobile phone aspect ratio (more narrow and tall)
        final mockupWidth = availableWidth.isFinite
            ? (availableWidth * 0.7).clamp(150.0, 250.0)
            : 200.0;
        final mockupHeight = availableHeight.isFinite
            ? (availableHeight * 0.9).clamp(250.0, 400.0)
            : 320.0;

        return Center(
          child: Container(
            width: mockupWidth,
            height: mockupHeight,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.grey.shade300, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Top bar with highlight
                Container(
                  padding: EdgeInsets.all(mockupHeight * 0.035),
                  decoration: BoxDecoration(
                    color: const Color(0xFF27445D),
                    border: Border.all(color: step.color, width: 3),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(21),
                      topRight: Radius.circular(21),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.waves,
                          color: Colors.white,
                          size: (mockupHeight * 0.07).clamp(18.0, 28.0)),
                      SizedBox(width: mockupWidth * 0.04),
                      Expanded(
                        child: Text(
                          'Senior Surfers',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: (mockupHeight * 0.045).clamp(11.0, 16.0),
                          ),
                        ),
                      ),
                      Icon(Icons.settings,
                          color: Colors.white,
                          size: (mockupHeight * 0.06).clamp(16.0, 24.0)),
                    ],
                  ),
                ),
                // Content area
                Expanded(
                  child: Container(
                    color: Colors.grey.shade50,
                    child: Center(
                      child: Icon(Icons.article,
                          size: (mockupHeight * 0.15).clamp(32.0, 56.0),
                          color: Colors.grey.shade400),
                    ),
                  ),
                ),
                // Bottom nav with highlight
                Container(
                  padding: EdgeInsets.symmetric(vertical: mockupHeight * 0.025),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: step.color, width: 3),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(21),
                      bottomRight: Radius.circular(21),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildResponsiveBottomNavItem(
                          Icons.home, 'Home', true, mockupHeight),
                      _buildResponsiveBottomNavItem(
                          Icons.school, 'Tutorial', false, mockupHeight),
                      _buildResponsiveBottomNavItem(
                          Icons.games, 'Games', false, mockupHeight),
                      _buildResponsiveBottomNavItem(
                          Icons.newspaper, 'News', false, mockupHeight),
                      _buildResponsiveBottomNavItem(
                          Icons.forum, 'Community', false, mockupHeight),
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

  Widget _buildResponsiveBottomNavItem(
      IconData icon, String label, bool selected, double mockupHeight) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: (mockupHeight * 0.06).clamp(16.0, 24.0),
          color: selected ? const Color(0xFF27445D) : Colors.grey,
        ),
        SizedBox(height: mockupHeight * 0.006),
        Text(
          label,
          style: TextStyle(
            fontSize: (mockupHeight * 0.028).clamp(8.0, 11.0),
            color: selected ? const Color(0xFF27445D) : Colors.grey,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavItem(IconData icon, String label, bool selected) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 20,
          color: selected ? const Color(0xFF27445D) : Colors.grey,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: selected ? const Color(0xFF27445D) : Colors.grey,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildSidebarDetailVisual(UIOnboardingStep step) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 320,
        maxWidth: 200,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF27445D),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: step.color.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:
                        const Icon(Icons.menu, color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.waves, color: Colors.white, size: 16),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            // Menu items - reduced padding and items
            Flexible(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 3),
                    _buildSidebarItem(
                        Icons.settings, 'Settings', false, step.color),
                    _buildSidebarItem(
                        Icons.emoji_events, 'Achievements', false, step.color),
                    const Divider(color: Colors.white24, height: 1),
                    _buildSidebarItem(Icons.home, 'Home', true, step.color),
                    _buildSidebarItem(
                        Icons.school, 'Tutorials', false, step.color),
                    _buildSidebarItem(Icons.games, 'Games', false, step.color),
                    _buildSidebarItem(
                        Icons.newspaper, 'News', false, step.color),
                    const SizedBox(height: 3),
                  ],
                ),
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Padding(
              padding: const EdgeInsets.all(5),
              child:
                  _buildSidebarItem(Icons.book, 'Glossary', false, step.color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarItem(
      IconData icon, String label, bool selected, Color accentColor) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? Colors.white.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border:
            selected ? Border.all(color: Colors.white.withOpacity(0.3)) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavDetailVisual(UIOnboardingStep step) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: 320,
        maxHeight: 80,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: step.color, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildHighlightedBottomNavItem(
                Icons.home, 'Home', true, step.color),
            _buildHighlightedBottomNavItem(
                Icons.school, 'Tutorials', false, step.color),
            _buildHighlightedBottomNavItem(
                Icons.games, 'Games', false, step.color),
            _buildHighlightedBottomNavItem(
                Icons.newspaper, 'News', false, step.color),
            _buildHighlightedBottomNavItem(
                Icons.forum, 'Community', false, step.color),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlightedBottomNavItem(
      IconData icon, String label, bool selected, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: selected
            ? const Color(0xFF27445D).withOpacity(0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: selected ? Border.all(color: accentColor, width: 2) : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 22,
            color: selected ? const Color(0xFF27445D) : Colors.grey,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: selected ? const Color(0xFF27445D) : Colors.grey,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightedSidebar(UIOnboardingStep step) {
    IconData highlightIcon;
    String highlightLabel;
    int highlightIndex;

    switch (step.uiType) {
      case UIType.highlightHome:
        highlightIcon = Icons.home;
        highlightLabel = 'Home';
        highlightIndex = 2;
        break;
      case UIType.highlightTutorials:
        highlightIcon = Icons.school;
        highlightLabel = 'Tutorials';
        highlightIndex = 3;
        break;
      case UIType.highlightGames:
        highlightIcon = Icons.games;
        highlightLabel = 'Games';
        highlightIndex = 4;
        break;
      case UIType.highlightNews:
        highlightIcon = Icons.newspaper;
        highlightLabel = 'News';
        highlightIndex = 5;
        break;
      case UIType.highlightCommunity:
        highlightIcon = Icons.forum;
        highlightLabel = 'Community';
        highlightIndex = 6;
        break;
      case UIType.highlightGlossary:
        highlightIcon = Icons.book;
        highlightLabel = 'Tech Glossary';
        highlightIndex = 7;
        break;
      case UIType.highlightSettings:
        highlightIcon = Icons.settings;
        highlightLabel = 'Settings';
        highlightIndex = 0;
        break;
      default:
        highlightIcon = Icons.home;
        highlightLabel = 'Home';
        highlightIndex = 2;
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 320,
        maxWidth: 200,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF27445D),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.menu, color: Colors.white70, size: 16),
                  const SizedBox(width: 6),
                  const Icon(Icons.waves, color: Colors.white70, size: 16),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Flexible(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 3),
                    _buildSidebarItem(
                        Icons.settings,
                        'Settings',
                        highlightIndex == 0,
                        highlightIndex == 0 ? step.color : Colors.transparent),
                    _buildSidebarItem(
                        Icons.emoji_events,
                        'Achievements',
                        highlightIndex == 1,
                        highlightIndex == 1 ? step.color : Colors.transparent),
                    const Divider(color: Colors.white24, height: 1),
                    _buildSidebarItem(Icons.home, 'Home', highlightIndex == 2,
                        highlightIndex == 2 ? step.color : Colors.transparent),
                    _buildSidebarItem(
                        Icons.school,
                        'Tutorials',
                        highlightIndex == 3,
                        highlightIndex == 3 ? step.color : Colors.transparent),
                    _buildSidebarItem(Icons.games, 'Games', highlightIndex == 4,
                        highlightIndex == 4 ? step.color : Colors.transparent),
                    _buildSidebarItem(
                        Icons.newspaper,
                        'News',
                        highlightIndex == 5,
                        highlightIndex == 5 ? step.color : Colors.transparent),
                    const SizedBox(height: 3),
                  ],
                ),
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Padding(
              padding: const EdgeInsets.all(5),
              child: _buildSidebarItem(
                  Icons.book,
                  'Glossary',
                  highlightIndex == 7,
                  highlightIndex == 7 ? step.color : Colors.transparent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlightedMobileNav(UIOnboardingStep step) {
    int highlightIndex;

    switch (step.uiType) {
      case UIType.highlightHome:
        highlightIndex = 0;
        break;
      case UIType.highlightTutorials:
        highlightIndex = 1;
        break;
      case UIType.highlightGames:
        highlightIndex = 2;
        break;
      case UIType.highlightNews:
        highlightIndex = 3;
        break;
      case UIType.highlightCommunity:
        highlightIndex = 4;
        break;
      case UIType.highlightSettings:
      case UIType.highlightGlossary:
        // Show a phone with settings icon highlighted at top
        return _buildMobileHeaderHighlight(step);
      default:
        highlightIndex = 0;
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: 320,
        maxHeight: 80,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: step.color, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildHighlightedBottomNavItem(
                Icons.home, 'Home', highlightIndex == 0, step.color),
            _buildHighlightedBottomNavItem(
                Icons.school, 'Tutorials', highlightIndex == 1, step.color),
            _buildHighlightedBottomNavItem(
                Icons.games, 'Games', highlightIndex == 2, step.color),
            _buildHighlightedBottomNavItem(
                Icons.newspaper, 'News', highlightIndex == 3, step.color),
            _buildHighlightedBottomNavItem(
                Icons.forum, 'Community', highlightIndex == 4, step.color),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileHeaderHighlight(UIOnboardingStep step) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: 300,
        maxHeight: 60,
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF27445D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: step.color, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.waves, color: Colors.white70, size: 24),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Senior Surfers',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: step.color.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: step.color, width: 2),
              ),
              child: const Icon(Icons.settings, color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextSizeVisual(UIOnboardingStep step) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 180,
        maxWidth: 250,
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: step.color, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: step.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: step.color, width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.text_fields, color: step.color, size: 22),
                  const SizedBox(width: 5),
                  Text(
                    'Aa',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: step.color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text('Small', style: TextStyle(fontSize: 10)),
            const SizedBox(height: 4),
            Text('Medium', style: TextStyle(fontSize: 13)),
            const SizedBox(height: 4),
            Text('Large',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageVisual(UIOnboardingStep step) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 180,
        maxWidth: 280,
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: step.color, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: step.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: step.color, width: 2),
              ),
              child: Icon(Icons.language, color: step.color, size: 26),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLanguageOption('English', '🇺🇸', step.color, true),
                _buildLanguageOption('Tagalog', '🇵🇭', step.color, false),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
      String label, String flag, Color color, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? color.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? color : Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(flag, style: TextStyle(fontSize: 15)),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              color: selected ? color : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioVisual(UIOnboardingStep step) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 180,
        maxWidth: 250,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: step.color, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: step.color.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: step.color, width: 3),
              ),
              child: Icon(Icons.volume_up, color: step.color, size: 36),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.touch_app, color: step.color, size: 16),
                  const SizedBox(width: 5),
                  Text(
                    'Long press',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: step.color,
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

  Widget _buildReminderVisual(UIOnboardingStep step) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 180,
        maxWidth: 250,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              step.color.withOpacity(0.2),
              step.color.withOpacity(0.05),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: step.color, width: 3),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lightbulb, size: 42, color: step.color),
            const SizedBox(height: 8),
            Icon(Icons.shield_outlined,
                size: 34, color: step.color.withOpacity(0.7)),
            const SizedBox(height: 6),
            Text(
              'Safe to Explore!',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: step.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompleteVisual(UIOnboardingStep step) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 180,
        maxWidth: 250,
      ),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              step.color.withOpacity(0.2),
              step.color.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 60, color: step.color),
            const SizedBox(height: 10),
            Icon(Icons.rocket_launch,
                size: 42, color: step.color.withOpacity(0.8)),
          ],
        ),
      ),
    );
  }
}

// Data models
enum UIType {
  welcome,
  desktopLayout,
  mobileLayout,
  sidebarDetail,
  bottomNavDetail,
  highlightHome,
  highlightTutorials,
  highlightGames,
  highlightNews,
  highlightCommunity,
  highlightGlossary,
  highlightSettings,
  highlightTextSize,
  highlightLanguage,
  highlightAudio,
  reminder,
  complete,
}

enum HighlightArea {
  leftSidebar,
  mainContent,
  topBar,
  bottomNav,
  menuToggle,
  navItems,
  bottomNavIcons,
  homeButton,
  tutorialsButton,
  gamesButton,
  newsButton,
  communityButton,
  glossaryButton,
  settingsButton,
}

class UIOnboardingStep {
  final String title;
  final String description;
  final String explanation;
  final UIType uiType;
  final List<UIHighlight>? highlights;
  final Color color;

  UIOnboardingStep({
    required this.title,
    required this.description,
    required this.explanation,
    required this.uiType,
    this.highlights,
    required this.color,
  });
}

class UIHighlight {
  final HighlightArea area;
  final String label;
  final String description;

  UIHighlight({
    required this.area,
    required this.label,
    required this.description,
  });
}
