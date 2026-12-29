 import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app_settings.dart';
import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/favorites_service.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await settings.load();
  runApp(const LumenApp());
}

class LumenApp extends StatefulWidget {
  const LumenApp({super.key});

  @override
  State<LumenApp> createState() => _LumenAppState();
}

class _LumenAppState extends State<LumenApp> {
  String? _activeUid;

  void _syncFavoritesListener(User? user) {
    if (user == null) {
      if (_activeUid != null) {
        favoritesService.stop();
        _activeUid = null;
      }
      return;
    }

    if (_activeUid != user.uid) {
      _activeUid = user.uid;
      favoritesService.start(user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Lumen',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          locale: settings.locale,
          builder: (context, child) {
            final isRtl = settings.isArabic;
            return Directionality(
              textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              final user = snapshot.data;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _syncFavoritesListener(user);
              });

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              return SplashGate(
  child: user == null ? const LoginScreen() : const HomeScreen(),
);
            },
          ),
        );
      },
    );
  }
}