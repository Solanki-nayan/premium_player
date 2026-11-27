import 'package:flutter/material.dart';

import '../../../shared/widgets/phase_placeholder.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => const PhasePlaceholder(
        title: 'Home',
        icon: Icons.home,
        message: 'Recently played, most played and recently added will appear '
            'here once the library and playback engine exist (Phases 2-3).',
      );
}
