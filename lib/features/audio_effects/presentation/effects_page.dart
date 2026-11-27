import 'package:flutter/material.dart';

import '../../../shared/widgets/phase_placeholder.dart';

class EffectsPage extends StatelessWidget {
  const EffectsPage({super.key});

  @override
  Widget build(BuildContext context) => const PhasePlaceholder(
        title: 'Effects',
        icon: Icons.graphic_eq,
        message: 'Equalizer and effects need the native DSP core (Phase 4+). '
            'Nothing is shown here that the engine cannot actually do.',
      );
}
