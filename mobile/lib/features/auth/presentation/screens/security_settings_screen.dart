import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/core_providers.dart';
import '../../../../core/security/pan_masker.dart';
import '../../../../core/theme/preferences_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/auth_providers.dart';

class SecuritySettingsScreen extends ConsumerWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authNotifierProvider.select((s) => s.user));
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSecurity)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (user != null)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  child: Text(
                    user.fullName.isNotEmpty
                        ? user.fullName[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  user.fullName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${PanMasker.maskEmail(user.email)} · ${user.role.toUpperCase()}',
                ),
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.enhanced_encryption_outlined),
                  title: Text(l10n.jwtStorageTitle),
                  subtitle: Text(l10n.jwtStorageSubtitle),
                  trailing: const Icon(Icons.check_circle, color: Colors.green),
                ),
                const Divider(height: 1),
                FutureBuilder<bool>(
                  future:
                      ref.read(biometricServiceProvider).isBiometricAvailable(),
                  builder: (context, snapshot) {
                    final available = snapshot.data ?? false;
                    return ListTile(
                      leading: const Icon(Icons.fingerprint_rounded),
                      title: Text(l10n.biometricConfirmTitle),
                      subtitle: Text(
                        available
                            ? l10n.biometricActiveSubtitle
                            : l10n.biometricFallbackSubtitle,
                      ),
                      trailing: Chip(
                        label: Text(
                          available
                              ? l10n.biometricBadge
                              : l10n.pinFallbackBadge,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cleaning_services_outlined),
                  title: Text(l10n.clearCacheTitle),
                  subtitle: Text(l10n.clearCacheSubtitle),
                  onTap: () async {
                    await ref.read(localCacheServiceProvider).clearAllCache();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.clearCacheSuccess),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(
                    themeMode == ThemeMode.dark
                        ? l10n.themeDark
                        : l10n.themeLight,
                  ),
                  value: themeMode == ThemeMode.dark,
                  onChanged: (isDark) {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(l10n.languageLabel),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'es', label: Text('ES')),
                      ButtonSegment(value: 'en', label: Text('EN')),
                    ],
                    selected: {locale.languageCode},
                    onSelectionChanged: (selected) {
                      ref
                          .read(localeProvider.notifier)
                          .setLocale(Locale(selected.first));
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
            icon: const Icon(Icons.logout_rounded),
            label: Text(l10n.logout),
          ),
        ],
      ),
    );
  }
}
