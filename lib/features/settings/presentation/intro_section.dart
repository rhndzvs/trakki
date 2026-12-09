import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/section_card.dart';

/// Opens the intro slides again. Closing them returns here.
class IntroSection extends StatelessWidget {
  const IntroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Intro',
      subtitle: 'See the short tour of what Trakki does again.',
      children: [
        OutlinedButton.icon(
          onPressed: () => context.push(AppRoutes.intro),
          icon: const Icon(Icons.replay_rounded),
          label: const Text('Replay intro'),
        ),
      ],
    );
  }
}
