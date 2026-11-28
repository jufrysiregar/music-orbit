import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_strings.dart';
import '../../core/theme/theme_choice.dart';
import '../controllers/settings_controller.dart';
import '../navigation/app_router.dart';
import '../widgets/glass_card.dart';
import '../widgets/orbit_background.dart';
import '../widgets/pressable.dart';

/// Port of `SettingsScreen.kt`, extended for the 9-theme system, 5 languages, the Trash
/// entry, and A–Z ordering of the main menu items (by the active-language label).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  // Fixed display order for the theme selector (never re-sorted); labels follow language.
  static const List<ThemeChoice> _themeOrder = [
    ThemeChoice.light,
    ThemeChoice.dark,
    ThemeChoice.system,
    ThemeChoice.orbit1,
    ThemeChoice.orbit2,
    ThemeChoice.feminine1,
    ThemeChoice.gentle1,
    ThemeChoice.feminine2,
    ThemeChoice.gentle2,
  ];

  // Fixed display order for the language selector (never re-sorted); native labels.
  static const List<String> _langOrder = ['id', 'en', 'zh', 'ja', 'ko'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final controller = ref.read(settingsControllerProvider);

    final theme = ref.watch(themeValueProvider).value ?? 'SYSTEM';
    final sleepMinutes = ref.watch(sleepMinutesProvider).value ?? 0;
    final language = ref.watch(languageValueProvider).value ?? 'id';

    final themeSubtitle = strings.themeLabelFor(ThemeChoice.fromKey(theme));
    final sleepSubtitle = sleepMinutes == 0 ? strings.sleepOff : '$sleepMinutes ${strings.minutesUnit}';
    final languageSubtitle = _nativeLangName(language);

    // Fixed menu order (labels still localize, positions never change):
    // Bahasa, Lagu yang Dihapus, Pengatur Waktu Tidur, Tema, Tentang Aplikasi.
    final items = <_SettingsEntry>[
      _SettingsEntry(icon: Icons.language, label: strings.languageOption, subtitle: languageSubtitle,
          onTap: () => _showLanguageDialog(context, controller, language)),
      _SettingsEntry(icon: Icons.delete_outline, label: strings.deletedSongs,
          onTap: () => Navigator.of(context).pushNamed(Routes.deletedSongs)),
      _SettingsEntry(icon: Icons.nights_stay, label: strings.sleepTimer, subtitle: sleepSubtitle,
          onTap: () => _showSleepDialog(context, controller, strings, sleepMinutes)),
      _SettingsEntry(icon: Icons.palette, label: strings.themeTitle, subtitle: themeSubtitle,
          onTap: () => _showThemeDialog(context, controller, strings, theme)),
      _SettingsEntry(icon: Icons.info, label: strings.aboutApp,
          onTap: () => Navigator.of(context).pushNamed(Routes.about)),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(strings.settingsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: strings.back,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Stack(
        children: [
          const OrbitBackground(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                const SizedBox(height: 8),
                for (var i = 0; i < items.length; i++) ...[
                  _SettingsItem(
                    icon: items[i].icon,
                    title: items[i].label,
                    subtitle: items[i].subtitle,
                    onTap: items[i].onTap,
                  ),
                  if (i != items.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _nativeLangName(String code) => switch (code) {
        'en' => 'English',
        'zh' => '简体中文',
        'ja' => '日本語',
        'ko' => '한국어',
        _ => 'Bahasa Indonesia',
      };

  void _showThemeDialog(BuildContext context, SettingsController controller, AppStrings strings, String current) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.pickTheme),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final choice in _themeOrder)
                  _RadioRow<String>(
                    value: choice.storageKey,
                    groupValue: current,
                    label: strings.themeLabelFor(choice),
                    onSelect: (v) {
                      controller.saveTheme(v);
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, SettingsController controller, String current) {
    final strings = ref_strings(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.languageTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final code in _langOrder)
              _RadioRow<String>(
                value: code,
                groupValue: current,
                // Native, untranslated label (single line), fixed order.
                label: _nativeLangName(code),
                onSelect: (v) {
                  controller.saveLanguage(v);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showSleepDialog(BuildContext context, SettingsController controller, AppStrings strings, int current) {
    const options = [0, 5, 15, 30, 60];
    final isCustomActive = current != 0 && !options.contains(current);

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.sleepTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.sleepDesc, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            for (final value in options)
              _RadioRow<int>(
                value: value,
                groupValue: current,
                label: value == 0 ? strings.sleepOff : '$value ${strings.minutesUnit}',
                onSelect: (v) {
                  controller.saveSleepTimer(v);
                  Navigator.of(context).pop();
                },
              ),
            _RadioRow<int>(
              value: -1,
              groupValue: isCustomActive ? -1 : current,
              label: isCustomActive ? '$current ${strings.minutesUnit}' : strings.sleepCustom,
              onSelect: (_) {
                Navigator.of(context).pop();
                _showCustomSleepDialog(context, controller, strings);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomSleepDialog(BuildContext context, SettingsController controller, AppStrings strings) {
    final text = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.sleepCustom),
        content: TextField(
          controller: text,
          keyboardType: TextInputType.number,
          maxLength: 3,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: strings.minutesUnit, border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)))),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
          TextButton(
            onPressed: () {
              final minutes = int.tryParse(text.text) ?? 0;
              if (minutes > 0) {
                controller.saveSleepTimer(minutes);
                Navigator.of(context).pop();
              }
            },
            child: Text(strings.save),
          ),
        ],
      ),
    );
  }
}

// Helper to read strings inside a non-Consumer dialog builder.
AppStrings ref_strings(BuildContext context) =>
    ProviderScope.containerOf(context).read(appStringsProvider);

class _SettingsEntry {
  const _SettingsEntry({required this.icon, required this.label, this.subtitle, required this.onTap});
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
}

void _showRadioDialog<T>(
  BuildContext context, {
  required String title,
  required T value,
  required Map<T, String> options,
  required ValueChanged<T> onSelect,
}) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in options.entries)
            _RadioRow<T>(value: entry.key, groupValue: value, label: entry.value, onSelect: (v) {
              onSelect(v);
              Navigator.of(context).pop();
            }),
        ],
      ),
    ),
  );
}

class _RadioRow<T> extends StatelessWidget {
  const _RadioRow({required this.value, required this.groupValue, required this.label, required this.onSelect});
  final T value;
  final T groupValue;
  final String label;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onSelect(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Radio<T>(value: value, groupValue: groupValue, onChanged: (v) => v != null ? onSelect(v) : null),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyLarge)),
          ],
        ),
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  const _SettingsItem({required this.icon, required this.title, this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Pressable(
      onTap: onTap,
      child: GlassCard(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18))),
        contentPadding: 6,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              SizedBox(width: 40, height: 40, child: Center(child: Icon(icon, color: scheme.primary))),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    if (subtitle != null)
                      Text(subtitle!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
