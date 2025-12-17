// File: FIXED main.dart with correct imports
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:senior_surfers/interactivegames/crossword_puzzle_gmeet.dart';
import 'package:senior_surfers/tutorial_page_viewer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'providers/font_size_provider.dart';
import 'services/tts_service.dart';
import 'welcome_page.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'games_page.dart';
import 'progress/progress.dart';
import 'community forum/comdboard.dart';
import 'package:senior_surfers/settings_page.dart';
import 'achievements_page.dart';
import 'package:senior_surfers/practice_mode_apps/GoogleMeetPage/gmeetwcpage1.dart';
import 'practice_mode.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'notification/notification.dart';
import 'games/googlemeet.dart';
import 'package:senior_surfers/practice_mode_apps/GoogleMeetPage/gmeetwcpage.dart';
import 'admin/admin_dashboard.dart';
import 'admin/admin_login.dart';
import 'admin/admin_community.dart';
import 'tech_glossary.dart';
import 'admin/admin_tutorial.dart';
import 'admin/admin_analysis.dart';
import 'games/zoom.dart';
import 'practice_mode_apps/GoogleMeetPage/joinmeet.dart';
import 'practice_mode_apps/GoogleMeetPage/joinmeet2.dart';
import 'practice_mode_apps/GoogleMeetPage/joinmeet3.dart';
import 'tutorial_page.dart';
import 'header_widget.dart';
import 'homepage.dart';
import 'interactivegames/gmeet.dart';
import 'interactivegames/gmeet1.dart';
import 'onboarding_page.dart';
import 'gmeetvideo.dart';
import 'providers/language_provider.dart';
import 'news.dart';
import 'onboarding_page_interactive.dart';
import 'forgot_password_page.dart';
import 'reset_password_page.dart';
import 'video_player_page.dart';


// Global instance for notifications
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize WebView platform
  if (kIsWeb) {
    try {
      print('🌐 Running on web platform');
    } catch (e) {
      print('⚠️ WebView initialization skipped for web: $e');
    }
  } else {
    print('📱 Running on native platform');
  }

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://jcnglhmzfgcbieeflzif.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpjbmdsaG16ZmdjYmllZWZsemlmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDI3OTk4MzksImV4cCI6MjA1ODM3NTgzOX0.1HL3EQ_dMoLQoK5fF6A9jY3Uu2BGi99DJeVSAV0bMbs',
  );

  // Initialize TTS
  await TTSService().initialize();

  // Initialize notifications...
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings();
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Wrap the app with providers
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FontSizeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

