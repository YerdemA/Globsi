import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/app/app_info.dart';
import 'package:globsi/app/router.dart';
import 'package:globsi/core/ads/ad_service.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/stats/review_service.dart';
import 'package:globsi/core/stats/stats_service.dart';
import 'package:globsi/core/ui/app_logo.dart';
import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/practice/daily_service.dart';
import 'package:globsi/features/settings/locale_provider.dart';
import 'package:globsi/features/settings/theme_mode_provider.dart';
import 'package:globsi/features/turkey/exam_stats.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  // Language names are shown in their own language, so they are not localized.
  static const _languages = {'tr': 'Türkçe', 'en': 'English'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(localeProvider)?.languageCode;
    final notifier = ref.read(localeProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ReadableWidth(
        child: ListView(
          children: [
            _SectionTitle(l10n.settingsLanguage),
            RadioGroup<String?>(
              groupValue: current,
              onChanged: (code) =>
                  notifier.setLocale(code == null ? null : Locale(code)),
              child: Column(
                children: [
                  RadioListTile<String?>(
                    value: null,
                    title: Text(l10n.languageSystem),
                  ),
                  for (final MapEntry(:key, :value) in _languages.entries)
                    RadioListTile<String?>(value: key, title: Text(value)),
                ],
              ),
            ),
            _SectionTitle(l10n.settingsTheme),
            RadioGroup<ThemeMode>(
              groupValue: themeMode,
              onChanged: (mode) {
                if (mode != null) {
                  unawaited(
                    ref.read(themeModeProvider.notifier).setThemeMode(mode),
                  );
                }
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text(l10n.themeSystem),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text(l10n.themeLight),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: Text(l10n.themeDark),
                  ),
                ],
              ),
            ),
            _SectionTitle(l10n.settingsGeneral),
            SwitchListTile(
              secondary: const Icon(Icons.volume_up_outlined),
              title: Text(l10n.settingsSound),
              subtitle: Text(l10n.settingsSoundHint),
              value: ref.watch(soundEnabledProvider),
              onChanged: (on) => unawaited(
                ref.read(soundEnabledProvider.notifier).setEnabled(enabled: on),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: ref
                  .watch(adServiceProvider)
                  .privacyOptionsRequired,
              builder: (context, required, _) => required
                  ? ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: Text(l10n.settingsPrivacy),
                      subtitle: Text(l10n.settingsPrivacyHint),
                      onTap: () =>
                          ref.read(adServiceProvider).showPrivacyOptions(),
                    )
                  : const SizedBox.shrink(),
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt),
              title: Text(l10n.settingsResetStats),
              subtitle: Text(l10n.settingsResetStatsHint),
              onTap: () => _confirmReset(context, ref),
            ),
            _SectionTitle(l10n.settingsAbout),
            ListTile(
              leading: const Icon(Icons.policy_outlined),
              title: Text(l10n.privacyPolicy),
              onTap: () => context.push(Routes.privacy),
            ),
            AboutListTile(
              icon: const Icon(Icons.info_outline),
              applicationName: l10n.appTitle,
              applicationVersion: appVersion,
              applicationIcon: const AppLogo(),
              applicationLegalese: appLegalese,
              aboutBoxChildren: [
                const SizedBox(height: 16),
                Text(l10n.aboutDescription),
                const SizedBox(height: 12),
                Text(l10n.aboutDataSources),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.resetStatsTitle),
        content: Text(l10n.resetStatsBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.resetStatsConfirm),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    await ref.read(statsProvider.notifier).reset();
    await ref.read(reviewProvider.notifier).reset();
    await ref.read(dailyProvider.notifier).reset();
    await ref.read(examStatsProvider.notifier).reset();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.statsResetDone)));
  }
}

class _SectionTitle extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}
