import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:study_mate_common/study_mate_common.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/groups_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/notifications_settings.dart' as notif_settings;
import 'screens/privacy_settings.dart' as priv_settings;
import 'screens/help_support.dart' as help_supp;
import 'screens/about.dart' as about_page;
import 'screens/group_detail_screen.dart';
import 'screens/user_profile_settings.dart' as user_profile;
import 'services/auth_service.dart';
import 'widgets/bottom_nav_bar.dart';
import 'widgets/animations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize AuthService
  await AuthService.instance.init();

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
      title: 'Study Finder Peer',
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
        '/notifications': (context) => const notif_settings.NotificationSettingsScreen(),
        '/privacy': (context) => const priv_settings.PrivacySettingsScreen(),
        '/help': (context) => const help_supp.HelpSupportScreen(),
        '/about': (context) => const about_page.AboutScreen(),
      },
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/home':
            return PageTransitions.slideTransition(const MainScaffold());
          case '/login':
            return PageTransitions.slideTransition(const LoginScreen());
          case '/signup':
            return PageTransitions.slideTransition(const SignupScreen());
          case '/group_detail':
            final groupId = settings.arguments as String?;
            if (groupId != null) {
              return PageTransitions.slideTransition(
                GroupDetailScreen(groupId: groupId),
              );
            }
            return null;
          case '/notifications':
            return PageTransitions.fadeTransition(const notif_settings.NotificationSettingsScreen());
          case '/privacy':
            return PageTransitions.fadeTransition(const priv_settings.PrivacySettingsScreen());
          case '/help':
            return PageTransitions.fadeTransition(const help_supp.HelpSupportScreen());
          case '/about':
            return PageTransitions.fadeTransition(const about_page.AboutScreen());
          case '/profile_settings':
            return PageTransitions.slideTransition(const user_profile.UserProfileSettings());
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
  StreamSubscription<List<SessionCommand>>? _commandsSubscription;
  final Set<String> _processedCommandIds = {};

  final List<Widget> _pages = const [
    HomeScreen(),
    GroupsScreen(),
    ChatScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _startCommandListener();
  }

  @override
  void dispose() {
    _commandsSubscription?.cancel();
    super.dispose();
  }

  void _startCommandListener() {
    // Listen to incoming session commands in real-time
    _commandsSubscription = FirebaseService().getCommandsStream().listen((commands) {
      for (final cmd in commands) {
        if (cmd.status == 'pending' && !_processedCommandIds.contains(cmd.id)) {
          _processedCommandIds.add(cmd.id);
          _processCommand(cmd);
        }
      }
    });
  }

  void _processCommand(SessionCommand cmd) async {
    // Mark command as processing
    await FirebaseService().updateCommandStatus(cmd.id, 'processing');

    if (!mounted) return;

    // Handle actions
    switch (cmd.action) {
      case 'navigate':
        final pageIndex = cmd.payload['pageIndex'] as int?;
        if (pageIndex != null && pageIndex >= 0 && pageIndex < _pages.length) {
          setState(() {
            _selectedIndex = pageIndex;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Controller navigated to: ${_getTabLabel(pageIndex)}'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
        break;
      case 'navigate_chat':
        final studentId = cmd.payload['studentId'] as String?;
        if (studentId != null) {
          FirebaseService().activeChatNotifier.value = studentId;
          setState(() {
            _selectedIndex = 2;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Controller opened chat'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
        break;
      case 'alert':
        final message = cmd.payload['message'] as String? ?? 'No message';
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.cast_connected, color: Color(0xFF6C63FF)),
                SizedBox(width: 8),
                Text('Remote Command'),
              ],
            ),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        break;
      default:
        break;
    }

    // Mark command as completed
    await FirebaseService().updateCommandStatus(cmd.id, 'completed');
  }

  String _getTabLabel(int index) {
    switch (index) {
      case 0: return 'Home';
      case 1: return 'Groups';
      case 2: return 'Chat';
      case 3: return 'Profile';
      default: return 'Tab';
    }
  }

  void _onTap(int index) {
    setState(() => _selectedIndex = index);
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
