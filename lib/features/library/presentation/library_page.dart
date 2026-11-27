import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/permissions/media_permission_service.dart';

class LibraryPage extends ConsumerWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(mediaAccessProvider);
    final notifier = ref.read(mediaAccessProvider.notifier);
    final service = ref.read(mediaPermissionServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: access.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _Message(
          icon: Icons.error_outline,
          text: 'Could not check music access.',
          actionLabel: 'Retry',
          onAction: notifier.refresh,
        ),
        data: (state) => switch (state) {
          MediaAccess.granted => const _Message(
              icon: Icons.library_music,
              text: 'Music access granted. Scanning and the library screens '
                  'arrive in Phase 2.',
            ),
          MediaAccess.denied || MediaAccess.unknown => _Message(
              icon: Icons.folder_open,
              text: 'To list the music on this device, the app needs '
                  'permission to read audio files. Nothing leaves your device.',
              actionLabel: 'Allow access',
              onAction: notifier.request,
            ),
          MediaAccess.permanentlyDenied => _Message(
              icon: Icons.block,
              text: 'Music access was denied. You can enable it in system '
                  'settings, or import files manually once that is available.',
              actionLabel: 'Open settings',
              onAction: () async {
                await service.openSystemSettings();
              },
            ),
          MediaAccess.restricted => const _Message(
              icon: Icons.lock_outline,
              text: 'Music access is restricted on this device (parental '
                  'controls or device management).',
            ),
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: t.colorScheme.primary),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center, style: t.textTheme.bodyLarge),
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
