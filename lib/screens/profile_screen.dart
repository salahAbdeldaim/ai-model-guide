import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/favorites_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/profile_form.dart';
import '../widgets/theme_toggle_button.dart';

/// Profile editing, theme choice, and a small favorites summary.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final favorites = ref.watch(favoritesProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return Scaffold(
      appBar: AppBar(
        title: const Text('حسابي'),
        actions: const <Widget>[ThemeToggleButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: <Widget>[
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: Text(profile?.name ?? 'طالب'),
              subtitle: Text(
                '${profile?.level ?? ''} • ${profile?.interest ?? ''}',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('الوضع الليلي'),
                  subtitle: const Text('يتحفظ اختيارك بعد قفل التطبيق.'),
                  value: isDark,
                  onChanged: (value) =>
                      ref.read(themeModeProvider.notifier).setDarkMode(value),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: const Text('النماذج المحفوظة'),
                  trailing: Text('${favorites.length}'),
                  onTap: () => context.go('/favorites'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('تعديل بياناتك', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ProfileForm(
                key: ValueKey<String>(profile?.name ?? 'empty-profile'),
                initialProfile: profile,
                submitLabel: 'حفظ التعديلات',
                onSubmit: (updatedProfile) async {
                  await ref.read(profileProvider.notifier).save(updatedProfile);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حفظ بياناتك.')),
                    );
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(profileProvider.notifier).clear();
              if (context.mounted) context.go('/onboarding');
            },
            icon: const Icon(Icons.logout_outlined),
            label: const Text('مسح الملف الشخصي والبدء من جديد'),
          ),
        ],
      ),
    );
  }
}
