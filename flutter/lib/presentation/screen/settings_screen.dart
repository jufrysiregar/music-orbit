import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_strings.dart';
import '../controllers/settings_controller.dart';
import '../widgets/glass_card.dart';
import '../widgets/orbit_background.dart';
import '../widgets/pressable.dart';

/// Port of `SettingsScreen.kt`.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final controller = ref.read(settingsControllerProvider);

    final theme = ref.watch(themeValueProvider).value ?? 'SYSTEM';
    final sleepMinutes = ref.watch(sleepMinutesProvider).value ?? 0;
    final language = ref.watch(languageValueProvider).value ?? 'id';

    final themeSubtitle = switch (theme) {
      'LIGHT' => strings.themeLight,
      'DARK' => strings.themeDark,
      _ => strings.themeSystem,
    };
    final sleepSubtitle = sleepMinutes == 0 ? strings.sleepOff : '$sleepMinutes ${strings.minutesUnit}';
    final languageSubtitle = language == 'en' ? strings.langEnglish : strings.langIndonesian;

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
                _SettingsItem(
                  icon: Icons.nights_stay,
                  title: strings.sleepTimer,
                  subtitle: sleepSubtitle,
                  onTap: () => _showSleepDialog(context, ref, controller, strings, sleepMinutes),
                ),
                const SizedBox(height: 10),
                _SettingsItem(
                  icon: Icons.palette,
                  title: strings.themeTitle,
                  subtitle: themeSubtitle,
                  onTap: () => _showRadioDialog<String>(
                    context,
                    title: strings.pickTheme,
                    value: theme,
                    options: {'LIGHT': strings.themeLight, 'DARK': strings.themeDark, 'SYSTEM': strings.themeSystem},
                    onSelect: controller.saveTheme,
                  ),
                ),
                const SizedBox(height: 10),
                _SettingsItem(
                  icon: Icons.language,
                  title: strings.languageOption,
                  subtitle: languageSubtitle,
                  onTap: () => _showRadioDialog<String>(
                    context,
                    title: strings.languageTitle,
                    value: language,
                    options: {'id': strings.langIndonesian, 'en': strings.langEnglish},
                    onSelect: controller.saveLanguage,
                  ),
                ),
                const SizedBox(height: 10),
                _SettingsItem(
                  icon: Icons.info,
                  title: strings.aboutApp,
                  onTap: () => Navigator.of(context).pushNamed('/about'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSleepDialog(BuildContext context, WidgetRef ref, SettingsController controller, AppStrings strings, int current) {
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
    final controllerText = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.sleepCustom),
        content: TextField(
          controller: controllerText,
          keyboardType: TextInputType.number,
          maxLength: 3,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: strings.minutesUnit, border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)))),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
          TextButton(
            onPressed: () {
              final minutes = int.tryParse(controllerText.text) ?? 0;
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
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Radio<T>(
              value: value,
              groupValue: groupValue,
              onChanged: (v) => v != null ? onSelect(v) : null,
            ),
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
              SizedBox(
                width: 40,
                height: 40,
                child: Center(child: Icon(icon, color: scheme.primary)),
              ),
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