final GoRouter _router = GoRouter(
  debugLogDiagnostics: true,
  initialLocation: '/',
  redirect: (BuildContext context, GoRouterState state) {
    final supabase = Supabase.instance.client;
    final currentUser = supabase.auth.currentUser;
    final currentPath = state.matchedLocation;

    print('🔍 DEBUG: Path: $currentPath, User: ${currentUser?.id}');

    // List of public routes that don't require authentication
    final publicRoutes = [
      '/',
      '/login',
      '/signup',
      '/forgot-password',
      '/reset-password',
      '/admin-login',
      '/onboarding',
    ];

    // Check if the user is trying to access admin routes
    final isGoingToAdminRoute =
        currentPath.startsWith('/admin') && currentPath != '/admin-login';

    // Admin route handling
    if (currentUser == null && isGoingToAdminRoute) {
      return '/admin-login';
    }
    if (currentUser != null && currentPath == '/admin-login') {
      return '/admin/analysis';
    }

    if (currentUser == null) {
      // User not logged in - allow access to public routes
      if (publicRoutes.contains(currentPath)) {
        return null;
      } else {
        return '/';
      }
    } else {
      // User is logged in - simplified logic
      print('✅ User is authenticated: ${currentUser.id}');

      // Allow access to onboarding page
      if (currentPath == '/onboarding') {
        return null;
      }

      // For login/signup pages, redirect to home1 (onboarding check happens there)
      if (currentPath == '/login' || currentPath == '/signup') {
        return '/home1';
      }

      // Allow access to all other authenticated routes
      // Onboarding check will happen in HomePage1 itself
    }

    return null;
  },
  routes: [
    // Welcome page as the main landing page
    GoRoute(path: '/', builder: (context, state) => const WelcomePage()),

    // Authentication routes
    GoRoute(path: '/login', builder: (context, state) => const LoginPagee()),
    GoRoute(path: '/signup', builder: (context, state) => const SignUpPage()),

    // Forgot Password Routes
    GoRoute(
      path: '/forgot-password',
      name: 'forgot-password',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: '/reset-password',
      name: 'reset-password',
      builder: (context, state) => const ResetPasswordPage(),
    ),

    // Onboarding route
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingPageInteractive(),
    ),
    GoRoute(path: '/header', builder: (context, state) => const HeaderWidget()),
    GoRoute(path: '/home1', builder: (context, state) => const HomePage1()),
    GoRoute(path: '/tutorials', builder: (context, state) => TutorialPage()),
    GoRoute(path: '/practice', builder: (context, state) => PracticeModePage()),
    GoRoute(path: '/settingsD', builder: (context, state) => SettingsPage()),
    GoRoute(path: '/games', builder: (context, state) => GamesPage()),

    // News route
    GoRoute(
      path: '/news',
      builder: (context, state) => const NewsPagee(),
    ),

    GoRoute(
      path: '/notification',
      builder: (context, state) => NotificationPage(),
    ),
    GoRoute(
      path: '/gmeet-install-video',
      builder: (context, state) => GMeetInstallVideoPage(),
    ),
    GoRoute(
      path: '/techglossary',
      builder: (context, state) => const TechGlossaryPage(),
    ),
    GoRoute(
      path: '/progress',
      builder: (context, state) => const ProgressPage(),
    ),
    GoRoute(
      path: '/community',
      builder: (context, state) => const CommunityForumPage(),
    ),
    GoRoute(
      path: '/achievements',
      builder: (context, state) => const AchievementLeaderboardPage(),
    ),
    GoRoute(
      path: '/gmeet-tutorial',
      builder: (context, state) => const GoogleMeetTutorial(),
    ),
    GoRoute(
      path: '/gmeet-join-tutorial',
      name: 'gmeet-join-tutorial',
      builder: (context, state) => const GoogleMeetJoinTutorial(),
    ),
    GoRoute(
      path: '/gmeetDashboard',
      builder: (context, state) => const Gmeet(),
    ),
    GoRoute(
      path: '/gmeetgame',
      builder: (context, state) => const GoogleMeetAdventureGame(),
    ),
    GoRoute(path: '/gmeetSignin1', builder: (context, state) => const GMeet2()),
    GoRoute(path: '/joinmeet1', builder: (context, state) => const JoinMeet1()),
    GoRoute(path: '/joinmeet2', builder: (context, state) => const JoinMeet2()),
    GoRoute(
      path: '/joinmeet3',
      builder: (context, state) => const JoinMeet3Screen(),
    ),
    GoRoute(
      path: '/crossword',
      builder: (context, state) => const GoogleMeetCrosswordPuzzle(),
    ),

    // ===== THESE ROUTES MUST BE OUTSIDE THE ADMIN SHELL =====
    // Tutorial viewer route (for users viewing step-by-step tutorials)
    GoRoute(
      path: '/tutorial-viewer/:tutorialId',
      builder: (context, state) {
        final tutorialId = state.pathParameters['tutorialId']!;
        return TutorialViewerPage(tutorialId: tutorialId);
      },
    ),

    // Video player route (for users watching tutorial videos)
    GoRoute(
      path: '/video-player',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return SimpleVideoPlayerPage(
          videoUrl: extra?['videoUrl'] ?? '',
          title: extra?['title'] ?? 'Video',
        );
      },
    ),
    // ===== END OF USER ROUTES =====

    // Admin routes
    GoRoute(
      path: '/admin-login',
      builder: (context, state) => const AdminLoginPage(),
    ),
    ShellRoute(
      builder: (context, state, child) {
        return AdminDashboard(child: child);
      },
      routes: [
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AnalysisPage(),
        ),
        GoRoute(
          path: '/admin/analysis',
          builder: (context, state) => const AnalysisPage(),
        ),
        GoRoute(
          path: '/admin/tutorials',
          builder: (context, state) => const AddTutorialPage(),
        ),
        GoRoute(
          path: '/admin/community',
          builder: (context, state) => AdminCommunityScreen(),
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Page Not Found')),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Page Not Found',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'The requested page "${state.matchedLocation}" was not found.',
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.home),
            label: const Text('Go to Welcome'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF27445D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              final supabase = Supabase.instance.client;
              final currentUser = supabase.auth.currentUser;
              if (currentUser != null) {
                context.go('/home1');
              } else {
                context.go('/');
              }
            },
            child: const Text('Go to Home'),
          ),
        ],
      ),
    ),
  ),
);

