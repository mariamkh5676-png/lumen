import 'package:material_ui/material_ui.dart';
import '../core/app_settings.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});

  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  Future<void> _finish() async {
    await settings.finishOnboarding();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return Scaffold(
        body: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1200),
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.scale(scale: 0.5 + value / 2, child: child),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.photo_camera, size: 90),
                SizedBox(height: 12),
                Text('Lumen', style: TextStyle(fontSize: 40)),
              ],
            ),
          ),
        ),
      );
    }
    if (!settings.seenOnboarding) {
      return OnboardingScreen(onDone: _finish);
    }
    return widget.child;
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (Icons.photo_library, 'صور مذهلة'),
    (Icons.wallpaper, 'ذوقك، شاشتك'),
    (Icons.favorite, 'احفظي اللي بتحبيه'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final (icon, title) in _slides)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 120),
                        const SizedBox(height: 24),
                        Text(title, style: const TextStyle(fontSize: 28)),
                      ],
                    ),
                ],
              ),
            ),
            Text('${_page + 1} / ${_slides.length}'),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: widget.onDone,
                    child: const Text('تخطي'),
                  ),
                  TextButton(
                    onPressed: isLast
                        ? widget.onDone
                        : () => _controller.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.ease,
                            ),
                    child: Text(isLast ? 'ابدأي' : 'التالي'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}