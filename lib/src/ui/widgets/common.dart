import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
  );
}

class Failed extends StatelessWidget {
  const Failed({super.key, required this.onRetry, this.message});
  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, size: 48),
          const SizedBox(height: 12),
          Text(message ?? context.l10n.loadFailed, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.tonal(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ),
    ),
  );
}

/// Shown above content that came from the local copy because the network failed.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(context.l10n.offline)),
        ],
      ),
    ),
  );
}

class Empty extends StatelessWidget {
  const Empty(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

/// Where a withdrawn picture, video or sound was: a box of its shape saying so. No link, nothing to load.
class WithdrawnBox extends StatelessWidget {
  const WithdrawnBox({super.key, this.aspectRatio, this.width, this.height}) : _shaped = true;

  /// Fills the space given (a gallery page).
  const WithdrawnBox.fill({super.key}) : aspectRatio = null, width = null, height = null, _shaped = false;

  /// A small box of a fixed size (a list's thumbnail).
  final double? width;
  final double? height;

  /// The picture's shape; 16:9 when unknown.
  final double? aspectRatio;
  final bool _shaped;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final box = Container(
      width: width,
      height: height,
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(4),
      child: Text(
        context.l10n.imageWithdrawn,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
    return !_shaped || width != null ? box : AspectRatio(aspectRatio: aspectRatio ?? 16 / 9, child: box);
  }
}
