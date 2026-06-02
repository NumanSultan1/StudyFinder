import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:study_mate_common/study_mate_common.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/group_detail_screen.dart';
import 'screens/groups_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/notifications_settings.dart';
import 'screens/privacy_settings.dart';
import 'screens/help_support.dart';
import 'screens/about.dart';
import 'screens/user_profile_settings.dart';
import 'widgets/bottom_nav_bar.dart';
import 'widgets/animations.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize AuthService – loads persisted credentials
  await AuthService().init();

  // Try initializing Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase initialization failed - app will continue in mock mode
  }

  // Initialize shared database service with default session
  FirebaseService().init(sessionId: 'default-session');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Finder Controller',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const MainScaffold(),
        '/notifications': (context) => const NotificationSettingsScreen(),
        '/privacy': (context) => const PrivacySettingsScreen(),
        '/help': (context) => const HelpSupportScreen(),
        '/about': (context) => const AboutScreen(),
      },
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/group_detail':
            final groupId = settings.arguments as String?;
            if (groupId != null) {
              return PageTransitions.slideTransition(
                GroupDetailScreen(groupId: groupId),
              );
            }
            return null;
          case '/notifications':
            return PageTransitions.slideTransition(const NotificationSettingsScreen());
          case '/privacy':
            return PageTransitions.slideTransition(const PrivacySettingsScreen());
          case '/help':
            return PageTransitions.slideTransition(const HelpSupportScreen());
          case '/about':
            return PageTransitions.slideTransition(const AboutScreen());
          case '/profile_settings':
            return PageTransitions.slideTransition(const UserProfileSettings());
          default:
            return null;
        }
      },
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});
  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;
  final List<Widget> _pages = [
    HomeScreen(),
    GroupsScreen(),
    ChatScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    FirebaseService().activeTabNotifier.value = _selectedIndex;
    FirebaseService().activeTabNotifier.addListener(_tabListener);
  }

  @override
  void dispose() {
    FirebaseService().activeTabNotifier.removeListener(_tabListener);
    super.dispose();
  }

  void _tabListener() {
    final newIndex = FirebaseService().activeTabNotifier.value;
    if (newIndex != _selectedIndex) {
      setState(() {
        _selectedIndex = newIndex;
      });
      FirebaseService().sendCommand('navigate', {'pageIndex': newIndex});
    }
  }

  void _onTap(int index) {
    FirebaseService().activeTabNotifier.value = index;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onTap: _onTap,
      ),
    );
  }
}
