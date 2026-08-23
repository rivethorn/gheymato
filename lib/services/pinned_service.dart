import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/l10n/app_localizations.dart';

/// Globally shared pinned-items store, persisted to [SharedPreferences].
///
/// Keys are namespaced by section (e.g. `currency:USD`, `gold:BTC`,
/// `crypto:BTC`) so identical symbols in different market sections never
/// collide.
class PinnedStore extends ValueNotifier<Set<String>> {
  PinnedStore() : super(<String>{});

  static const String _prefsKey = 'pinned_items';

  /// Restores the pinned keys from disk. Call once at app startup.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    value = (prefs.getStringList(_prefsKey) ?? <String>[]).toSet();
  }

  bool isPinned(String key) => value.contains(key);

  Future<void> pin(String key) async {
    if (value.contains(key)) return;
    value = {...value, key};
    await _save();
  }

  Future<void> unpin(String key) async {
    if (!value.contains(key)) return;
    value = {...value}..remove(key);
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, value.toList());
  }
}

final PinnedStore pinnedStore = PinnedStore();

void _showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
}

/// Long-press behaviour on the market screens: pins [key] and shows a
/// snackbar. If the item is already pinned, only informs the user (removal
/// happens from the Pinned page with a confirmation prompt).
void pinItemWithFeedback(BuildContext context, String key) {
  final l10n = AppLocalizations.of(context)!;

  if (pinnedStore.isPinned(key)) {
    _showSnack(context, l10n.alreadyPinned);
    return;
  }

  pinnedStore.pin(key);
  _showSnack(context, l10n.addedToPinned);
}

/// Long-press behaviour on the Pinned page: asks for confirmation before
/// removing [key] from the pinned list, then shows a snackbar.
Future<void> confirmUnpin(
  BuildContext context,
  String key, {
  String? name,
}) async {
  final l10n = AppLocalizations.of(context)!;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        l10n.removePinTitle,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Text(
        name == null
            ? l10n.removePinMessage
            : '"$name"\n${l10n.removePinMessage}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.remove),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  await pinnedStore.unpin(key);

  // Guard against using the context after the dialog's async gap.
  if (!context.mounted) return;
  _showSnack(context, AppLocalizations.of(context)!.removedFromPinned);
}
