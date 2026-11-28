import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/i18n/app_strings.dart';
import '../controllers/lyrics_controller.dart';
import '../controllers/settings_controller.dart';
import '../widgets/glass_card.dart';
import '../widgets/orbit_background.dart';

/// Port of `LyricsScreen.kt` — a single consolidated lyrics container with an inline
/// edit toggle (pencil), Save/Cancel persisted offline, and a "Search on Google" action.
class LyricsScreen extends ConsumerStatefulWidget {
  const LyricsScreen({super.key, required this.songId});
  final int songId;

  @override
  ConsumerState<LyricsScreen> createState() => _LyricsScreenState();
}

class _LyricsScreenState extends ConsumerState<LyricsScreen> {
  bool _isEditing = false;
  final TextEditingController _editCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(lyricsControllerProvider(widget.songId).notifier).loadLyrics());
  }

  @override
  void dispose() {
    _editCtrl.dispose();
    super.dispose();
  }

  Future<void> _openSearchUrl() async {
    final url = ref.read(lyricsControllerProvider(widget.songId).notifier).buildSearchUrl();
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = ref.watch(appStringsProvider);
    final state = ref.watch(lyricsControllerProvider(widget.songId));
    final controller = ref.read(lyricsControllerProvider(widget.songId).notifier);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(state.song?.title ?? strings.lyrics),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: strings.back,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), tooltip: strings.searchLyricsGoogle, onPressed: _openSearchUrl),
        ],
      ),
      body: Stack(
        children: [
          const OrbitBackground(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(child: Text(strings.lyrics, style: Theme.of(context).textTheme.titleMedium)),
                    if (!_isEditing)
                      IconButton(
                        icon: const Icon(Icons.edit),
                        tooltip: strings.editLyrics,
                        onPressed: () {
                          controller.onInputTextChange(state.lyrics?.lyricsText ?? '');
                          _editCtrl.text = state.lyrics?.lyricsText ?? '';
                          setState(() => _isEditing = true);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                GlassCard(
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22))),
                  contentPadding: 18,
                  glow: true,
                  child: _buildBody(context, strings, scheme, controller, state),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppStrings strings, ColorScheme scheme, LyricsController controller, LyricsState state) {
    if (_isEditing) {
      return Column(
        children: [
          TextField(
            minLines: 10,
            maxLines: null,
            controller: _editCtrl,
            onChanged: controller.onInputTextChange,
            decoration: InputDecoration(
              labelText: strings.pasteHere,
              hintText: strings.pastePlaceholder,
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () {
                  controller.onInputTextChange(state.lyrics?.lyricsText ?? '');
                  _editCtrl.text = state.lyrics?.lyricsText ?? '';
                  setState(() => _isEditing = false);
                },
                style: OutlinedButton.styleFrom(shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14)))),
                child: Text(strings.cancel),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: state.inputText.trim().isEmpty
                    ? null
                    : () {
                        controller.saveLyrics();
                        setState(() => _isEditing = false);
                      },
                style: FilledButton.styleFrom(shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14)))),
                child: Text(strings.saveLyrics),
              ),
            ],
          ),
        ],
      );
    }
    if (state.lyrics != null) {
      return Text(state.lyrics!.lyricsText, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurface));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.noLyricsHint, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () {
            controller.onInputTextChange('');
            _editCtrl.text = '';
            setState(() => _isEditing = true);
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.edit, size: 18),
              const SizedBox(width: 6),
              Text(strings.editOrPaste),
            ],
          ),
        ),
      ],
    );
  }
}
