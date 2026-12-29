import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_settings.dart';
import '../services/auth_service.dart';
import 'collections_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _quality = 'high';

  @override
  void initState() {
    super.initState();
    _loadQuality();
  }

  Future<void> _loadQuality() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _quality = prefs.getString('quality') == 'medium' ? 'medium' : 'high';
    });
  }

  Future<void> _setQuality(String value) async {
    setState(() => _quality = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quality', value);
  }

  Future<void> _logout() async {
    Navigator.of(context).popUntil((route) => route.isFirst);
    await authService.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(user?.name ?? ''),
            subtitle: Text(user?.email ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.folder),
            title: const Text('المجموعات'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CollectionsScreen()),
            ),
          ),
          const Divider(),
          AnimatedBuilder(
            animation: settings,
            builder: (context, _) => SwitchListTile(
              title: const Text('الوضع الليلي'),
              value: settings.isDark,
              onChanged: settings.setDark,
            ),
          ),
          const ListTile(title: Text('جودة التحميل')),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'high', label: Text('عالية')),
              ButtonSegment(value: 'medium', label: Text('متوسطة')),
            ],
            selected: {_quality},
            onSelectionChanged: (s) => _setQuality(s.first),
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('تسجيل خروج'),
          ),
        ],
      ),
    );
  }
}