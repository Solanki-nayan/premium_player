import 'package:flutter/material.dart';

import '../../../shared/widgets/phase_placeholder.dart';

class PlaylistsPage extends StatelessWidget {
  const PlaylistsPage({super.key});

  @override
  Widget build(BuildContext context) => const PhasePlaceholder(
        title: 'Playlists',
        icon: Icons.queue_music,
        message: 'Playlists and favorites arrive with the library (Phase 2).',
      );
}