// MyApp StatefulWidget with Auth Listener for Password Recovery
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _setupAuthListener();
  }

  // Setup auth listener for password recovery
  void _setupAuthListener() {
    _supabase.auth.onAuthStateChange.listen((data) {
      final event = data.event;

      print('🔐 Auth event: $event');

      // Handle password recovery - automatically navigate to reset password page
      if (event == AuthChangeEvent.passwordRecovery) {
        print('🔑 Password recovery detected - navigating to reset password page');
        _router.go('/reset-password');
      }

      // Handle sign out
      if (event == AuthChangeEvent.signedOut) {
        print('👋 User signed out');
        _router.go('/login');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FontSizeProvider>(
      builder: (context, fontProvider, child) {
        final baseTheme = ThemeData(
          primarySwatch: Colors.blue,
          brightness: Brightness.light,
          scaffoldBackgroundColor: Colors.white,
          textTheme: const TextTheme(
            bodyMedium: TextStyle(color: Colors.black),
            bodyLarge: TextStyle(color: Colors.black),
            titleMedium: TextStyle(color: Colors.black),
            titleLarge: TextStyle(color: Colors.black),
          ),
          cardColor: Colors.white,
          dialogBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Color(0xFF27445D),
            elevation: 0,
          ),
        );

        final scaledTheme = fontProvider.isLoading
            ? baseTheme
            : fontProvider.getScaledTheme(baseTheme);

        return MaterialApp.router(
          title: 'Senior Surfers',
          debugShowCheckedModeBanner: false,
          theme: scaledTheme,
          darkTheme: scaledTheme,
          themeMode: ThemeMode.light,
          routerConfig: _router,
        );
      },
    );
  }
}

// Wrapper widget to check onboarding status and redirect accordingly
class OnboardingCheckWrapper extends StatefulWidget {
  const OnboardingCheckWrapper({Key? key}) : super(key: key);

  @override
  State<OnboardingCheckWrapper> createState() => _OnboardingCheckWrapperState();
}

class _OnboardingCheckWrapperState extends State<OnboardingCheckWrapper> {
  bool _isChecking = true;
  bool _hasChecked = false;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    if (_hasChecked) return;
    _hasChecked = true;

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        print('❌ No user found - redirecting to welcome');
        if (mounted) context.go('/');
        return;
      }

      print('🔍 Checking onboarding status for user: ${user.id}');
      print('🔍 User email: ${user.email}');

      final userCheck = await Supabase.instance.client
          .from('users')
          .select('*')
          .eq('id', user.id);

      print('🔍 User query result: $userCheck');

      if (userCheck.isEmpty) {
        print(
          '🆕 User not found in users table - creating record and showing onboarding',
        );

        try {
          await Supabase.instance.client.from('users').insert({
            'id': user.id,
            'email': user.email ?? '',
            'first_name': '',
            'last_name': '',
            'onboarding_completed': false,
            'tts_enabled': false,
            'created_at': DateTime.now().toIso8601String(),
          });
          print('✅ User record created successfully');
        } catch (insertError) {
          print('❌ Error creating user record: $insertError');
        }

        if (mounted) {
          setState(() {
            _isChecking = false;
          });
          await Future.delayed(const Duration(milliseconds: 500));
          if (mounted) {
            print('🎯 New user - redirecting to onboarding');
            context.go('/onboarding');
          }
        }
        return;
      }

      final userData = userCheck.first;
      final onboardingCompleted = userData['onboarding_completed'] ?? false;

      print('📊 User data: $userData');
      print('📊 Onboarding completed: $onboardingCompleted');

      if (mounted) {
        setState(() {
          _isChecking = false;
        });

        await Future.delayed(const Duration(milliseconds: 500));

        if (mounted) {
          if (onboardingCompleted) {
            print('🏠 User has completed onboarding - redirecting to home');
            context.go('/home1');
          } else {
            print('🎯 First-time user - redirecting to onboarding');
            context.go('/onboarding');
          }
        }
      }
    } catch (e) {
      print('❌ Error checking onboarding status: $e');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Error details: ${e.toString()}');

      if (mounted) {
        setState(() {
          _isChecking = false;
        });

        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          print(
            '🎯 Error occurred - assuming new user, redirecting to onboarding',
          );
          context.go('/onboarding');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isChecking) ...[
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF27445D)),
              ),
              const SizedBox(height: 24),
              const Text(
                'Preparing your experience...',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF27445D),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ] else ...[
              const Icon(
                Icons.check_circle_outline,
                size: 48,
                color: Color(0xFF27445D),
              ),
              const SizedBox(height: 16),
              const Text(
                'Ready!',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF27445D),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}