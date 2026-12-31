import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// "Your data & privacy" page reached from Settings.
///
/// States the project's data promise plainly: you own your data, you can
/// export it anytime, and we will never read or use it — then notes that
/// cross-device sync is on the way and will keep the same promise.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  /// Scan Text uses Apple's Vision framework on iOS and Google ML Kit on
  /// Android; only ML Kit reports diagnostics to its vendor.
  static String _scanTextBody(TargetPlatform platform) {
    final onIos = platform == TargetPlatform.iOS;
    final engine = onIos ? "Apple's Vision framework" : 'Google ML Kit';
    final body = 'When you import a quote from a photo, text recognition runs '
        'entirely on this device using $engine. A scanned photo '
        'is used only to read its text: it is deleted as soon as the '
        'scan finishes and is never kept by the app or uploaded '
        'anywhere. The recognized text is only saved if you choose to '
        'save the entry.';
    if (onIos) return body;
    return '$body\n\n'
        'ML Kit does send Google diagnostic and usage information, '
        'such as device model, app version, performance metrics, and '
        'a per-installation identifier. It does not include your '
        'photos or text.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your data & privacy'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Hero: the promise in one line.
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 56,
                  color: colors.secondary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Your data stays yours',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'How Common Place Book handles what you save.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface.withValues(alpha: 0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          const _InfoCard(
            icon: Icons.verified_user_outlined,
            title: 'You own your data',
            body: 'Everything you save lives on your device. Your entries are '
                'yours — to keep, edit, and delete on your terms.',
          ),
          const _InfoCard(
            icon: Icons.file_download_outlined,
            title: 'Export anytime',
            body: 'Back up your entire library to a file whenever you like and '
                'take it with you. Open Settings → Export entries to save a '
                'copy you fully control.',
          ),
          const _InfoCard(
            icon: Icons.visibility_off_outlined,
            title: 'We never look at your data',
            body: 'We will never read, analyse, sell, or share what you write. '
                'Your entries are never sent to us: the app has no accounts, '
                'no advertising, and no analytics of our own.',
          ),
          _InfoCard(
            icon: Icons.document_scanner_outlined,
            title: 'Scan Text stays on your device',
            body: _scanTextBody(defaultTargetPlatform),
          ),
          const _InfoCard(
            icon: Icons.policy_outlined,
            title: 'Full privacy policy',
            body: 'The complete policy is published at '
                'common-place-book.pages.dev/privacy',
          ),
          const _InfoCard(
            icon: Icons.devices_outlined,
            title: 'Sync is coming',
            body: 'Cross-device sync between web and mobile is on the way, so '
                'your library can travel with you. When it arrives it will keep '
                'the same promise: your data stays yours and private to you.',
          ),
        ],
      ),
    );
  }
}

/// A single data-promise card: leading icon, bold title, supporting body.
class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colors.secondary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurface.withValues(alpha: 0.75),
                      height: 1.4,
                    ),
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
